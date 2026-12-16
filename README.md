# DevOpsFlow – CI/CD Pipeline & Deployment Monitoring
**Part 1 & Part 2: Complete Flutter Application, Firebase Foundation, GitHub CI/CD Integration & Push Notifications**

DevOpsFlow is an enterprise-grade mobile application designed for developers, DevOps engineers, and Site Reliability Engineers (SREs) who need to monitor software projects, GitHub Actions workflows, deployment releases, and incident alerts directly from their smartphones. Inspired by GitHub, GitLab, Vercel, and modern observability dashboards.

---

## 🌟 Key Features

### Part 1: Mobile Foundation & Firebase Integration
- **Clean Architecture & Riverpod**: Strict separation into Presentation, Domain, Data, and Core/Shared layers.
- **Firebase Authentication**: Full email/password and Google Sign-In flows with form validation, password visibility toggles, and password reset.
- **Cloud Firestore**: Real-time project, pipeline, deployment, and activity collections with security rules.
- **Multi-Theme Support**: Persistent GitHub/DevOps Dark theme (`#0D1117`, `#161B22`) and Light theme.
- **Multilingual Support**: English, French (Français), and Arabic (العربية with full RTL layout engine).
- **Navigation Architecture**: `GoRouter` with `StatefulShellRoute.indexedStack` (Dashboard, Projects, Activity, Profile), `AppDrawer`, nested branch navigation, and deep-link query parameter parsing.
- **Google Mobile Ads**: Official Google AdMob test banner and interstitial ads integrated cleanly.

### Part 2: Real GitHub CI/CD Integration & Notifications
- **GitHub REST API Integration (`Dio`)**:
  - Secure Personal Access Token (PAT) authentication stored via `FlutterSecureStorage` (AES hardware encryption).
  - Least-privilege authorization scopes: `repo`, `workflow`, `read:user`.
  - Token verification, rate-limit header tracking (`x-ratelimit-remaining`), and graceful error handling.
  - Authorized Repositories browser (`/github/repos`) with language chips, search filter, and visibility badges.
  - GitHub Actions Workflows browser (`.github/workflows/*.yml`).
  - Workflow runs list with real commit hashes, head branches, actors, and run numbers.
  - **Manual Workflow Dispatch**: Modal dialog allowing developers to trigger workflow runs directly from their phone with target branch selection (`POST /repos/{owner}/{repo}/actions/workflows/{id}/dispatches`).
  - Workflow run cancel and rerun operations.
- **Unified Pipeline Model**:
  - Bridges simulated local pipelines and real GitHub Actions workflow runs under a common `PipelineEntity`.
  - Maps GitHub status (`completed`, `in_progress`, `queued`) and conclusions (`success`, `failure`, `cancelled`, `timed_out`) to internal `PipelineStatus`.
  - Maps GitHub workflow jobs and steps to `PipelineStage`.
  - "Import Repository into DevOpsFlow" creates a linked `ProjectEntity` directly in Firestore.
- **🤖 AI Pipeline Assistant (`AiPipelineAssistantService`)**:
  - CI/CD log failure analyzer with automatic sensitive secret redaction (API keys, PAT tokens `ghp_...`, Bearer tokens).
  - Categorizes root causes: Security Vulnerability Gates (CVEs, Trivy), Test Failures, Docker Build Errors, Linting/Code Style, Environment & Secrets, Network/Timeouts, and Compilation.
  - Generates actionable fixes, recommended terminal commands with one-click clipboard copy, and educational DevOps best-practice concepts.
- **🔔 Push Notifications & Firebase Cloud Messaging (FCM)**:
  - Permission requests, FCM token retrieval, and persistence in Firestore `users/{uid}/device_tokens/{token}`.
  - Foreground notifications display via `flutter_local_notifications`.
  - Background notification handler (`firebaseMessagingBackgroundHandler`).
  - Notification tap deep-linking that opens the app and directly routes to the corresponding `/pipelines/:id` screen.
  - Built-in test notification trigger in Settings.
- **🛡️ Secure Backend Webhook Receiver (Firebase Cloud Functions / Express)**:
  - Webhook endpoint (`POST /`) receiving GitHub `workflow_run` events.
  - Cryptographic signature verification using HMAC SHA-256 (`X-Hub-Signature-256`) with `crypto.timingSafeEqual`.
  - Automatic event deduplication (`notification_dedup` collection).
  - Sends multicast push notifications via Firebase Admin SDK (`admin.messaging().sendEachForMulticast`).

