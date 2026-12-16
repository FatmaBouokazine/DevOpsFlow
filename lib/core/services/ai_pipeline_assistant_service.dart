import 'package:flutter/foundation.dart' show kIsWeb;

/// Stack technique détecté pour adapter les commandes CI.
enum ProjectTechStack {
  flutter,      // Dart / Flutter
  java,         // Java / Maven / Gradle
  javascript,   // Node.js / npm / yarn
  python,       // Python / pip
  dotnet,       // C# / .NET
  go,           // Go
  rust,         // Rust
  unknown,      // Inconnu / générique
}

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

  // Détection automatique depuis l'environnement (utile si appelé depuis Flutter)
  ProjectTechStack get currentTechStack {
    if (kIsWeb) return ProjectTechStack.javascript;
    // Par défaut on considère Flutter si l'app tourne dans ce contexte
    return ProjectTechStack.flutter;
  }

  // Pattern pour masquer les secrets
  static final RegExp _secretPattern = RegExp(
    r'(Bearer\s+[A-Za-z0-9\-\._~\+\/]+=*)|(ghp_[A-Za-z0-9]{36})|(github_pat_[A-Za-z0-9_]{82})|(AIza[0-9A-Za-z-_]{35})|([a-zA-Z0-9_-]{20,}:[a-zA-Z0-9_-]{20,})',
    caseSensitive: false,
  );

  String sanitizeLogs(String rawLogs) {
    return rawLogs.replaceAllMapped(_secretPattern, (match) => '***REDACTED_SECRET***');
  }

  /// Commandes de test selon le stack technique
  List<String> _testCommands(ProjectTechStack stack) {
    switch (stack) {
      case ProjectTechStack.java:
        return ['mvn test', 'mvn test -Dtest=YourTestName'];
      case ProjectTechStack.javascript:
        return ['npm test', 'npm test -- --testNamePattern="YourTestName"'];
      case ProjectTechStack.python:
        return ['pytest -v', 'pytest -k "YourTestName"'];
      case ProjectTechStack.dotnet:
        return ['dotnet test', 'dotnet test --filter "FullyQualifiedName~YourTestName"'];
      case ProjectTechStack.go:
        return ['go test ./...', 'go test -run YourTestName ./...'];
      case ProjectTechStack.rust:
        return ['cargo test', 'cargo test your_test_name'];
      case ProjectTechStack.flutter:
      case ProjectTechStack.unknown:
      default:
        return ['flutter test --reporter=expanded', 'flutter test --plain-name "YourTestName"'];
    }
  }

  /// Commandes d'analyse statique selon le stack technique
  List<String> _analyzeCommands(ProjectTechStack stack) {
    switch (stack) {
      case ProjectTechStack.java:
        return ['mvn validate', 'mvn checkstyle:check'];
      case ProjectTechStack.javascript:
        return ['npm run lint', 'npx eslint .'];
      case ProjectTechStack.python:
        return ['flake8 .', 'mypy .'];
      case ProjectTechStack.dotnet:
        return ['dotnet build', 'dotnet format --verify-changes'];
      case ProjectTechStack.go:
        return ['go vet ./...', 'golangci-lint run'];
      case ProjectTechStack.rust:
        return ['cargo clippy', 'cargo fmt --check'];
      case ProjectTechStack.flutter:
      case ProjectTechStack.unknown:
      default:
        return ['flutter analyze'];
    }
  }

  /// Commandes de gestion des dépendances selon le stack technique
  List<String> _dependencyCommands(ProjectTechStack stack) {
    switch (stack) {
      case ProjectTechStack.java:
        return ['mvn dependency:tree', 'mvn versions:display-dependency-updates'];
      case ProjectTechStack.javascript:
        return ['npm outdated', 'npm update'];
      case ProjectTechStack.python:
        return ['pip list --outdated', 'pip install -r requirements.txt --upgrade'];
      case ProjectTechStack.dotnet:
        return ['dotnet list package --outdated', 'dotnet add package'];
      case ProjectTechStack.go:
        return ['go list -m all', 'go get ./...'];
      case ProjectTechStack.rust:
        return ['cargo outdated', 'cargo update'];
      case ProjectTechStack.flutter:
      case ProjectTechStack.unknown:
      default:
        return ['flutter pub outdated', 'flutter pub upgrade'];
    }
  }

  AiAnalysisResult analyzeFailure({
    required String pipelineName,
    required String stageName,
    required String logs,
    ProjectTechStack techStack = ProjectTechStack.flutter,
  }) {
    final cleanLogs = sanitizeLogs(logs).toLowerCase();
    final tests = _testCommands(techStack);
    final analyze = _analyzeCommands(techStack);
    final deps = _dependencyCommands(techStack);

    // 1. Sécurité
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
          ...deps,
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
      return AiAnalysisResult(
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
        recommendedCommands: tests,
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
      return AiAnalysisResult(
        category: 'Dependency Version Solving Conflict',
        summary: 'Package manager could not find a set of package versions compatible with all dependency constraints.',
        rootCauses: [
          'Two packages require mutually incompatible versions of a shared transitive dependency.',
          'SDK constraint mismatch between runner environment and pubspec.yaml.',
        ],
        suggestedFixes: [
          'Upgrade the restrictive package constraint to a newer major/minor version.',
          ...deps.map((c) => 'Run "$c" to inspect version incompatibilities.').take(2).toList(),
          'Commit lock file to ensure reproducible builds across runners.',
        ],
        recommendedCommands: deps,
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
        ...analyze,
      ],
      educationalConcept: 'CI/CD pipelines automate building, testing, and deployment to deliver software updates to end users rapidly and reliably.',
    );
  }
}
