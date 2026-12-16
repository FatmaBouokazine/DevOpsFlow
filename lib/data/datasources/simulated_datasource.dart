import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/project_model.dart';
import '../models/pipeline_model.dart';
import '../models/deployment_model.dart';
import '../models/activity_model.dart';
import '../models/notification_model.dart';
import '../../domain/entities/pipeline_entity.dart';
import '../../domain/entities/deployment_entity.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/entities/notification_entity.dart';

class SimulatedDataSource {
  static final SimulatedDataSource instance = SimulatedDataSource._();
  SimulatedDataSource._() {
    _initializeSeedData();
  }

  static const _uuid = Uuid();

  final List<ProjectModel> _projects = [];
  final List<PipelineModel> _pipelines = [];
  final List<DeploymentModel> _deployments = [];
  final List<ActivityModel> _activities = [];
  final List<NotificationModel> _notifications = [];

  final _projectsStreamController = StreamController<List<ProjectModel>>.broadcast();
  final _pipelinesStreamController = StreamController<List<PipelineModel>>.broadcast();
  final _deploymentsStreamController = StreamController<List<DeploymentModel>>.broadcast();
  final _activitiesStreamController = StreamController<List<ActivityModel>>.broadcast();
  final _notificationsStreamController = StreamController<List<NotificationModel>>.broadcast();