---

## 🏛️ System Architecture

```
                               ┌────────────────────────────────────────┐
                               │           GitHub Actions API           │
                               │   - REST Endpoints (Dio Client)        │
                               │   - Webhook Events (workflow_run)      │
                               └───────────────┬────────────────────────┘
                                               │
               ┌───────────────────────────────┴───────────────────────────────┐
               │                                                               │
               ▼ (Webhook Events)                                              ▼ (REST Requests: Repos, Runs, Dispatch)
┌──────────────────────────────────────────────┐              ┌────────────────────────────────────────────────────────┐
│      DevOpsFlow Backend Cloud Function       │              │             DevOpsFlow Flutter Mobile App              │
│  - Verifies HMAC SHA-256 Signature           │              │                                                        │
│  - Deduplicates Status Transitions           │              │  ┌──────────────────────────────────────────────────┐  │
│  - Stores run status in Firestore            │              │  │                Presentation Layer                │  │
│  - Dispatches FCM Multicast Notifications    │              │  │ - 15+ Screens: Dashboard, Repos, Pipelines...    │  │
└──────────────────────┬───────────────────────┘              │  │ - AI Log Analysis Sheet, Dispatch Dialog         │  │
                       │                                      │  └────────────────────────┬─────────────────────────┘  │
                       ▼ (FCM Push)                           │                           ▼                            │
┌──────────────────────────────────────────────┐              │  ┌──────────────────────────────────────────────────┐  │
│           Firebase Cloud Messaging           │              │  │                   Domain Layer                   │  │
│  - System Tray Notification                  │─────────────►│  │ - Entities: GithubUser, Repo, WorkflowRun        │  │
│  - Deep Link Payload:                        │ (Tap Routes) │  │ - Repositories: GithubRepository, PipelineRepo   │  │
│    notificationType, pipelineId, projectId   │              │  └────────────────────────┬─────────────────────────┘  │
└──────────────────────────────────────────────┘              │                           ▼                            │
                                                              │  ┌──────────────────────────────────────────────────┐  │
                                                              │  │                    Data Layer                    │  │
                                                              │  │ - GithubRemoteDataSource (Dio REST Client)       │  │
                                                              │  │ - SecureStorageService (Encrypted PAT Storage)   │  │
                                                              │  │ - FirestoreDataSource & SimulatedDataSource      │  │
                                                              │  └────────────────────────┬─────────────────────────┘  │
                                                              │                           ▼                            │
                                                              │  ┌──────────────────────────────────────────────────┐  │
                                                              │  │                Core & Shared Layer               │  │
                                                              │  │ - NotificationService (FCM + Local Notifications)│  │
                                                              │  │ - AiPipelineAssistantService (Sanitizer + Evals) │  │
                                                              │  │ - AppLocalizations (EN, FR, AR RTL)              │  │
                                                              │  │ - AppTheme (Light & Dark Persistence)            │  │
                                                              │  └──────────────────────────────────────────────────┘  │
                                                              └────────────────────────────────────────────────────────┘
```

---

## 📱 Implemented Screens & UI Components

