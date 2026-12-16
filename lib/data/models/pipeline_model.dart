import 'package:cloud_firestore/cloud_firestore.dart' hide PipelineStage;
import '../../domain/entities/pipeline_entity.dart';

class PipelineModel extends PipelineEntity {
  const PipelineModel({
    required super.id,
    required super.projectId,
    required super.projectName,
    required super.ownerId,
    required super.name,
    required super.branch,
    required super.commitHash,
    required super.commitMessage,
    required super.status,
    required super.startedAt,
    required super.durationSeconds,
    required super.triggeredBy,
    required super.buildNumber,
    required super.stages,
    super.logSummary,
  });

  factory PipelineModel.fromEntity(PipelineEntity entity) {
    return PipelineModel(
      id: entity.id,
      projectId: entity.projectId,
      projectName: entity.projectName,
      ownerId: entity.ownerId,
      name: entity.name,
      branch: entity.branch,
      commitHash: entity.commitHash,
      commitMessage: entity.commitMessage,
      status: entity.status,
      startedAt: entity.startedAt,
      durationSeconds: entity.durationSeconds,
      triggeredBy: entity.triggeredBy,
      buildNumber: entity.buildNumber,
      stages: entity.stages,
      logSummary: entity.logSummary,
    );
  }

  factory PipelineModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    final rawStages = map['stages'] as List<dynamic>? ?? [];
    final stages = rawStages.map((s) {
      if (s is Map<String, dynamic>) {
        return PipelineStage.fromMap(s);
      }
      return const PipelineStage(
        name: 'Build',
        status: StageStatus.success,
        durationSeconds: 30,
      );
    }).toList();

    return PipelineModel(
      id: id,
      projectId: map['projectId'] as String? ?? '',
      projectName: map['projectName'] as String? ?? 'Repository',
      ownerId: map['ownerId'] as String? ?? '',
      name: map['name'] as String? ?? 'Build & Test Workflow',
      branch: map['branch'] as String? ?? 'main',
      commitHash: map['commitHash'] as String? ?? 'a1b2c3d',
      commitMessage: map['commitMessage'] as String? ?? 'ci: pipeline execution',
      status: PipelineStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PipelineStatus.success,
      ),
      startedAt: parseDate(map['startedAt']),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 120,
      triggeredBy: map['triggeredBy'] as String? ?? 'GitHub Actions',
      buildNumber: (map['buildNumber'] as num?)?.toInt() ?? 1,
      stages: stages,
      logSummary: map['logSummary'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'projectName': projectName,
      'ownerId': ownerId,
      'name': name,
      'branch': branch,
      'commitHash': commitHash,
      'commitMessage': commitMessage,
      'status': status.name,
      'startedAt': Timestamp.fromDate(startedAt),
      'durationSeconds': durationSeconds,
      'triggeredBy': triggeredBy,
      'buildNumber': buildNumber,
      'stages': stages.map((s) => s.toMap()).toList(),
      'logSummary': logSummary,
    };
  }
}
