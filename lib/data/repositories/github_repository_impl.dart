import '../../core/services/secure_storage_service.dart';
import '../../domain/entities/github_user_entity.dart';
import '../../domain/entities/github_repo_entity.dart';
import '../../domain/entities/github_workflow_entity.dart';
import '../../domain/entities/github_workflow_run_entity.dart';
import '../../domain/entities/github_job_entity.dart';
import '../../domain/entities/pipeline_entity.dart';
import '../../domain/repositories/github_repository.dart';
import '../datasources/github_remote_datasource.dart';

class GithubRepositoryImpl implements GithubRepository {
  final GithubRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorage = SecureStorageService.instance;

  GithubRepositoryImpl(this._remoteDataSource);

  @override
  Future<bool> isConnected() async {
    return _secureStorage.hasGithubToken();
  }

  @override
  Future<GithubUserEntity?> connectAccount(String personalAccessToken) async {
    final user = await _remoteDataSource.getAuthenticatedUser(personalAccessToken.trim());
    await _secureStorage.saveGithubToken(personalAccessToken.trim());
    await _secureStorage.saveGithubUsername(user.login);
    return user;
  }

  @override
  Future<void> disconnectAccount() async {
    await _secureStorage.clearGithubCredentials();
  }

  @override
  Future<GithubUserEntity?> getCurrentUser() async {
    final connected = await isConnected();
    if (!connected) return null;
    return _remoteDataSource.getAuthenticatedUser();
  }

  @override
  Future<List<GithubRepoEntity>> getRepositories({int page = 1, int perPage = 30}) async {
    final connected = await isConnected();
    if (!connected) return [];
    return _remoteDataSource.getUserRepositories(page: page, perPage: perPage);
  }

  @override
  Future<GithubRepoEntity> getRepository(String owner, String repo) async {
    return _remoteDataSource.getRepository(owner, repo);
  }

  @override
  Future<List<GithubWorkflowEntity>> getWorkflows(String owner, String repo) async {
    return _remoteDataSource.getWorkflows(owner, repo);
  }

  @override
  Future<List<GithubWorkflowRunEntity>> getWorkflowRuns(
    String owner,
    String repo, {
    dynamic workflowId,
    String? branch,
    String? status,
    int page = 1,
    int perPage = 25,
  }) async {
    return _remoteDataSource.getWorkflowRuns(
      owner,
      repo,
      workflowId: workflowId,
      branch: branch,
      status: status,
      page: page,
      perPage: perPage,
    );
  }

  @override
  Future<GithubWorkflowRunEntity> getWorkflowRun(String owner, String repo, int runId) async {
    return _remoteDataSource.getWorkflowRun(owner, repo, runId);
  }

  @override
  Future<List<GithubJobEntity>> getWorkflowRunJobs(String owner, String repo, int runId) async {
    return _remoteDataSource.getWorkflowRunJobs(owner, repo, runId);
  }

  @override
  Future<String> getJobLogs(String owner, String repo, int jobId) async {
    return _remoteDataSource.getJobLogs(owner, repo, jobId);
  }

  @override
  Future<void> dispatchWorkflow(
    String owner,
    String repo,
    dynamic workflowIdOrFile, {
    required String ref,
    Map<String, dynamic>? inputs,
  }) async {
    await _remoteDataSource.dispatchWorkflow(owner, repo, workflowIdOrFile, ref: ref, inputs: inputs);
  }

  @override
  Future<void> cancelWorkflowRun(String owner, String repo, int runId) async {
    await _remoteDataSource.cancelWorkflowRun(owner, repo, runId);
  }

  @override
  Future<void> rerunWorkflowRun(String owner, String repo, int runId) async {
    await _remoteDataSource.rerunWorkflowRun(owner, repo, runId);
  }

  @override
  Future<List<PipelineEntity>> getUnifiedPipelinesForRepo({
    required String owner,
    required String repo,
    required String projectId,
  }) async {
    try {
      final runs = await getWorkflowRuns(owner, repo, perPage: 20);
      final List<PipelineEntity> pipelines = [];

      for (final run in runs) {
        // Fetch jobs for this run to populate stages
        List<PipelineStage> stages = [];
        try {
          final jobs = await getWorkflowRunJobs(owner, repo, run.id);
          stages = jobs.expand((job) {
            if (job.steps.isNotEmpty) {
              return job.steps.map((s) => s.toPipelineStage());
            }
            return [
              PipelineStage(
                name: job.name,
                status: job.mappedStatus,
                durationSeconds: job.durationSeconds,
              ),
            ];
          }).toList();
        } catch (_) {
          // If jobs are not available or restricted, leave stages empty
        }

        pipelines.add(
          run.toPipelineEntity(
            projectId: projectId,
            projectName: '$owner/$repo',
            ownerId: owner,
          ).copyWith(stages: stages),
        );
      }

      return pipelines;
    } catch (_) {
      return [];
    }
  }
}
