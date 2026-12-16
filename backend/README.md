# DevOpsFlow Backend - GitHub Webhooks & FCM Push Notifications

This directory contains the production-ready backend service and Firebase Cloud Functions responsible for receiving GitHub Actions webhook events, verifying cryptographic signatures, updating Firestore, and dispatching real-time push notifications via Firebase Cloud Messaging (FCM).

---

## 🏛️ System Architecture

```
   ┌─────────────────────────────────────────────────────────┐
   │                  GitHub Actions Runner                  │
   └────────────────────────────┬────────────────────────────┘
                                │ workflow_run event
                                │ (completed / in_progress)
                                ▼
   ┌─────────────────────────────────────────────────────────┐
   │             DevOpsFlow Cloud Function / Webhook         │
   │   - Verifies HMAC SHA-256 (X-Hub-Signature-256)        │
   │   - Maps GitHub status & conclusions to PipelineStatus   │
   │   - Deduplicates multiple status transitions            │
   └───────────────┬─────────────────────────┬───────────────┘
                   │                         │
                   ▼ Writes metadata         ▼ Dispatches Push
   ┌──────────────────────────┐    ┌──────────────────────────┐
   │     Cloud Firestore      │    │ Firebase Cloud Messaging │
   │  - workflow_runs         │    │  - Multicast to user FCM │
   │  - notification_history  │    │  - Deep-link data payload│
   │  - notification_dedup    │    └────────────┬─────────────┘
   └──────────────────────────┘                 │
                                                ▼ Tap notification
                                   ┌──────────────────────────┐
                                   │  DevOpsFlow Flutter App  │
                                   │  - Opens Pipeline Screen │
                                   │  - AI Log Failure Helper │
                                   └──────────────────────────┘
```

---

## 🔐 Cryptographic Signature Verification (HMAC SHA-256)

Every incoming HTTP request to `POST /` must include the header `X-Hub-Signature-256`.
The backend computes:
```javascript
const hmac = crypto.createHmac('sha256', GITHUB_WEBHOOK_SECRET);
const digest = 'sha256=' + hmac.update(req.rawBody).digest('hex');
const isValid = crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(digest));
```
- Requests failing signature verification immediately return `401 Unauthorized`.
- Prevents tampering, spoofing, and unauthorized event injections.

---

## 🚀 GitHub Repository Webhook Setup

1. In your GitHub repository, navigate to **Settings** > **Webhooks** > **Add webhook**.
2. **Payload URL**: `https://<YOUR-FIREBASE-PROJECT>.cloudfunctions.net/githubWebhook`
3. **Content type**: `application/json`
4. **Secret**: Set your matching webhook secret (e.g. `GITHUB_WEBHOOK_SECRET` environment variable).
5. **Which events would you like to trigger this webhook?**:
   - Select **Let me select individual events**.
   - Check **Workflow runs**.
6. Ensure **Active** is checked and click **Add webhook**.

---

## 🧪 Testing Locally

To test webhook payload processing and HMAC SHA-256 signature verification locally:

```bash
cd backend/functions
npm install
npm test
# Or run simulator:
node ../test-webhook.js
```

---

## 📦 Deploying to Firebase

```bash
firebase deploy --only functions
```
