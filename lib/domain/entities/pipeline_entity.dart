enum PipelineStatus {
  success,
  failed,
  running,
  pending,
  cancelled,
}

enum StageStatus {
  success,
  failed,
  running,
  pending,
  skipped,
}

class PipelineStage {
  final String name;
  final StageStatus status;
  final int durationSeconds;

  const PipelineStage({
    required this.name,
    required this.status,
    required this.durationSeconds,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'status': status.name,
      'durationSeconds': durationSeconds,
    };
  }

  factory PipelineStage.fromMap(Map<String, dynamic> map) {
    return PipelineStage(
      name: map['name'] as String? ?? 'Stage',
      status: StageStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => StageStatus.pending,
      ),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
    );
  }
}

class PipelineEntity {
  final String id;
  final String projectId;
  final String projectName;
  final String ownerId;
  final String name;
  final String branch;
  final String commitHash;
  final String commitMessage;
  final PipelineStatus status;
  final DateTime startedAt;
  final int durationSeconds;
  final String triggeredBy;
  final int buildNumber;
  final List<PipelineStage> stages;
  final String? logSummary;

  const PipelineEntity({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.ownerId,
    required this.name,
    required this.branch,
    required this.commitHash,
    required this.commitMessage,
    required this.status,
    required this.startedAt,
    required this.durationSeconds,
    required this.triggeredBy,
    required this.buildNumber,
    required this.stages,
    this.logSummary,
  });

  PipelineEntity copyWith({
    String? id,
    String? projectId,
    String? projectName,
    String? ownerId,
    String? name,
    String? branch,
    String? commitHash,
    String? commitMessage,
    PipelineStatus? status,
    DateTime? startedAt,
    int? durationSeconds,
    String? triggeredBy,
    int? buildNumber,
    List<PipelineStage>? stages,
    String? logSummary,
  }) {
    return PipelineEntity(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      branch: branch ?? this.branch,
      commitHash: commitHash ?? this.commitHash,
      commitMessage: commitMessage ?? this.commitMessage,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      triggeredBy: triggeredBy ?? this.triggeredBy,
      buildNumber: buildNumber ?? this.buildNumber,
      stages: stages ?? this.stages,
      logSummary: logSummary ?? this.logSummary,
    );
  }
}
