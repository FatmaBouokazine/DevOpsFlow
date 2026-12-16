import '../../core/services/github_api_service.dart';
import '../models/github_user_model.dart';
import '../models/github_repo_model.dart';
import '../models/github_workflow_model.dart';
import '../models/github_workflow_run_model.dart';
import '../models/github_job_model.dart';

class GithubRemoteDataSource {
  final GithubApiService _api = GithubApiService.instance;

  Future<GithubUserModel> getAuthenticatedUser([String? overrideToken]) async {
    final json = await _api.getAuthenticatedUser(overrideToken);
    return GithubUserModel.fromJson(json);
  }

  Future<List<GithubRepoModel>> getUserRepositories({int page = 1, int perPage = 30}) async {
    final list = await _api.getUserRepositories(page: page, perPage: perPage);
    return list.map((json) => GithubRepoModel.fromJson(json)).toList();
  }

  Future<GithubRepoModel> getRepository(String owner, String repo) async {
    final json = await _api.getRepository(owner, repo);
    return GithubRepoModel.fromJson(json);
  }

  Future<List<GithubWorkflowModel>> getWorkflows(String owner, String repo) async {
    final list = await _api.getWorkflows(owner, repo);
    return list.map((json) => GithubWorkflowModel.fromJson(json)).toList();
  }

  Future<List<GithubWorkflowRunModel>> getWorkflowRuns(
    String owner,
    String repo, {
    dynamic workflowId,
    String? branch,
    String? status,
    int page = 1,
    int perPage = 25,
  }) async {
    final list = await _api.getWorkflowRuns(
      owner,
      repo,
      workflowId: workflowId,
      branch: branch,
      status: status,
      page: page,
      perPage: perPage,
    );
    return list.map((json) => GithubWorkflowRunModel.fromJson(json)).toList();
  }

  Future<GithubWorkflowRunModel> getWorkflowRun(String owner, String repo, int runId) async {
    final json = await _api.getWorkflowRun(owner, repo, runId);
    return GithubWorkflowRunModel.fromJson(json);
  }

  Future<List<GithubJobModel>> getWorkflowRunJobs(String owner, String repo, int runId) async {
    final list = await _api.getWorkflowRunJobs(owner, repo, runId);
    return list.map((json) => GithubJobModel.fromJson(json)).toList();
  }

  Future<String> getJobLogs(String owner, String repo, int jobId) async {
    return _api.getJobLogs(owner, repo, jobId);
  }

  Future<void> dispatchWorkflow(
    String owner,
    String repo,
    dynamic workflowIdOrFile, {
    required String ref,
    Map<String, dynamic>? inputs,
  }) async {
    await _api.dispatchWorkflow(owner, repo, workflowIdOrFile, ref: ref, inputs: inputs);
  }

  Future<void> cancelWorkflowRun(String owner, String repo, int runId) async {
    await _api.cancelWorkflowRun(owner, repo, runId);
  }

  Future<void> rerunWorkflowRun(String owner, String repo, int runId) async {
    await _api.rerunWorkflowRun(owner, repo, runId);
  }
}
