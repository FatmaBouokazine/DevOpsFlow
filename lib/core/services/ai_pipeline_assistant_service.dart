class AiAnalysisResult {
  final String category;
  final String summary;
  final List<String> rootCauses;
  final List<String> suggestedFixes;
  final List<String> recommendedCommands;
  final String educationalConcept;
  final bool sanitizedSecrets;

  const AiAnalysisResult({
    required this.category,
    required this.summary,
    required this.rootCauses,
    required this.suggestedFixes,
    required this.recommendedCommands,
    required this.educationalConcept,
    this.sanitizedSecrets = true,
  });
}

class AiPipelineAssistantService {
  AiPipelineAssistantService._();
  static final AiPipelineAssistantService instance = AiPipelineAssistantService._();

  // Pattern to detect and scrub API tokens, secrets, Bearer tokens, private keys
  static final RegExp _secretPattern = RegExp(
    r'(Bearer\s+[A-Za-z0-9\-\._~\+\/]+=*)|(ghp_[A-Za-z0-9]{36})|(github_pat_[A-Za-z0-9_]{82})|(AIza[0-9A-Za-z-_]{35})|([a-zA-Z0-9_-]{20,}:[a-zA-Z0-9_-]{20,})',
    caseSensitive: false,
  );

  String sanitizeLogs(String rawLogs) {
    return rawLogs.replaceAllMapped(_secretPattern, (match) => '***REDACTED_SECRET***');
  }

  AiAnalysisResult analyzeFailure({
    required String pipelineName,
    required String stageName,
    required String logs,
  }) {
    final cleanLogs = sanitizeLogs(logs).toLowerCase();

    // 1. Security Compliance & Vulnerability Scan Failure
    if (cleanLogs.contains('cve-') ||
        cleanLogs.contains('trivy') ||
        cleanLogs.contains('vulnerability') ||
        cleanLogs.contains('security gate') ||
        stageName.toLowerCase().contains('security')) {
      return const AiAnalysisResult(
        category: 'Security Vulnerability Gate',
        summary: 'The build was blocked by a security gate due to high/critical CVE vulnerabilities detected in dependencies or base images.',
        rootCauses: [
          'Vulnerable third-party package detected in manifest.',
          'Base container image contains unpatched system libraries.',
          'Security policy threshold (CVSS score > 7.0) exceeded.',
        ],
        suggestedFixes: [
          'Upgrade the affected package to the patched upstream version.',
          'Use a distroless or updated base image in your Dockerfile (e.g. alpine:3.20 or debian:bookworm-slim).',
          'Add a security ignore exception in .trivyignore only if the CVE is false-positive or mitigated.',
        ],
        recommendedCommands: [
          'trivy image <your-image-tag>',
          'flutter pub outdated',
          'npm audit fix',
        ],
        educationalConcept: 'DevSecOps shifts security left by testing for vulnerabilities in CI before code reaches staging or production environments.',
      );
    }

    // 2. Unit & Widget Test Failure
    if (cleanLogs.contains('test failed') ||
        cleanLogs.contains('expected:') ||
        cleanLogs.contains('assertion') ||
        cleanLogs.contains('failing tests:') ||
        stageName.toLowerCase().contains('test')) {
      return const AiAnalysisResult(
        category: 'Automated Test Regression',
        summary: 'One or more automated unit, widget, or integration tests failed during workflow verification.',
        rootCauses: [
          'An assertion returned false (actual output did not match expected expectation).',
          'A pending asynchronous timer or unawaited Future leaked beyond widget teardown.',
          'Mock data contract changed without updating test fixtures.',
        ],
        suggestedFixes: [
          'Run tests locally with stack traces to inspect the exact failing line.',
          'Verify asynchronous operations use pumpAndSettle() or properly await Futures.',
          'Update test assertions if the business logic change was intentional.',
        ],
        recommendedCommands: [
          'flutter test --reporter=expanded',
          'flutter test --plain-name "YourTestName"',
        ],
        educationalConcept: 'Continuous Integration ensures that newly merged commits maintain backwards compatibility and do not break established regression test suites.',
      );
    }

    // 3. Docker Container Build & Registry Push
    if (cleanLogs.contains('docker') ||
        cleanLogs.contains('dockerfile') ||
        cleanLogs.contains('layer') ||
        cleanLogs.contains('push access denied') ||
        stageName.toLowerCase().contains('docker')) {
      return const AiAnalysisResult(
        category: 'Container Build & Registry Error',
        summary: 'Docker image packaging failed during build command execution or registry authentication.',
        rootCauses: [
          'Missing build context file referenced in Dockerfile COPY instruction.',
          'Expired or missing credentials for container registry (GHCR / DockerHub / GCR).',
          'Multi-stage build step exited with non-zero code.',
        ],
        suggestedFixes: [
          'Verify that secrets.CR_PAT or secrets.DOCKER_PASSWORD is valid in repository settings.',
          'Check .dockerignore to ensure required source files are not excluded.',
          'Build container locally using "docker build -t test ." to isolate the error.',
        ],
        recommendedCommands: [
          'docker build --no-cache -t local-test .',
          'docker login ghcr.io -u <username>',
        ],
        educationalConcept: 'Containerization packages code and system libraries together, guaranteeing identical behavior across staging and production clusters.',
      );
    }

    // 4. Dependency Resolution & Version Conflicts
    if (cleanLogs.contains('version solving failed') ||
        cleanLogs.contains('conflict') ||
        cleanLogs.contains('could not resolve') ||
        cleanLogs.contains('pub get failed')) {
      return const AiAnalysisResult(
        category: 'Dependency Version Solving Conflict',
        summary: 'Package manager could not find a set of package versions compatible with all dependency constraints.',
        rootCauses: [
          'Two packages require mutually incompatible versions of a shared transitive dependency.',
          'SDK constraint mismatch between runner environment and pubspec.yaml.',
        ],
        suggestedFixes: [
          'Upgrade the restrictive package constraint to a newer major/minor version.',
          'Run "flutter pub outdated" to inspect version incompatibilities.',
          'Commit pubspec.lock to ensure reproducible builds across runners.',
        ],
        recommendedCommands: [
          'flutter pub outdated',
          'flutter pub upgrade',
        ],
        educationalConcept: 'Semantic versioning (SemVer) allows automated dependency management while preventing breaking API changes from destabilizing builds.',
      );
    }

    // 5. Default General Failure Analysis
    return AiAnalysisResult(
      category: 'Build Workflow Step Failure',
      summary: 'Pipeline stage "$stageName" terminated unexpectedly with exit code 1.',
      rootCauses: [
        'An environment variable or required repository secret was undefined.',
        'Compiler error, syntax mistake, or linter check failed.',
        'Runner machine ran out of timeout budget (e.g. 60m default).',
      ],
      suggestedFixes: [
        'Verify required environment variables in GitHub Repository > Settings > Secrets and variables > Actions.',
        'Review the console log output above for the first [ERROR] or stack trace.',
        'Re-run the workflow with debug logging enabled (ACTIONS_RUNNER_DEBUG=true).',
      ],
      recommendedCommands: [
        'git status',
        'flutter analyze',
      ],
      educationalConcept: 'CI/CD pipelines automate building, testing, and deployment to deliver software updates to end users rapidly and reliably.',
    );
  }
}