1. **Splash Screen** (`/splash`): Animated brand pulse logo, checks authentication status, and routes to Dashboard or Login.
2. **Login Screen** (`/login`): Email & password validation, Google Sign-in button, link to registration, link to password reset, error banner.
3. **Registration Screen** (`/register`): Full Name, Email, Password, Password confirmation with regex validation, creates account in Firebase Auth and saves profile to Cloud Firestore.
4. **Forgot Password Screen** (`/forgot-password`): Sends password reset email with success/error states.
5. **Dashboard Screen** (`/dashboard`): Welcome header, metric cards (Total projects, Total pipelines, Successful, Failed, Running), pipeline success rate circular progress, GitHub integration quick card, 7-day activity chart, recent pipeline runs, recent deployments, quick action modal to trigger simulated pipeline.
6. **Projects Screen** (`/projects`): Search bar, filter chips (All, Private, Public), project cards with Hero animations, Floating Action Button to create new project with full validation.
7. **Project Details Screen** (`/projects/:id`): Hero header, repository metadata, 4 TabBar tabs (*Overview*, *Pipelines*, *Deployments*, *Settings*), and trigger pipeline button.
8. **GitHub Repositories Screen** (`/github/repos`): Search filter, language chips, star/fork/issue metrics, default branch info, "Workflows & Runs" bottom sheet, "Import Project" action.
9. **GitHub Connect Screen** (`/github/connect`): Secure PAT entry, scope permission guide (`repo`, `workflow`, `read:user`), connection test, verified profile card, disconnect action.
10. **Pipelines Screen** (`/pipelines`): Search bar, 5 status tabs (*All*, *Running*, *Success*, *Failed*, *Pending*), live build number, commit hash, duration, and Floating Action Button to trigger new build.
11. **Pipeline Details Screen** (`/pipelines/:id`): Status header, metadata grid (Branch, Commit, Duration, Triggered by), pipeline stages breakdown, terminal log console with bash output, AI Failure Diagnostic Banner, "Analyze with AI" action, "View on GitHub" action, Re-run pipeline and Cancel pipeline actions.
12. **Deployments Screen** (`/deployments`): Environment tabs (*All*, *Production*, *Staging*, *Preview*), target URL, commit hash, deployed by, rollback release action with confirmation dialog, and new deployment modal.
13. **Activity History Screen** (`/activity`): Filter chips (*All*, *Pipelines*, *Deployments*, *Projects*), connected timeline with status indicators, relative timestamps, and detailed activity cards.
14. **Notifications Screen** (`/notifications`): Filter by Unread, status icons (Failed, Success, Deployment), unread indicator dot, and "Mark all as read" action.
15. **Profile Screen** (`/profile`): User avatar with initials, role badge (*Senior DevOps Engineer*), metrics overview (Projects, Pipelines, Deployments), linked accounts (Email & Google), and Sign Out button with confirmation.
16. **Settings Screen** (`/settings`): Theme mode selector (*Dark Mode*, *Light Mode*, *System Default*), Multilingual selector (*English*, *Français*, *العربية* with full RTL layout), GitHub Integration Status Card, Push Notifications (FCM) Diagnostic Card, official AdMob test banner ad, app version info.
17. **About Screen** (`/about`): Architecture explanation, technology badges, and Part 1 & Part 2 feature matrix.
18. **Workflow Dispatch Dialog** (Modal): Branch selection, workflow selector, and one-click dispatch trigger.
19. **AI Log Analysis Sheet** (Modal): Secret sanitization banner, detected root causes, actionable suggestions, copyable CLI commands, and DevOps educational insights.

---

## 🔒 Security & Credential Protection

- **No Secrets in Source**: No personal access tokens, webhook secrets, or credentials are hardcoded.
- **Hardware Encryption**: GitHub PATs are stored exclusively using `FlutterSecureStorage` (Keystore on Android, Keychain on iOS).
- **Log Secret Scrubbing**: The AI Pipeline Assistant scrubs all tokens (`ghp_...`, `github_pat_...`, `Bearer ...`) from logs prior to processing.
- **HMAC SHA-256 Webhook Verification**: The backend verifies every webhook payload against `X-Hub-Signature-256` using constant-time string comparison (`crypto.timingSafeEqual`).
- **Least Privilege Authorization**: GitHub PAT only requests `repo`, `workflow`, and `read:user` permissions.

---

## 🛠️ Technology Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart SDK ^3.4.0) |
| **State Management** | Flutter Riverpod (`flutter_riverpod ^3.4.3`) |
| **Navigation & Deep Linking** | GoRouter (`go_router ^17.2.0`) |
| **HTTP & GitHub REST Client** | Dio (`dio ^5.11.1`) |
| **Secure Token Storage** | Flutter Secure Storage (`flutter_secure_storage ^10.0.0`) |
| **Authentication** | Firebase Authentication & Google Sign-In |
| **Cloud Database** | Cloud Firestore (`cloud_firestore ^7.1.0`) |
| **Push Notifications** | Firebase Cloud Messaging (`firebase_messaging ^17.1.0`) & `flutter_local_notifications ^19.5.0` |
| **Persistent Preferences** | SharedPreferences (`shared_preferences ^2.5.4`) |
| **Localization & RTL** | `flutter_localizations` & `intl` (English, French, Arabic RTL) |
| **Monetization** | Google Mobile Ads (`google_mobile_ads ^7.0.0`) |
| **Backend & Webhooks** | Node.js, Express, Firebase Admin SDK, Firebase Cloud Functions |

---

## 🧪 Testing & Verification

Run tests and static analysis:
```bash
# Verify static analysis (0 errors, 0 warnings)
flutter analyze

# Run unit tests (Localization, Models, Status Mapping, AI Assistant)
flutter test test/unit_test.dart

# Run widget tests
flutter test test/widget_test.dart

# Run backend webhook simulation
node backend/test-webhook.js
```
