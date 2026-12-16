import '../../domain/entities/deployment_entity.dart';
import '../../domain/repositories/deployment_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/simulated_datasource.dart';

class DeploymentRepositoryImpl implements DeploymentRepository {
  final FirestoreDataSource _firestoreDataSource;
  final SimulatedDataSource _simulatedDataSource = SimulatedDataSource.instance;

  DeploymentRepositoryImpl(this._firestoreDataSource);

  @override
  Stream<List<DeploymentEntity>> watchDeployments(String ownerId) {
    if (_firestoreDataSource.isAvailable) {
      return _firestoreDataSource.watchDeployments(ownerId);
    }
    return _simulatedDataSource.watchDeployments(ownerId);
  }

  @override
  Future<List<DeploymentEntity>> getDeployments(String ownerId) async {
    if (_firestoreDataSource.isAvailable) {
      final list = await _firestoreDataSource.getDeployments(ownerId);
      if (list.isNotEmpty) return list;
    }
    return _simulatedDataSource.getDeployments(ownerId);
  }

  @override
  Stream<List<DeploymentEntity>> watchDeploymentsByProject(String projectId) {
    return _simulatedDataSource.watchDeploymentsByProject(projectId);
  }

  @override
  Future<List<DeploymentEntity>> getDeploymentsByProject(String projectId) async {
    return _simulatedDataSource.getDeploymentsByProject(projectId);
  }

  @override
  Future<DeploymentEntity> triggerDeployment({
    required String projectId,
    required String projectName,
    required String ownerId,
    required DeploymentEnvironment environment,
    required String version,
    required String deployedBy,
    required String url,
    required String commitHash,
  }) async {
    final created = await _simulatedDataSource.triggerDeployment(
      projectId: projectId,
      projectName: projectName,
      ownerId: ownerId,
      environment: environment,
      version: version,
      deployedBy: deployedBy,
      url: url,
      commitHash: commitHash,
    );
    if (_firestoreDataSource.isAvailable) {
      await _firestoreDataSource.saveDeployment(created);
    }
    return created;
  }

  @override
  Future<void> rollbackDeployment(String deploymentId) async {
    await _simulatedDataSource.rollbackDeployment(deploymentId);
  }
}
