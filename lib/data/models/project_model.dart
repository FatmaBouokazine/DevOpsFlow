import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/project_entity.dart';

class ProjectModel extends ProjectEntity {
  const ProjectModel({
    required super.id,
    required super.ownerId,
    required super.name,
    required super.description,
    required super.repositoryName,
    super.isPrivate,
    super.defaultBranch,
    required super.createdAt,
    required super.updatedAt,
    super.pipelineCount,
  });

  factory ProjectModel.fromEntity(ProjectEntity entity) {
    return ProjectModel(
      id: entity.id,
      ownerId: entity.ownerId,
      name: entity.name,
      description: entity.description,
      repositoryName: entity.repositoryName,
      isPrivate: entity.isPrivate,
      defaultBranch: entity.defaultBranch,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      pipelineCount: entity.pipelineCount,
    );
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return ProjectModel(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      name: map['name'] as String? ?? 'Untitled Project',
      description: map['description'] as String? ?? '',
      repositoryName: map['repositoryName'] as String? ?? '',
      isPrivate: map['isPrivate'] as bool? ?? true,
      defaultBranch: map['defaultBranch'] as String? ?? 'main',
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
      pipelineCount: (map['pipelineCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'repositoryName': repositoryName,
      'isPrivate': isPrivate,
      'defaultBranch': defaultBranch,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'pipelineCount': pipelineCount,
    };
  }
}
