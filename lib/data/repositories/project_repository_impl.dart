import '../../domain/entities/project_entity.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/simulated_datasource.dart';
import '../models/project_model.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final FirestoreDataSource _firestoreDataSource;
  final SimulatedDataSource _simulatedDataSource = SimulatedDataSource.instance;

  ProjectRepositoryImpl(this._firestoreDataSource);

  @override
  Stream<List<ProjectEntity>> watchProjects(String ownerId) {
    if (_firestoreDataSource.isAvailable) {
      return _firestoreDataSource.watchProjects(ownerId);
    }
    return _simulatedDataSource.watchProjects(ownerId);
  }

  @override
  Future<List<ProjectEntity>> getProjects(String ownerId) async {
    if (_firestoreDataSource.isAvailable) {
      final list = await _firestoreDataSource.getProjects(ownerId);
      if (list.isNotEmpty) return list;
    }
    return _simulatedDataSource.getProjects(ownerId);
  }

  @override
  Future<ProjectEntity?> getProjectById(String projectId) async {
    return _simulatedDataSource.getProjectById(projectId);
  }

  @override
  Future<ProjectEntity> createProject(ProjectEntity project) async {
    final model = ProjectModel.fromEntity(project);
    final created = await _simulatedDataSource.createProject(model);
    if (_firestoreDataSource.isAvailable) {
      await _firestoreDataSource.saveProject(created);
    }
    return created;
  }

  @override
  Future<void> updateProject(ProjectEntity project) async {
    final model = ProjectModel.fromEntity(project);
    await _simulatedDataSource.updateProject(model);
    if (_firestoreDataSource.isAvailable) {
      await _firestoreDataSource.saveProject(model);
    }
  }

  @override
  Future<void> deleteProject(String projectId) async {
    await _simulatedDataSource.deleteProject(projectId);
    if (_firestoreDataSource.isAvailable) {
      await _firestoreDataSource.deleteProject(projectId);
    }
  }
}
