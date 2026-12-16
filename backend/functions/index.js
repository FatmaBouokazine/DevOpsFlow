const functions = require('firebase-functions');
const admin = require('firebase-admin');
const express = require('express');
const crypto = require('crypto');

// Initialize Firebase Admin SDK
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const app = express();

// Webhook Secret configured via Environment variable or Firebase Functions Config
const GITHUB_WEBHOOK_SECRET = process.env.GITHUB_WEBHOOK_SECRET || 'devopsflow-secret-token-key-2026';

// Capture raw body for HMAC SHA256 verification
app.use(express.json({
  verify: (req, res, buf) => {
    req.rawBody = buf;
  }
}));

/**
 * Verify GitHub HMAC SHA-256 Signature
 */
function verifyGithubSignature(req) {
  const signature = req.headers['x-hub-signature-256'];
  if (!signature) {
    return false;
  }

  const hmac = crypto.createHmac('sha256', GITHUB_WEBHOOK_SECRET);
  const digest = 'sha256=' + hmac.update(req.rawBody).digest('hex');

  try {
    return crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(digest));
  } catch (err) {
    return false;
  }
}

/**
 * Map GitHub Actions workflow_run status/conclusion to internal DevOpsFlow status
 */
function mapWorkflowStatus(status, conclusion) {
  if (conclusion === 'success') return 'success';
  if (conclusion === 'failure') return 'failed';
  if (conclusion === 'cancelled') return 'cancelled';
  if (conclusion === 'timed_out') return 'failed';
  if (status === 'in_progress') return 'running';
  if (status === 'queued') return 'pending';
  return 'running';
}

/**
 * Health check endpoint
 */
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok', service: 'DevOpsFlow Webhook Receiver v2.0' });
});

/**
 * GitHub Webhook Receiver Endpoint
 */
app.post('/', async (req, res) => {
  // 1. Verify GitHub Signature
  const isValid = verifyGithubSignature(req);
  if (!isValid) {
    console.warn('[Webhook] Invalid X-Hub-Signature-256 received');
    return res.status(401).json({ error: 'Invalid HMAC SHA-256 signature' });
  }

  const githubEvent = req.headers['x-github-event'];
  console.log(`[Webhook] Verified GitHub event: ${githubEvent}`);

  // 2. Handle workflow_run events
  if (githubEvent === 'workflow_run') {
    try {
      const payload = req.body;
      const action = payload.action; // 'completed', 'requested', 'in_progress'
      const workflowRun = payload.workflow_run;
      const repository = payload.repository;

      if (!workflowRun || !repository) {
        return res.status(400).json({ error: 'Missing workflow_run or repository in payload' });
      }

      const runId = workflowRun.id.toString();
      const runNumber = workflowRun.run_number;
      const workflowName = workflowRun.name;
      const status = workflowRun.status;
      const conclusion = workflowRun.conclusion;
      const headBranch = workflowRun.head_branch;
      const headSha = (workflowRun.head_sha || '').substring(0, 7);
      const commitMessage = workflowRun.head_commit?.message || 'Workflow run triggered';
      const actor = workflowRun.actor?.login || 'github-actions';
      const repoFullName = repository.full_name;
      const repoOwner = repository.owner?.login;

      const appStatus = mapWorkflowStatus(status, conclusion);

      console.log(`[Webhook] Workflow ${workflowName} #${runNumber} for ${repoFullName}: ${appStatus} (${action})`);

      // 3. Deduplication Check: avoid duplicate notifications for the same run status transition
      const dedupKey = `${repoFullName}_${runId}_${appStatus}`;
      const dedupRef = db.collection('notification_dedup').doc(dedupKey);
      const dedupDoc = await dedupRef.get();

      if (dedupDoc.exists) {
        console.log(`[Webhook] Duplicate event suppressed for key: ${dedupKey}`);
        return res.status(200).json({ status: 'ignored_duplicate', dedupKey });
      }

      // Mark event as processed with a 24-hour expiration
      await dedupRef.set({
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        runId,
        repoFullName,
        status: appStatus,
      });

      // 4. Save/Update Workflow Run in Firestore
      await db.collection('workflow_runs').doc(`gh_${runId}`).set({
        id: `gh_${runId}`,
        rawRunId: runId,
        runNumber,
        name: workflowName,
        repositoryName: repoFullName,
        branch: headBranch,
        commitHash: headSha,
        commitMessage,
        actor,
        status: appStatus,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        htmlUrl: workflowRun.html_url,
      }, { merge: true });

      // 5. Look up FCM Device Tokens for user or repository watchers
      const tokensQuery = await db.collectionGroup('device_tokens').get();
      const registrationTokens = [];

      tokensQuery.forEach(doc => {
        const data = doc.data();
        if (data.token && !registrationTokens.includes(data.token)) {
          registrationTokens.push(data.token);
        }
      });

      // Also record notification item in notification_history collection
      const notificationTitle = appStatus === 'failed'
          ? `❌ Pipeline Failed: ${workflowName}`
          : appStatus === 'success'
              ? `✅ Pipeline Succeeded: ${workflowName}`
              : `🚀 Pipeline Started: ${workflowName}`;

      const notificationBody = `Run #${runNumber} on ${headBranch} (${headSha}) by @${actor}`;

      await db.collection('notification_history').add({
        title: notificationTitle,
        body: notificationBody,
        notificationType: 'pipeline_status_changed',
        pipelineId: `gh_${runId}`,
        workflowRunId: runId,
        repositoryName: repoFullName,
        status: appStatus,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        isRead: false,
      });

      // 6. Send Multicast FCM Push Notification if tokens are registered
      if (registrationTokens.length > 0) {
        const messagePayload = {
          notification: {
            title: notificationTitle,
            body: notificationBody,
          },
          data: {
            notificationType: 'pipeline_status_changed',
            projectId: `gh_${repository.name}`,
            pipelineId: `gh_${runId}`,
            repositoryName: repoFullName,
            workflowRunId: runId,
            status: appStatus,
          },
          tokens: registrationTokens,
        };

        const fcmResponse = await admin.messaging().sendEachForMulticast(messagePayload);
        console.log(`[Webhook] FCM multicast sent: ${fcmResponse.successCount} successful, ${fcmResponse.failureCount} failed`);
      } else {
        console.log('[Webhook] No registered FCM device tokens found; stored in notification_history.');
      }

      return res.status(200).json({
        status: 'processed',
        workflowRunId: runId,
        appStatus,
      });

    } catch (err) {
      console.error('[Webhook] Error processing workflow_run event:', err);
      return res.status(500).json({ error: err.message });
    }
  }

  // Acknowledge other event types (ping, push, etc.)
  return res.status(200).json({ status: 'acknowledged', event: githubEvent });
});

// Export as Firebase Cloud Function
exports.githubWebhook = functions.https.onRequest(app);

// Standalone Server mode for local testing or Docker containers
if (require.main === module) {
  const PORT = process.env.PORT || 8080;
  app.listen(PORT, () => {
    console.log(`DevOpsFlow Webhook Server listening on port ${PORT}`);
    console.log(`HMAC Verification Active: ${GITHUB_WEBHOOK_SECRET.substring(0, 4)}****`);
  });
}
