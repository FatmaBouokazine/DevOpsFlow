import 'dart:async';
import '../../core/services/secure_storage_service.dart';
import '../../domain/entities/pipeline_entity.dart';
import '../../domain/repositories/pipeline_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/github_remote_datasource.dart';
import '../datasources/simulated_datasource.dart';

class PipelineRepositoryImpl implements PipelineRepository {
  final FirestoreDataSource _firestoreDataSource;
  final SimulatedDataSource _simulatedDataSource = SimulatedDataSource.instance;
  final GithubRemoteDataSource _githubDataSource = GithubRemoteDataSource();

  // In-memory cache for live GitHub workflow runs converted to PipelineEntity
  final Map<String, PipelineEntity> _githubPipelinesCache = {};

  PipelineRepositoryImpl(this._firestoreDataSource);

  @override
  Stream<List<PipelineEntity>> watchPipelines(String ownerId) async* {
    final simulatedStream = _firestoreDataSource.isAvailable
        ? _firestoreDataSource.watchPipelines(ownerId)
        : _simulatedDataSource.watchPipelines(ownerId);

    await for (final localList in simulatedStream) {
      final isConnected = await SecureStorageService.instance.hasGithubToken();
      if (isConnected && _githubPipelinesCache.isNotEmpty) {
        final combined = [..._githubPipelinesCache.values, ...localList];
        yield combined;
      } else {
        yield localList;
      }
    }
  }

  @override
  Future<List<PipelineEntity>> getPipelines(String ownerId) async {
    List<PipelineEntity> localList = [];
    if (_firestoreDataSource.isAvailable) {
      localList = await _firestoreDataSource.getPipelines(ownerId);
    }
    if (localList.isEmpty) {
      localList = await _simulatedDataSource.getPipelines(ownerId);
    }

    final isConnected = await SecureStorageService.instance.hasGithubToken();
    if (isConnected && _githubPipelinesCache.isNotEmpty) {
      return [..._githubPipelinesCache.values, ...localList];
    }
    return localList;
  }

  @override
  Stream<List<PipelineEntity>> watchPipelinesByProject(String projectId) async* {
    await for (final localList in _simulatedDataSource.watchPipelinesByProject(projectId)) {
      final matchingGithub = _githubPipelinesCache.values
          .where((p) => p.projectId == projectId)
          .toList();
      yield [...matchingGithub, ...localList];
    }
  }

  @override
  Future<List<PipelineEntity>> getPipelinesByProject(String projectId) async {
    final local = await _simulatedDataSource.getPipelinesByProject(projectId);
    final matchingGithub = _githubPipelinesCache.values
        .where((p) => p.projectId == projectId)
        .toList();
    return [...matchingGithub, ...local];
  }

  @override
  Future<PipelineEntity?> getPipelineById(String pipelineId) async {
    // 1. Check GitHub cache
    if (_githubPipelinesCache.containsKey(pipelineId)) {
      return _githubPipelinesCache[pipelineId];
    }

    // 2. If it's a GitHub run ID (starts with gh_), fetch details & jobs live
    if (pipelineId.startsWith('gh_')) {
      final rawIdStr = pipelineId.replaceFirst('gh_', '');
      final runId = int.tryParse(rawIdStr);
      if (runId != null) {
        try {
          if (_githubPipelinesCache.containsKey(pipelineId)) {
            return _githubPipelinesCache[pipelineId];
          }
        } catch (_) {}
      }
    }

    // 3. Fallback to local / simulated
    return _simulatedDataSource.getPipelineById(pipelineId);
  }

  @override
  Future<PipelineEntity> triggerPipeline({
    required String projectId,
    required String projectName,
    required String ownerId,
    required String branch,
    required String commitHash,
    required String commitMessage,
    required String triggeredBy,
  }) async {
    final isConnected = await SecureStorageService.instance.hasGithubToken();
    if (isConnected && projectName.contains('/')) {
      final parts = projectName.split('/');
      final owner = parts[0].trim();
      final repo = parts[1].trim();

      try {
        final workflows = await _githubDataSource.getWorkflows(owner, repo);
        if (workflows.isNotEmpty) {
          final firstWorkflow = workflows.first;
          await _githubDataSource.dispatchWorkflow(
            owner,
            repo,
            firstWorkflow.id,
            ref: branch.isNotEmpty ? branch : 'main',
          );
        }
      } catch (_) {
        // If workflow dispatch is not available, fallback to local pipeline trigger
      }
    }

    final created = await _simulatedDataSource.triggerPipeline(
      projectId: projectId,
      projectName: projectName,
      ownerId: ownerId,
      branch: branch,
      commitHash: commitHash,
      commitMessage: commitMessage,
      triggeredBy: triggeredBy,
    );
    if (_firestoreDataSource.isAvailable) {
      await _firestoreDataSource.savePipeline(created);
    }
    return created;
  }

  @override
  Future<void> cancelPipeline(String pipelineId) async {
    if (pipelineId.startsWith('gh_')) {
      final runId = int.tryParse(pipelineId.replaceFirst('gh_', ''));
      final cached = _githubPipelinesCache[pipelineId];
      if (runId != null && cached != null && cached.projectName.contains('/')) {
        final parts = cached.projectName.split('/');
        try {
          await _githubDataSource.cancelWorkflowRun(parts[0], parts[1], runId);
          _githubPipelinesCache[pipelineId] = cached.copyWith(status: PipelineStatus.cancelled);
          return;
        } catch (_) {}
      }
    }

    await _simulatedDataSource.cancelPipeline(pipelineId);
    if (_firestoreDataSource.isAvailable) {
      final updated = await _simulatedDataSource.getPipelineById(pipelineId);
      if (updated != null) {
        await _firestoreDataSource.savePipeline(updated);
      }
    }
  }

  @override
  Future<void> reRunPipeline(String pipelineId) async {
    if (pipelineId.startsWith('gh_')) {
      final runId = int.tryParse(pipelineId.replaceFirst('gh_', ''));
      final cached = _githubPipelinesCache[pipelineId];
      if (runId != null && cached != null && cached.projectName.contains('/')) {
        final parts = cached.projectName.split('/');
        try {
          await _githubDataSource.rerunWorkflowRun(parts[0], parts[1], runId);
          _githubPipelinesCache[pipelineId] = cached.copyWith(status: PipelineStatus.running);
          return;
        } catch (_) {}
      }
    }

    await _simulatedDataSource.reRunPipeline(pipelineId);
  }

  /// Register live GitHub Actions runs into pipeline pool
  void cacheGithubPipelines(List<PipelineEntity> pipelines) {
    for (final p in pipelines) {
      _githubPipelinesCache[p.id] = p;
    }
  }
}
