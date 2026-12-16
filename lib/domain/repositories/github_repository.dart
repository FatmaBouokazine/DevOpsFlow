import '../entities/github_user_entity.dart';
import '../entities/github_repo_entity.dart';
import '../entities/github_workflow_entity.dart';
import '../entities/github_workflow_run_entity.dart';
import '../entities/github_job_entity.dart';
import '../entities/pipeline_entity.dart';

abstract class GithubRepository {
  Future<bool> isConnected();
  Future<GithubUserEntity?> connectAccount(String personalAccessToken);
  Future<void> disconnectAccount();
  Future<GithubUserEntity?> getCurrentUser();
  Future<List<GithubRepoEntity>> getRepositories({int page = 1, int perPage = 30});
  Future<GithubRepoEntity> getRepository(String owner, String repo);
  Future<List<GithubWorkflowEntity>> getWorkflows(String owner, String repo);
  Future<List<GithubWorkflowRunEntity>> getWorkflowRuns(
    String owner,
    String repo, {
    dynamic workflowId,
    String? branch,
    String? status,
    int page = 1,
    int perPage = 25,
  });
  Future<GithubWorkflowRunEntity> getWorkflowRun(String owner, String repo, int runId);
  Future<List<GithubJobEntity>> getWorkflowRunJobs(String owner, String repo, int runId);
  Future<String> getJobLogs(String owner, String repo, int jobId);
  Future<void> dispatchWorkflow(
    String owner,
    String repo,
    dynamic workflowIdOrFile, {
    required String ref,
    Map<String, dynamic>? inputs,
  });
  Future<void> cancelWorkflowRun(String owner, String repo, int runId);
  Future<void> rerunWorkflowRun(String owner, String repo, int runId);

  /// Converts and syncs GitHub Actions runs as unified PipelineEntity items
  Future<List<PipelineEntity>> getUnifiedPipelinesForRepo({
    required String owner,
    required String repo,
    required String projectId,
  });
}
