import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/github_remote_datasource.dart';
import '../../data/repositories/github_repository_impl.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../data/repositories/pipeline_repository_impl.dart';
import '../../data/repositories/deployment_repository_impl.dart';
import '../../data/repositories/activity_repository_impl.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../domain/repositories/github_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../../domain/repositories/pipeline_repository.dart';
import '../../domain/repositories/deployment_repository.dart';
import '../../domain/repositories/activity_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/entities/project_entity.dart';
import '../../domain/entities/pipeline_entity.dart';
import '../../domain/entities/deployment_entity.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/entities/github_user_entity.dart';
import '../../domain/entities/github_repo_entity.dart';
import '../../domain/entities/github_workflow_entity.dart';
import '../../domain/entities/github_workflow_run_entity.dart';
import '../../features/authentication/presentation/providers/auth_provider.dart';

// Repositories
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final firestoreDs = ref.watch(firestoreDataSourceProvider);
  return ProjectRepositoryImpl(firestoreDs);
});

final pipelineRepositoryProvider = Provider<PipelineRepository>((ref) {
  final firestoreDs = ref.watch(firestoreDataSourceProvider);
  return PipelineRepositoryImpl(firestoreDs);
});

final deploymentRepositoryProvider = Provider<DeploymentRepository>((ref) {
  final firestoreDs = ref.watch(firestoreDataSourceProvider);
  return DeploymentRepositoryImpl(firestoreDs);
});

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  final firestoreDs = ref.watch(firestoreDataSourceProvider);
  return ActivityRepositoryImpl(firestoreDs);
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final firestoreDs = ref.watch(firestoreDataSourceProvider);
  return NotificationRepositoryImpl(firestoreDs);
});

// GitHub Integration Providers
final githubRemoteDataSourceProvider = Provider<GithubRemoteDataSource>((ref) {
  return GithubRemoteDataSource();
});

final githubRepositoryProvider = Provider<GithubRepository>((ref) {
  final ds = ref.watch(githubRemoteDataSourceProvider);
  return GithubRepositoryImpl(ds);
});

final githubConnectedProvider = FutureProvider<bool>((ref) async {
  final repo = ref.watch(githubRepositoryProvider);
  return repo.isConnected();
});

final githubCurrentUserProvider = FutureProvider<GithubUserEntity?>((ref) async {
  final repo = ref.watch(githubRepositoryProvider);
  return repo.getCurrentUser();
});

final githubRepositoriesProvider = FutureProvider<List<GithubRepoEntity>>((ref) async {
  final repo = ref.watch(githubRepositoryProvider);
  return repo.getRepositories();
});

final githubWorkflowsProvider = FutureProvider.family<List<GithubWorkflowEntity>, ({String owner, String repo})>((ref, arg) async {
  final repo = ref.watch(githubRepositoryProvider);
  return repo.getWorkflows(arg.owner, arg.repo);
});

final githubWorkflowRunsProvider = FutureProvider.family<List<GithubWorkflowRunEntity>, ({String owner, String repo, dynamic workflowId})>((ref, arg) async {
  final repo = ref.watch(githubRepositoryProvider);
  return repo.getWorkflowRuns(arg.owner, arg.repo, workflowId: arg.workflowId);
});

// Streams & Data Watchers
final projectsStreamProvider = StreamProvider<List<ProjectEntity>>((ref) {
  final repo = ref.watch(projectRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  final ownerId = user?.id ?? 'default_user';
  return repo.watchProjects(ownerId);
});

final pipelinesStreamProvider = StreamProvider<List<PipelineEntity>>((ref) {
  final repo = ref.watch(pipelineRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  final ownerId = user?.id ?? 'default_user';
  return repo.watchPipelines(ownerId);
});

final deploymentsStreamProvider = StreamProvider<List<DeploymentEntity>>((ref) {
  final repo = ref.watch(deploymentRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  final ownerId = user?.id ?? 'default_user';
  return repo.watchDeployments(ownerId);
});

final activitiesStreamProvider = StreamProvider<List<ActivityEntity>>((ref) {
  final repo = ref.watch(activityRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  final ownerId = user?.id ?? 'default_user';
  return repo.watchActivities(ownerId);
});

final notificationsStreamProvider = StreamProvider<List<NotificationEntity>>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'default_user';
  return repo.watchNotifications(userId);
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notificationsAsync = ref.watch(notificationsStreamProvider);
  return notificationsAsync.maybeWhen(
    data: (list) => list.where((n) => !n.isRead).length,
    orElse: () => 0,
  );
});