  void _initializeSeedData() {
    final now = DateTime.now();

    // Seed Projects
    _projects.addAll([
      ProjectModel(
        id: 'proj_devopsflow',
        ownerId: 'default_user',
        name: 'DevOpsFlow Mobile',
        description: 'Cross-platform DevOps and CI/CD monitoring app built with Flutter and Firebase.',
        repositoryName: 'devopsflow/devopsflow-app',
        isPrivate: false,
        defaultBranch: 'main',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        pipelineCount: 14,
      ),
      ProjectModel(
        id: 'proj_auth_service',
        ownerId: 'default_user',
        name: 'Auth & Identity Gateway',
        description: 'OAuth2 and JWT authentication microservice handling high-throughput SSO.',
        repositoryName: 'devopsflow/auth-service',
        isPrivate: true,
        defaultBranch: 'main',
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now.subtract(const Duration(hours: 5)),
        pipelineCount: 28,
      ),
      ProjectModel(
        id: 'proj_payment_api',
        ownerId: 'default_user',
        name: 'Payment Engine API',
        description: 'Stripe, PayPal, and Apple Pay payment processing backend with webhooks.',
        repositoryName: 'devopsflow/payment-engine',
        isPrivate: true,
        defaultBranch: 'release/v2.1',
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now.subtract(const Duration(days: 1)),
        pipelineCount: 42,
      ),
      ProjectModel(
        id: 'proj_infra_k8s',
        ownerId: 'default_user',
        name: 'Kubernetes Infrastructure GitOps',
        description: 'Terraform and ArgoCD manifests for multi-region GKE production clusters.',
        repositoryName: 'devopsflow/infra-k8s',
        isPrivate: true,
        defaultBranch: 'main',
        createdAt: now.subtract(const Duration(days: 90)),
        updatedAt: now.subtract(const Duration(minutes: 30)),
        pipelineCount: 35,
      ),
    ]);

    // Seed Pipelines
    _pipelines.addAll([
      PipelineModel(
        id: 'pipe_1',
        projectId: 'proj_devopsflow',
        projectName: 'DevOpsFlow Mobile',
        ownerId: 'default_user',
        name: 'CI: Unit Tests & Static Analysis',
        branch: 'main',
        commitHash: '8e2d4a1',
        commitMessage: 'feat(auth): integrate biometric login and token refresh',
        status: PipelineStatus.success,
        startedAt: now.subtract(const Duration(minutes: 25)),
        durationSeconds: 145,
        triggeredBy: 'Fatma',
        buildNumber: 142,
        stages: const [
          PipelineStage(name: 'Lint & Format', status: StageStatus.success, durationSeconds: 20),
          PipelineStage(name: 'Unit Tests (Flutter)', status: StageStatus.success, durationSeconds: 45),
          PipelineStage(name: 'Widget Tests', status: StageStatus.success, durationSeconds: 38),
          PipelineStage(name: 'Build Runner Artifacts', status: StageStatus.success, durationSeconds: 42),
        ],
        logSummary: '[INFO] Flutter 3.47.3 initialized.\n[INFO] All 84 unit tests passed without regression.\n[SUCCESS] Build artifact generated successfully in 145s.',
      ),
      PipelineModel(
        id: 'pipe_2',
        projectId: 'proj_infra_k8s',
        projectName: 'Kubernetes Infrastructure GitOps',
        ownerId: 'default_user',
        name: 'ArgoCD Sync & Terraform Apply',
        branch: 'main',
        commitHash: '3b9f1c0',
        commitMessage: 'chore(ingress): update TLS certificate renewer policy',
        status: PipelineStatus.running,
        startedAt: now.subtract(const Duration(minutes: 4)),
        durationSeconds: 240,
        triggeredBy: 'GitOps Bot',
        buildNumber: 310,
        stages: const [
          PipelineStage(name: 'Terraform Validate', status: StageStatus.success, durationSeconds: 30),
          PipelineStage(name: 'Terraform Plan', status: StageStatus.success, durationSeconds: 65),
          PipelineStage(name: 'Cluster Sync (GKE-Prod)', status: StageStatus.running, durationSeconds: 145),
          PipelineStage(name: 'Smoke Health Check', status: StageStatus.pending, durationSeconds: 0),
        ],
        logSummary: '[INFO] Terraform plan: 2 to add, 1 to change, 0 to destroy.\n[EXEC] Syncing manifests with cluster gke-prod-us-central1...',
      ),
      PipelineModel(
        id: 'pipe_3',
        projectId: 'proj_auth_service',
        projectName: 'Auth & Identity Gateway',
        ownerId: 'default_user',
        name: 'Docker Build & Security Vulnerability Scan',
        branch: 'feature/oauth2-flow',
        commitHash: 'f4a7c29',
        commitMessage: 'fix(jwt): mitigate signature validation edge case',
        status: PipelineStatus.failed,
        startedAt: now.subtract(const Duration(hours: 3)),
        durationSeconds: 88,
        triggeredBy: 'Sarah Connor',
        buildNumber: 89,
        stages: const [
          PipelineStage(name: 'Go Vet & Lint', status: StageStatus.success, durationSeconds: 15),
          PipelineStage(name: 'Trivy Container Scan', status: StageStatus.failed, durationSeconds: 42),
          PipelineStage(name: 'Docker Registry Push', status: StageStatus.skipped, durationSeconds: 0),
          PipelineStage(name: 'Staging Deploy', status: StageStatus.skipped, durationSeconds: 0),
        ],
        logSummary: '[ERROR] Trivy Scan detected HIGH vulnerability: CVE-2026-4412 in libcrypto.\n[FAIL] Pipeline aborted due to security compliance gate.',
      ),
      PipelineModel(
        id: 'pipe_4',
        projectId: 'proj_payment_api',
        projectName: 'Payment Engine API',
        ownerId: 'default_user',
        name: 'Production Release Pipeline',
        branch: 'release/v2.1',
        commitHash: '1a90ee4',
        commitMessage: 'release: bump version to v2.1.0 with webhook retry circuit breaker',
        status: PipelineStatus.success,
        startedAt: now.subtract(const Duration(hours: 12)),
        durationSeconds: 320,
        triggeredBy: 'Fatma',
        buildNumber: 520,
        stages: const [
          PipelineStage(name: 'Integration Tests', status: StageStatus.success, durationSeconds: 120),
          PipelineStage(name: 'Load Tests (k6)', status: StageStatus.success, durationSeconds: 90),
          PipelineStage(name: 'Canary Rollout (10%)', status: StageStatus.success, durationSeconds: 60),
          PipelineStage(name: 'Full Production Deploy', status: StageStatus.success, durationSeconds: 50),
        ],
        logSummary: '[INFO] 100% of integration test suites passed.\n[SUCCESS] Canary traffic verified 0% error rate. Promoted to 100% production traffic.',
      ),
      PipelineModel(
        id: 'pipe_5',
        projectId: 'proj_devopsflow',
        projectName: 'DevOpsFlow Mobile',
        ownerId: 'default_user',
        name: 'Nightly E2E Integration Suite',
        branch: 'main',
        commitHash: '7c89a02',
        commitMessage: 'test(e2e): add end-to-end flow for project creation',
        status: PipelineStatus.pending,
        startedAt: now.subtract(const Duration(minutes: 1)),
        durationSeconds: 0,
        triggeredBy: 'GitHub Scheduler',
        buildNumber: 143,
        stages: const [
          PipelineStage(name: 'Environment Setup', status: StageStatus.running, durationSeconds: 10),
          PipelineStage(name: 'Android Emulator Boot', status: StageStatus.pending, durationSeconds: 0),
          PipelineStage(name: 'E2E Maestro Tests', status: StageStatus.pending, durationSeconds: 0),
          PipelineStage(name: 'Publish Report', status: StageStatus.pending, durationSeconds: 0),
        ],
        logSummary: '[INFO] Enqueued in runner pool: ubuntu-latest-large. Waiting for runner allocation...',
      ),
    ]);

    // Seed Deployments
    _deployments.addAll([
      DeploymentModel(
        id: 'dep_1',
        projectId: 'proj_payment_api',
        projectName: 'Payment Engine API',
        ownerId: 'default_user',
        environment: DeploymentEnvironment.production,
        version: 'v2.1.0',
        status: DeploymentStatus.success,
        deployedAt: now.subtract(const Duration(hours: 11)),
        deployedBy: 'Fatma',
        url: 'https://api.devopsflow.io/v2/payments',
        commitHash: '1a90ee4',
      ),
      DeploymentModel(
        id: 'dep_2',
        projectId: 'proj_infra_k8s',
        projectName: 'Kubernetes Infrastructure GitOps',
        ownerId: 'default_user',
        environment: DeploymentEnvironment.staging,
        version: 'v1.18.4-rc2',
        status: DeploymentStatus.deploying,
        deployedAt: now.subtract(const Duration(minutes: 15)),
        deployedBy: 'ArgoCD Controller',
        url: 'https://staging-cluster.devopsflow.internal',
        commitHash: '3b9f1c0',
      ),
      DeploymentModel(
        id: 'dep_3',
        projectId: 'proj_auth_service',
        projectName: 'Auth & Identity Gateway',
        ownerId: 'default_user',
        environment: DeploymentEnvironment.preview,
        version: 'pr-89-oauth2',
        status: DeploymentStatus.failed,
        deployedAt: now.subtract(const Duration(hours: 3)),
        deployedBy: 'Sarah Connor',
        url: 'https://preview-pr-89.auth.devopsflow.io',
        commitHash: 'f4a7c29',
      ),
      DeploymentModel(
        id: 'dep_4',
        projectId: 'proj_devopsflow',
        projectName: 'DevOpsFlow Mobile',
        ownerId: 'default_user',
        environment: DeploymentEnvironment.production,
        version: 'v1.0.0-beta',
        status: DeploymentStatus.success,
        deployedAt: now.subtract(const Duration(days: 2)),
        deployedBy: 'Fatma',
        url: 'https://app.devopsflow.io',
        commitHash: '9a8b7c6',
      ),
    ]);

    // Seed Activities
    _activities.addAll([
      ActivityModel(
        id: 'act_1',
        ownerId: 'default_user',
        projectId: 'proj_infra_k8s',
        projectName: 'Kubernetes Infrastructure GitOps',
        type: ActivityType.pipelineRun,
        title: 'Pipeline Run #310 Started',
        description: 'ArgoCD Sync & Terraform Apply triggered by GitOps Bot on main branch',
        status: 'running',
        createdAt: now.subtract(const Duration(minutes: 4)),
      ),
      ActivityModel(
        id: 'act_2',
        ownerId: 'default_user',
        projectId: 'proj_devopsflow',
        projectName: 'DevOpsFlow Mobile',
        type: ActivityType.pipelineRun,
        title: 'Pipeline Run #142 Succeeded',
        description: 'CI: Unit Tests & Static Analysis completed in 145s with 0 errors',
        status: 'success',
        createdAt: now.subtract(const Duration(minutes: 23)),
      ),
      ActivityModel(
        id: 'act_3',
        ownerId: 'default_user',
        projectId: 'proj_auth_service',
        projectName: 'Auth & Identity Gateway',
        type: ActivityType.pipelineRun,
        title: 'Pipeline Run #89 Failed',
        description: 'Trivy Container Scan detected CVE-2026-4412 vulnerability on feature/oauth2-flow',
        status: 'failed',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      ActivityModel(
        id: 'act_4',
        ownerId: 'default_user',
        projectId: 'proj_payment_api',
        projectName: 'Payment Engine API',
        type: ActivityType.deployment,
        title: 'Production Deployment v2.1.0 Successful',
        description: 'Canary verified and promoted to 100% production traffic by Alex Chen',
        status: 'success',
        createdAt: now.subtract(const Duration(hours: 11)),
      ),
      ActivityModel(
        id: 'act_5',
        ownerId: 'default_user',
        projectId: 'proj_devopsflow',
        projectName: 'DevOpsFlow Mobile',
        type: ActivityType.projectCreated,
        title: 'Project Repository Connected',
        description: 'Connected repository devopsflow/devopsflow-app to monitoring',
        status: 'success',
        createdAt: now.subtract(const Duration(days: 30)),
      ),
    ]);

    // Seed Notifications
    _notifications.addAll([
      NotificationModel(
        id: 'notif_1',
        userId: 'default_user',
        title: 'Pipeline Failed: Auth Gateway #89',
        message: 'Security vulnerability gate blocked container deployment on feature/oauth2-flow.',
        type: NotificationType.pipelineFailed,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 3)),
        relatedId: 'pipe_3',
      ),
      NotificationModel(
        id: 'notif_2',
        userId: 'default_user',
        title: 'Production Deploy Succeeded',
        message: 'Payment Engine API v2.1.0 was successfully deployed to Production.',
        type: NotificationType.deploymentSuccess,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 11)),
        relatedId: 'dep_1',
      ),
      NotificationModel(
        id: 'notif_3',
        userId: 'default_user',
        title: 'Pipeline Succeeded: DevOpsFlow #142',
        message: 'All 84 automated Flutter unit and widget tests passed.',
        type: NotificationType.pipelineSuccess,
        isRead: true,
        createdAt: now.subtract(const Duration(minutes: 23)),
        relatedId: 'pipe_1',
      ),
    ]);
  }

  // Projects
  Stream<List<ProjectModel>> watchProjects(String ownerId) async* {
    yield List.unmodifiable(_projects);
    yield* _projectsStreamController.stream;
  }

  Future<List<ProjectModel>> getProjects(String ownerId) async {
    return List.unmodifiable(_projects);
  }

  Future<ProjectModel?> getProjectById(String projectId) async {
    try {
      return _projects.firstWhere((p) => p.id == projectId);
    } catch (_) {
      return null;
    }
  }

  Future<ProjectModel> createProject(ProjectModel project) async {
    final newProject = project.id.isEmpty
        ? project.copyWith(id: 'proj_${_uuid.v4().substring(0, 8)}') as ProjectModel
        : project;
    _projects.insert(0, newProject);
    _projectsStreamController.add(List.unmodifiable(_projects));

    // Log activity
    logActivity(ActivityModel(
      id: 'act_${_uuid.v4().substring(0, 8)}',
      ownerId: newProject.ownerId,
      projectId: newProject.id,
      projectName: newProject.name,
      type: ActivityType.projectCreated,
      title: 'Created Project ${newProject.name}',
      description: 'Repository ${newProject.repositoryName} connected with branch ${newProject.defaultBranch}',
      status: 'success',
      createdAt: DateTime.now(),
    ));

    return newProject;
  }

  Future<void> updateProject(ProjectModel project) async {
    final index = _projects.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      _projects[index] = project;
      _projectsStreamController.add(List.unmodifiable(_projects));
    }
  }

  Future<void> deleteProject(String projectId) async {
    _projects.removeWhere((p) => p.id == projectId);
    _pipelines.removeWhere((p) => p.projectId == projectId);
    _deployments.removeWhere((p) => p.projectId == projectId);
    _projectsStreamController.add(List.unmodifiable(_projects));
    _pipelinesStreamController.add(List.unmodifiable(_pipelines));
    _deploymentsStreamController.add(List.unmodifiable(_deployments));
  }

  // Pipelines
  Stream<List<PipelineModel>> watchPipelines(String ownerId) async* {
    yield List.unmodifiable(_pipelines);
    yield* _pipelinesStreamController.stream;
  }

  Future<List<PipelineModel>> getPipelines(String ownerId) async {
    return List.unmodifiable(_pipelines);
  }

  Stream<List<PipelineModel>> watchPipelinesByProject(String projectId) async* {
    yield _pipelines.where((p) => p.projectId == projectId).toList();
    yield* _pipelinesStreamController.stream
        .map((list) => list.where((p) => p.projectId == projectId).toList());
  }

  Future<List<PipelineModel>> getPipelinesByProject(String projectId) async {
    return _pipelines.where((p) => p.projectId == projectId).toList();
  }

  Future<PipelineModel?> getPipelineById(String pipelineId) async {
    try {
      return _pipelines.firstWhere((p) => p.id == pipelineId);
    } catch (_) {
      return null;
    }
  }

  Future<PipelineModel> triggerPipeline({
    required String projectId,
    required String projectName,
    required String ownerId,
    required String branch,
    required String commitHash,
    required String commitMessage,
    required String triggeredBy,
  }) async {
    final now = DateTime.now();
    final newId = 'pipe_${_uuid.v4().substring(0, 8)}';
    final newBuildNumber = _pipelines.where((p) => p.projectId == projectId).length + 1;

    final newPipeline = PipelineModel(
      id: newId,
      projectId: projectId,
      projectName: projectName,
      ownerId: ownerId,
      name: 'CI/CD Pipeline #$newBuildNumber',
      branch: branch,
      commitHash: commitHash.isEmpty ? _uuid.v4().substring(0, 7) : commitHash,
      commitMessage: commitMessage.isEmpty ? 'chore: trigger automated workflow' : commitMessage,
      status: PipelineStatus.running,
      startedAt: now,
      durationSeconds: 0,
      triggeredBy: triggeredBy,
      buildNumber: newBuildNumber,
      stages: const [
        PipelineStage(name: 'Setup Environment', status: StageStatus.running, durationSeconds: 5),
        PipelineStage(name: 'Dependency Resolution', status: StageStatus.pending, durationSeconds: 0),
        PipelineStage(name: 'Test & Code Coverage', status: StageStatus.pending, durationSeconds: 0),
        PipelineStage(name: 'Package Build', status: StageStatus.pending, durationSeconds: 0),
        PipelineStage(name: 'Deploy Staging', status: StageStatus.pending, durationSeconds: 0),
      ],
      logSummary: '[INFO] Pipeline #$newBuildNumber enqueued.\n[EXEC] Running on self-hosted runner...\n[INFO] Starting stage: Setup Environment',
    );

    _pipelines.insert(0, newPipeline);
    _pipelinesStreamController.add(List.unmodifiable(_pipelines));

    // Log Activity
    logActivity(ActivityModel(
      id: 'act_${_uuid.v4().substring(0, 8)}',
      ownerId: ownerId,
      projectId: projectId,
      projectName: projectName,
      type: ActivityType.pipelineRun,
      title: 'Triggered Pipeline #$newBuildNumber',
      description: 'Triggered by $triggeredBy on branch $branch',
      status: 'running',
      createdAt: now,
    ));

    // Simulate completion after 6 seconds
    Timer(const Duration(seconds: 6), () {
      final index = _pipelines.indexWhere((p) => p.id == newId);
      if (index != -1) {
        _pipelines[index] = _pipelines[index].copyWith(
          status: PipelineStatus.success,
          durationSeconds: 52,
          stages: const [
            PipelineStage(name: 'Setup Environment', status: StageStatus.success, durationSeconds: 5),
            PipelineStage(name: 'Dependency Resolution', status: StageStatus.success, durationSeconds: 12),
            PipelineStage(name: 'Test & Code Coverage', status: StageStatus.success, durationSeconds: 20),
            PipelineStage(name: 'Package Build', status: StageStatus.success, durationSeconds: 10),
            PipelineStage(name: 'Deploy Staging', status: StageStatus.success, durationSeconds: 5),
          ],
          logSummary: '[SUCCESS] Pipeline #$newBuildNumber finished successfully in 52s.',
        ) as PipelineModel;
        _pipelinesStreamController.add(List.unmodifiable(_pipelines));
      }
    });

    return newPipeline;
  }

  Future<void> cancelPipeline(String pipelineId) async {
    final index = _pipelines.indexWhere((p) => p.id == pipelineId);
    if (index != -1) {
      _pipelines[index] = _pipelines[index].copyWith(
        status: PipelineStatus.cancelled,
        logSummary: '${_pipelines[index].logSummary ?? ""}\n[WARN] Execution cancelled by operator.',
      ) as PipelineModel;
      _pipelinesStreamController.add(List.unmodifiable(_pipelines));
    }
  }

  Future<void> reRunPipeline(String pipelineId) async {
    final existing = await getPipelineById(pipelineId);
    if (existing == null) return;
    await triggerPipeline(
      projectId: existing.projectId,
      projectName: existing.projectName,
      ownerId: existing.ownerId,
      branch: existing.branch,
      commitHash: existing.commitHash,
      commitMessage: 'Re-run: ${existing.commitMessage}',
      triggeredBy: 'Operator Re-run',
    );
  }

  // Deployments
  Stream<List<DeploymentModel>> watchDeployments(String ownerId) async* {
    yield List.unmodifiable(_deployments);
    yield* _deploymentsStreamController.stream;
  }

  Future<List<DeploymentModel>> getDeployments(String ownerId) async {
    return List.unmodifiable(_deployments);
  }

  Stream<List<DeploymentModel>> watchDeploymentsByProject(String projectId) async* {
    yield _deployments.where((d) => d.projectId == projectId).toList();
    yield* _deploymentsStreamController.stream
        .map((list) => list.where((d) => d.projectId == projectId).toList());
  }

  Future<List<DeploymentModel>> getDeploymentsByProject(String projectId) async {
    return _deployments.where((d) => d.projectId == projectId).toList();
  }

  Future<DeploymentModel> triggerDeployment({
    required String projectId,
    required String projectName,
    required String ownerId,
    required DeploymentEnvironment environment,
    required String version,
    required String deployedBy,
    required String url,
    required String commitHash,
  }) async {
    final now = DateTime.now();
    final newDep = DeploymentModel(
      id: 'dep_${_uuid.v4().substring(0, 8)}',
      projectId: projectId,
      projectName: projectName,
      ownerId: ownerId,
      environment: environment,
      version: version,
      status: DeploymentStatus.deploying,
      deployedAt: now,
      deployedBy: deployedBy,
      url: url,
      commitHash: commitHash,
    );
    _deployments.insert(0, newDep);
    _deploymentsStreamController.add(List.unmodifiable(_deployments));

    // Simulate completion
    Timer(const Duration(seconds: 4), () {
      final index = _deployments.indexWhere((d) => d.id == newDep.id);
      if (index != -1) {
        _deployments[index] = _deployments[index].copyWith(
          status: DeploymentStatus.success,
        ) as DeploymentModel;
        _deploymentsStreamController.add(List.unmodifiable(_deployments));
      }
    });

    return newDep;
  }

  Future<void> rollbackDeployment(String deploymentId) async {
    final index = _deployments.indexWhere((d) => d.id == deploymentId);
    if (index != -1) {
      _deployments[index] = _deployments[index].copyWith(
        status: DeploymentStatus.rolledBack,
      ) as DeploymentModel;
      _deploymentsStreamController.add(List.unmodifiable(_deployments));
    }
  }

  // Activities
  Stream<List<ActivityModel>> watchActivities(String ownerId) async* {
    yield List.unmodifiable(_activities);
    yield* _activitiesStreamController.stream;
  }

  Future<List<ActivityModel>> getActivities(String ownerId) async {
    return List.unmodifiable(_activities);
  }

  Future<void> logActivity(ActivityModel activity) async {
    _activities.insert(0, activity);
    _activitiesStreamController.add(List.unmodifiable(_activities));
  }

  // Notifications
  Stream<List<NotificationModel>> watchNotifications(String userId) async* {
    yield List.unmodifiable(_notifications);
    yield* _notificationsStreamController.stream;
  }

  Future<List<NotificationModel>> getNotifications(String userId) async {
    return List.unmodifiable(_notifications);
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true) as NotificationModel;
      _notificationsStreamController.add(List.unmodifiable(_notifications));
    }
  }

  Future<void> markAllAsRead(String userId) async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true) as NotificationModel;
    }
    _notificationsStreamController.add(List.unmodifiable(_notifications));
  }
}
