enum DeploymentEnvironment {
  production,
  staging,
  preview,
}

enum DeploymentStatus {
  success,
  failed,
  deploying,
  rolledBack,
}

class DeploymentEntity {
  final String id;
  final String projectId;
  final String projectName;
  final String ownerId;
  final DeploymentEnvironment environment;
  final String version;
  final DeploymentStatus status;
  final DateTime deployedAt;
  final String deployedBy;
  final String url;
  final String commitHash;

  const DeploymentEntity({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.ownerId,
    required this.environment,
    required this.version,
    required this.status,
    required this.deployedAt,
    required this.deployedBy,
    required this.url,
    required this.commitHash,
  });

  DeploymentEntity copyWith({
    String? id,
    String? projectId,
    String? projectName,
    String? ownerId,
    DeploymentEnvironment? environment,
    String? version,
    DeploymentStatus? status,
    DateTime? deployedAt,
    String? deployedBy,
    String? url,
    String? commitHash,
  }) {
    return DeploymentEntity(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      ownerId: ownerId ?? this.ownerId,
      environment: environment ?? this.environment,
      version: version ?? this.version,
      status: status ?? this.status,
      deployedAt: deployedAt ?? this.deployedAt,
      deployedBy: deployedBy ?? this.deployedBy,
      url: url ?? this.url,
      commitHash: commitHash ?? this.commitHash,
    );
  }
}
