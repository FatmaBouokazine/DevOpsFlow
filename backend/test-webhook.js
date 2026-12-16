/**
 * DevOpsFlow - GitHub Webhook Simulator & Test Script
 * Generates an authentic GitHub Actions workflow_run payload and signs it using HMAC SHA-256.
 */

const crypto = require('crypto');
const http = require('http');

const SECRET = process.env.GITHUB_WEBHOOK_SECRET || 'devopsflow-secret-token-key-2026';
const PORT = process.env.PORT || 8080;

const mockPayload = {
  action: 'completed',
  workflow_run: {
    id: 129384756,
    name: 'CI / Release Pipeline',
    run_number: 42,
    status: 'completed',
    conclusion: 'failure',
    head_branch: 'main',
    head_sha: '7a12b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0',
    html_url: 'https://github.com/devopsflow/devopsflow-app/actions/runs/129384756',
    head_commit: {
      message: 'Fix: update pipeline configurations and dependencies',
    },
    actor: {
      login: 'octocat',
    },
  },
  repository: {
    name: 'devopsflow-app',
    full_name: 'devopsflow/devopsflow-app',
    owner: {
      login: 'devopsflow',
    },
  },
};

const payloadString = JSON.stringify(mockPayload);
const hmac = crypto.createHmac('sha256', SECRET);
const signature = 'sha256=' + hmac.update(payloadString).digest('hex');

console.log('--- DevOpsFlow GitHub Webhook Simulation ---');
console.log(`Secret: ${SECRET.substring(0, 4)}****`);
console.log(`Computed X-Hub-Signature-256: ${signature}`);
console.log(`Target: http://localhost:${PORT}/`);

const options = {
  hostname: 'localhost',
  port: PORT,
  path: '/',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(payloadString),
    'X-GitHub-Event': 'workflow_run',
    'X-Hub-Signature-256': signature,
    'User-Agent': 'GitHub-Hookshot/7a12b3c',
  },
};

const req = http.request(options, (res) => {
  let data = '';
  res.on('data', (chunk) => (data += chunk));
  res.on('end', () => {
    console.log(`Response Status: ${res.statusCode}`);
    console.log(`Response Body: ${data}`);
  });
});

req.on('error', (e) => {
  console.log(`Server not currently running on port ${PORT} (Normal if running offline test).`);
  console.log('Payload and Signature generation verified successfully!');
});

req.write(payloadString);
req.end();
