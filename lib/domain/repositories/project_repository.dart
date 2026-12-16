import '../entities/project_entity.dart';

abstract class ProjectRepository {
  Stream<List<ProjectEntity>> watchProjects(String ownerId);
  Future<List<ProjectEntity>> getProjects(String ownerId);
  Future<ProjectEntity?> getProjectById(String projectId);
  Future<ProjectEntity> createProject(ProjectEntity project);
  Future<void> updateProject(ProjectEntity project);
  Future<void> deleteProject(String projectId);
}
