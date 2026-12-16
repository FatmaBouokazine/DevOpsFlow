import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/deployment_entity.dart';

class DeploymentModel extends DeploymentEntity {
  const DeploymentModel({
    required super.id,
    required super.projectId,
    required super.projectName,
    required super.ownerId,
    required super.environment,
    required super.version,
    required super.status,
    required super.deployedAt,
    required super.deployedBy,
    required super.url,
    required super.commitHash,
  });

  factory DeploymentModel.fromEntity(DeploymentEntity entity) {
    return DeploymentModel(
      id: entity.id,
      projectId: entity.projectId,
      projectName: entity.projectName,
      ownerId: entity.ownerId,
      environment: entity.environment,
      version: entity.version,
      status: entity.status,
      deployedAt: entity.deployedAt,
      deployedBy: entity.deployedBy,
      url: entity.url,
      commitHash: entity.commitHash,
    );
  }

  factory DeploymentModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return DeploymentModel(
      id: id,
      projectId: map['projectId'] as String? ?? '',
      projectName: map['projectName'] as String? ?? 'Deployment',
      ownerId: map['ownerId'] as String? ?? '',
      environment: DeploymentEnvironment.values.firstWhere(
        (e) => e.name == map['environment'],
        orElse: () => DeploymentEnvironment.production,
      ),
      version: map['version'] as String? ?? 'v1.0.0',
      status: DeploymentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => DeploymentStatus.success,
      ),
      deployedAt: parseDate(map['deployedAt']),
      deployedBy: map['deployedBy'] as String? ?? 'Automated Bot',
      url: map['url'] as String? ?? 'https://devopsflow.app',
      commitHash: map['commitHash'] as String? ?? '7f3a12c',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'projectName': projectName,
      'ownerId': ownerId,
      'environment': environment.name,
      'version': version,
      'status': status.name,
      'deployedAt': Timestamp.fromDate(deployedAt),
      'deployedBy': deployedBy,
      'url': url,
      'commitHash': commitHash,
    };
  }
}
