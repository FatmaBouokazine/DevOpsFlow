import '../../domain/entities/github_workflow_run_entity.dart';
import '../../domain/entities/pipeline_entity.dart';

class GithubWorkflowRunModel extends GithubWorkflowRunEntity {
  const GithubWorkflowRunModel({
    required super.id,
    required super.name,
    required super.headBranch,
    required super.headSha,
    required super.headCommitMessage,
    required super.event,
    required super.rawStatus,
    super.rawConclusion,
    required super.mappedStatus,
    required super.runNumber,
    required super.htmlUrl,
    required super.createdAt,
    required super.updatedAt,
    required super.actorLogin,
    required super.actorAvatarUrl,
    required super.durationSeconds,
  });

  static PipelineStatus mapGithubStatus(String status, String? conclusion) {
    if (status == 'completed') {
      if (conclusion == 'success') return PipelineStatus.success;
      if (conclusion == 'failure' || conclusion == 'timed_out' || conclusion == 'action_required') {
        return PipelineStatus.failed;
      }
      if (conclusion == 'cancelled') return PipelineStatus.cancelled;
      return PipelineStatus.success;
    }
    if (status == 'in_progress') return PipelineStatus.running;
    if (status == 'queued' || status == 'waiting' || status == 'requested' || status == 'pending') {
      return PipelineStatus.pending;
    }
    return PipelineStatus.running;
  }

  factory GithubWorkflowRunModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val is String) {
        return DateTime.tryParse(val) ?? DateTime.now();
      }
      return DateTime.now();
    }

    final headCommit = json['head_commit'] as Map<String, dynamic>? ?? {};
    final actor = json['actor'] as Map<String, dynamic>? ?? {};

    final createdAt = parseDate(json['created_at']);
    final updatedAt = parseDate(json['updated_at']);

    final rawStatus = json['status'] as String? ?? 'completed';
    final rawConclusion = json['conclusion'] as String?;
    final mappedStatus = mapGithubStatus(rawStatus, rawConclusion);

    int duration = updatedAt.difference(createdAt).inSeconds;
    if (duration < 0) duration = 60;
    if (rawStatus == 'in_progress') {
      duration = DateTime.now().difference(createdAt).inSeconds;
    }

    return GithubWorkflowRunModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Workflow Run',
      headBranch: json['head_branch'] as String? ?? 'main',
      headSha: json['head_sha'] as String? ?? '',
      headCommitMessage: headCommit['message'] as String? ?? 'commit: automated push',
      event: json['event'] as String? ?? 'push',
      rawStatus: rawStatus,
      rawConclusion: rawConclusion,
      mappedStatus: mappedStatus,
      runNumber: (json['run_number'] as num?)?.toInt() ?? 1,
      htmlUrl: json['html_url'] as String? ?? '',
      createdAt: createdAt,
      updatedAt: updatedAt,
      actorLogin: actor['login'] as String? ?? 'GitHub Actions',
      actorAvatarUrl: actor['avatar_url'] as String? ?? '',
      durationSeconds: duration,
    );
  }
}
