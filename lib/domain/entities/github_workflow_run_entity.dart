import 'pipeline_entity.dart';

class GithubWorkflowRunEntity {
  final int id;
  final String name;
  final String headBranch;
  final String headSha;
  final String headCommitMessage;
  final String event;
  final String rawStatus;
  final String? rawConclusion;
  final PipelineStatus mappedStatus;
  final int runNumber;
  final String htmlUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String actorLogin;
  final String actorAvatarUrl;
  final int durationSeconds;

  const GithubWorkflowRunEntity({
    required this.id,
    required this.name,
    required this.headBranch,
    required this.headSha,
    required this.headCommitMessage,
    required this.event,
    required this.rawStatus,
    this.rawConclusion,
    required this.mappedStatus,
    required this.runNumber,
    required this.htmlUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.actorLogin,
    required this.actorAvatarUrl,
    required this.durationSeconds,
  });

  /// Map GitHub workflow run into the unified PipelineEntity
  PipelineEntity toPipelineEntity({required String projectId, required String projectName, required String ownerId}) {
    return PipelineEntity(
      id: 'gh_$id',
      projectId: projectId,
      projectName: projectName,
      ownerId: ownerId,
      name: name,
      branch: headBranch,
      commitHash: headSha.length > 7 ? headSha.substring(0, 7) : headSha,
      commitMessage: headCommitMessage,
      status: mappedStatus,
      startedAt: createdAt,
      durationSeconds: durationSeconds,
      triggeredBy: actorLogin,
      buildNumber: runNumber,
      stages: const [],
      logSummary: 'GitHub Actions Run #$runNumber • Event: $event • Head: ${headSha.length > 7 ? headSha.substring(0, 7) : headSha}',
    );
  }
}
