import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'secure_storage_service.dart';

class GithubApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isRateLimit;
  final DateTime? rateLimitReset;

  GithubApiException({
    required this.message,
    this.statusCode,
    this.isRateLimit = false,
    this.rateLimitReset,
  });

  @override
  String toString() => message;
}

class GithubApiService {
  GithubApiService._();
  static final GithubApiService instance = GithubApiService._();

  late final Dio _dio = _createDio();
  int? _rateLimitRemaining;
  DateTime? _rateLimitReset;

  int? get rateLimitRemaining => _rateLimitRemaining;
  DateTime? get rateLimitReset => _rateLimitReset;

  Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.github.com',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/vnd.github+json',
          'X-GitHub-Api-Version': '2022-11-28',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService.instance.getGithubToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Track rate limit headers
          final remaining = response.headers.value('x-ratelimit-remaining');
          final reset = response.headers.value('x-ratelimit-reset');
          if (remaining != null) {
            _rateLimitRemaining = int.tryParse(remaining);
          }
          if (reset != null) {
            final secondsSinceEpoch = int.tryParse(reset);
            if (secondsSinceEpoch != null) {
              _rateLimitReset = DateTime.fromMillisecondsSinceEpoch(secondsSinceEpoch * 1000);
            }
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          debugPrint('[GithubApiService] HTTP Error ${e.response?.statusCode}: ${e.message}');
          return handler.next(e);
        },
      ),
    );

    return dio;
  }

  Never _handleDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String message = 'Failed to communicate with GitHub API.';

    if (data is Map && data['message'] != null) {
      message = data['message'].toString();
    } else if (e.message != null && e.message!.isNotEmpty) {
      message = e.message!;
    }

    if (statusCode == 401) {
      throw GithubApiException(
        message: 'Invalid or expired GitHub Personal Access Token (401 Unauthorized).',
        statusCode: 401,
      );
    } else if (statusCode == 403) {
      final isRateLimit = message.toLowerCase().contains('rate limit');
      throw GithubApiException(
        message: isRateLimit
            ? 'GitHub API rate limit exceeded. Please wait or use a Personal Access Token.'
            : 'Access forbidden: Missing repository permissions.',
        statusCode: 403,
        isRateLimit: isRateLimit,
        rateLimitReset: _rateLimitReset,
      );
    } else if (statusCode == 404) {
      throw GithubApiException(
        message: 'Resource not found on GitHub (404). Check owner and repo names.',
        statusCode: 404,
      );
    }

    throw GithubApiException(
      message: message,
      statusCode: statusCode,
    );
  }

  // 1. Authenticate / Verify User
  Future<Map<String, dynamic>> getAuthenticatedUser([String? overrideToken]) async {
    try {
      final options = overrideToken != null
          ? Options(headers: {'Authorization': 'Bearer $overrideToken'})
          : null;
      final response = await _dio.get('/user', options: options);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 2. User Repositories
  Future<List<Map<String, dynamic>>> getUserRepositories({
    int page = 1,
    int perPage = 30,
    String sort = 'updated',
  }) async {
    try {
      final response = await _dio.get(
        '/user/repos',
        queryParameters: {
          'page': page,
          'per_page': perPage,
          'sort': sort,
          'affiliation': 'owner,collaborator,organization_member',
        },
      );
      final list = response.data as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 3. Repository Details
  Future<Map<String, dynamic>> getRepository(String owner, String repo) async {
    try {
      final response = await _dio.get('/repos/$owner/$repo');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 4. GitHub Actions Workflows
  Future<List<Map<String, dynamic>>> getWorkflows(String owner, String repo) async {
    try {
      final response = await _dio.get('/repos/$owner/$repo/actions/workflows');
      final data = response.data as Map<String, dynamic>;
      final list = (data['workflows'] as List<dynamic>?) ?? [];
      return list.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 5. GitHub Actions Workflow Runs
  Future<List<Map<String, dynamic>>> getWorkflowRuns(
    String owner,
    String repo, {
    dynamic workflowId,
    String? branch,
    String? status,
    int page = 1,
    int perPage = 25,
  }) async {
    try {
      final path = workflowId != null
          ? '/repos/$owner/$repo/actions/workflows/$workflowId/runs'
          : '/repos/$owner/$repo/actions/runs';

      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (branch != null && branch.isNotEmpty) queryParams['branch'] = branch;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;

      final response = await _dio.get(path, queryParameters: queryParams);
      final data = response.data as Map<String, dynamic>;
      final list = (data['workflow_runs'] as List<dynamic>?) ?? [];
      return list.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 6. Workflow Run Details
  Future<Map<String, dynamic>> getWorkflowRun(String owner, String repo, int runId) async {
    try {
      final response = await _dio.get('/repos/$owner/$repo/actions/runs/$runId');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 7. Workflow Run Jobs & Steps
  Future<List<Map<String, dynamic>>> getWorkflowRunJobs(String owner, String repo, int runId) async {
    try {
      final response = await _dio.get('/repos/$owner/$repo/actions/runs/$runId/jobs');
      final data = response.data as Map<String, dynamic>;
      final list = (data['jobs'] as List<dynamic>?) ?? [];
      return list.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 8. Job Logs (Console output)
  Future<String> getJobLogs(String owner, String repo, int jobId) async {
    try {
      final response = await _dio.get<String>(
        '/repos/$owner/$repo/actions/jobs/$jobId/logs',
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: true,
          validateStatus: (status) => status != null && status < 400,
        ),
      );
      return response.data ?? 'No log output available for this job.';
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return 'Logs are no longer available or job has not completed yet.';
      }
      _handleDioError(e);
    }
  }

  // 9. Dispatch (Trigger) Workflow
  Future<void> dispatchWorkflow(
    String owner,
    String repo,
    dynamic workflowIdOrFile, {
    required String ref,
    Map<String, dynamic>? inputs,
  }) async {
    try {
      await _dio.post(
        '/repos/$owner/$repo/actions/workflows/$workflowIdOrFile/dispatches',
        data: {
          'ref': ref,
          if (inputs != null && inputs.isNotEmpty) 'inputs': inputs,
        },
      );
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 10. Cancel Workflow Run
  Future<void> cancelWorkflowRun(String owner, String repo, int runId) async {
    try {
      await _dio.post('/repos/$owner/$repo/actions/runs/$runId/cancel');
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // 11. Re-run Workflow Run
  Future<void> rerunWorkflowRun(String owner, String repo, int runId) async {
    try {
      await _dio.post('/repos/$owner/$repo/actions/runs/$runId/rerun');
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }
}
