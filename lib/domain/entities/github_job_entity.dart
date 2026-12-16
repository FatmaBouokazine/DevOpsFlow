import 'pipeline_entity.dart';

class GithubJobStepEntity {
  final String name;
  final String status;
  final String? conclusion;
  final int number;
  final StageStatus mappedStatus;

  const GithubJobStepEntity({
    required this.name,
    required this.status,
    this.conclusion,
    required this.number,
    required this.mappedStatus,
  });

  PipelineStage toPipelineStage() {
    return PipelineStage(
      name: name,
      status: mappedStatus,
      durationSeconds: 15,
    );
  }
}

class GithubJobEntity {
  final int id;
  final int runId;
  final String name;
  final String rawStatus;
  final String? rawConclusion;
  final StageStatus mappedStatus;
  final DateTime startedAt;
  final DateTime? completedAt;
  final List<GithubJobStepEntity> steps;

  const GithubJobEntity({
    required this.id,
    required this.runId,
    required this.name,
    required this.rawStatus,
    this.rawConclusion,
    required this.mappedStatus,
    required this.startedAt,
    this.completedAt,
    required this.steps,
  });

  int get durationSeconds {
    if (completedAt == null) {
      return DateTime.now().difference(startedAt).inSeconds;
    }
    return completedAt!.difference(startedAt).inSeconds;
  }
}
