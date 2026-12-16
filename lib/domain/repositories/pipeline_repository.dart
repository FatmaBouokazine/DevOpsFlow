import '../entities/pipeline_entity.dart';

abstract class PipelineRepository {
  Stream<List<PipelineEntity>> watchPipelines(String ownerId);
  Future<List<PipelineEntity>> getPipelines(String ownerId);
  Stream<List<PipelineEntity>> watchPipelinesByProject(String projectId);
  Future<List<PipelineEntity>> getPipelinesByProject(String projectId);
  Future<PipelineEntity?> getPipelineById(String pipelineId);
  Future<PipelineEntity> triggerPipeline({
    required String projectId,
    required String projectName,
    required String ownerId,
    required String branch,
    required String commitHash,
    required String commitMessage,
    required String triggeredBy,
  });
  Future<void> cancelPipeline(String pipelineId);
  Future<void> reRunPipeline(String pipelineId);
}
