import '../../domain/entities/github_job_entity.dart';
import '../../domain/entities/pipeline_entity.dart';

class GithubJobStepModel extends GithubJobStepEntity {
  const GithubJobStepModel({
    required super.name,
    required super.status,
    super.conclusion,
    required super.number,
    required super.mappedStatus,
  });

  static StageStatus mapStepStatus(String status, String? conclusion) {
    if (status == 'completed') {
      if (conclusion == 'success') return StageStatus.success;
      if (conclusion == 'failure') return StageStatus.failed;
      if (conclusion == 'skipped') return StageStatus.skipped;
      return StageStatus.success;
    }
    if (status == 'in_progress') return StageStatus.running;
    return StageStatus.pending;
  }

  factory GithubJobStepModel.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? 'completed';
    final conclusion = json['conclusion'] as String?;
    return GithubJobStepModel(
      name: json['name'] as String? ?? 'Step',
      status: status,
      conclusion: conclusion,
      number: (json['number'] as num?)?.toInt() ?? 1,
      mappedStatus: mapStepStatus(status, conclusion),
    );
  }
}

class GithubJobModel extends GithubJobEntity {
  const GithubJobModel({
    required super.id,
    required super.runId,
    required super.name,
    required super.rawStatus,
    super.rawConclusion,
    required super.mappedStatus,
    required super.startedAt,
    super.completedAt,
    required super.steps,
  });

  factory GithubJobModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val is String) {
        return DateTime.tryParse(val) ?? DateTime.now();
      }
      return DateTime.now();
    }

    final rawStatus = json['status'] as String? ?? 'completed';
    final rawConclusion = json['conclusion'] as String?;
    final mappedStatus = GithubJobStepModel.mapStepStatus(rawStatus, rawConclusion);

    final rawSteps = json['steps'] as List<dynamic>? ?? [];
    final steps = rawSteps.map((s) => GithubJobStepModel.fromJson(s as Map<String, dynamic>)).toList();

    return GithubJobModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      runId: (json['run_id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Job',
      rawStatus: rawStatus,
      rawConclusion: rawConclusion,
      mappedStatus: mappedStatus,
      startedAt: parseDate(json['started_at']),
      completedAt: json['completed_at'] != null ? parseDate(json['completed_at']) : null,
      steps: steps,
    );
  }
}
