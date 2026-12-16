import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/activity_entity.dart';

class ActivityModel extends ActivityEntity {
  const ActivityModel({
    required super.id,
    required super.ownerId,
    required super.projectId,
    required super.projectName,
    required super.type,
    required super.title,
    required super.description,
    required super.status,
    required super.createdAt,
  });

  factory ActivityModel.fromEntity(ActivityEntity entity) {
    return ActivityModel(
      id: entity.id,
      ownerId: entity.ownerId,
      projectId: entity.projectId,
      projectName: entity.projectName,
      type: entity.type,
      title: entity.title,
      description: entity.description,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }

  factory ActivityModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return ActivityModel(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      projectId: map['projectId'] as String? ?? '',
      projectName: map['projectName'] as String? ?? '',
      type: ActivityType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ActivityType.pipelineRun,
      ),
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      status: map['status'] as String? ?? 'success',
      createdAt: parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'projectId': projectId,
      'projectName': projectName,
      'type': type.name,
      'title': title,
      'description': description,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
