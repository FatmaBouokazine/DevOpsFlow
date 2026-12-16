import '../entities/deployment_entity.dart';

abstract class DeploymentRepository {
  Stream<List<DeploymentEntity>> watchDeployments(String ownerId);
  Future<List<DeploymentEntity>> getDeployments(String ownerId);
  Stream<List<DeploymentEntity>> watchDeploymentsByProject(String projectId);
  Future<List<DeploymentEntity>> getDeploymentsByProject(String projectId);
  Future<DeploymentEntity> triggerDeployment({
    required String projectId,
    required String projectName,
    required String ownerId,
    required DeploymentEnvironment environment,
    required String version,
    required String deployedBy,
    required String url,
    required String commitHash,
  });
  Future<void> rollbackDeployment(String deploymentId);
}
