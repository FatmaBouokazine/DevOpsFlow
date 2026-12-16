import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devopsflow/core/localization/app_localizations.dart';
import 'package:devopsflow/core/services/ai_pipeline_assistant_service.dart';
import 'package:devopsflow/core/utils/date_formatter.dart';
import 'package:devopsflow/data/datasources/simulated_datasource.dart';
import 'package:devopsflow/data/models/github_job_model.dart';
import 'package:devopsflow/data/models/github_repo_model.dart';
import 'package:devopsflow/data/models/github_user_model.dart';
import 'package:devopsflow/data/models/github_workflow_run_model.dart';
import 'package:devopsflow/domain/entities/deployment_entity.dart';
import 'package:devopsflow/domain/entities/pipeline_entity.dart';

void main() {
  group('AppLocalizations Tests', () {
    test('English translations return correct strings', () {
      final l10n = AppLocalizations(const Locale('en'));
      expect(l10n.appName, 'DevOpsFlow');
      expect(l10n.dashboard, 'Dashboard');
      expect(l10n.pipelines, 'Pipelines');
      expect(l10n.githubIntegration, 'GitHub Integration');
      expect(l10n.aiLogAssistant, 'AI Pipeline Assistant');
      expect(l10n.pushNotifications, 'Push Notifications (FCM)');
      expect(l10n.isRtl, false);
    });

    test('French translations return correct strings', () {
      final l10n = AppLocalizations(const Locale('fr'));
      expect(l10n.appName, 'DevOpsFlow');
      expect(l10n.dashboard, 'Tableau de bord');
      expect(l10n.projects, 'Projets');
      expect(l10n.githubIntegration, 'Intégration GitHub');
      expect(l10n.aiLogAssistant, 'Assistant IA Pipeline');
      expect(l10n.isRtl, false);
    });

    test('Arabic translations return correct strings and RTL true', () {
      final l10n = AppLocalizations(const Locale('ar'));
      expect(l10n.appName, 'DevOpsFlow');
      expect(l10n.dashboard, 'لوحة التحكم');
      expect(l10n.projects, 'المشاريع');
      expect(l10n.githubIntegration, 'تكامل GitHub');
      expect(l10n.aiLogAssistant, 'مساعد الذكاء الاصطناعي للأنابيب');
      expect(l10n.isRtl, true);
    });
  });

  group('DateFormatter Tests', () {
    test('Format duration correctly', () {
      expect(DateFormatter.formatDuration(45), '45s');
      expect(DateFormatter.formatDuration(125), '2m 5s');
      expect(DateFormatter.formatDuration(3665), '1h 1m');
    });

    test('Format timeAgo', () {
      final now = DateTime.now();
      expect(DateFormatter.timeAgo(now.subtract(const Duration(seconds: 10))), 'Just now');
      expect(DateFormatter.timeAgo(now.subtract(const Duration(minutes: 5))), '5m ago');
      expect(DateFormatter.timeAgo(now.subtract(const Duration(hours: 3))), '3h ago');
      expect(DateFormatter.timeAgo(now.subtract(const Duration(days: 2))), '2d ago');
    });
  });

  group('SimulatedDataSource & Repository Tests', () {
    final ds = SimulatedDataSource.instance;

    test('Loads initial seed projects', () async {
      final projects = await ds.getProjects('default_user');
      expect(projects.isNotEmpty, true);
      expect(projects.any((p) => p.name == 'DevOpsFlow Mobile'), true);
    });

    test('Loads initial seed pipelines with stages', () async {
      final pipelines = await ds.getPipelines('default_user');
      expect(pipelines.isNotEmpty, true);
      final firstPipe = pipelines.first;
      expect(firstPipe.stages.isNotEmpty, true);
      expect(firstPipe.buildNumber > 0, true);
    });

    test('Triggers simulated pipeline and produces running status', () async {
      final triggered = await ds.triggerPipeline(
        projectId: 'proj_devopsflow',
        projectName: 'DevOpsFlow Mobile',
        ownerId: 'default_user',
        branch: 'main',
        commitHash: 'abc1234',
        commitMessage: 'ci: test trigger run',
        triggeredBy: 'Unit Test',
      );

      expect(triggered.status, PipelineStatus.running);
      expect(triggered.branch, 'main');
      expect(triggered.stages.isNotEmpty, true);
    });

    test('Loads and manages deployments', () async {
      final deployments = await ds.getDeployments('default_user');
      expect(deployments.isNotEmpty, true);
      expect(deployments.any((d) => d.environment == DeploymentEnvironment.production), true);
    });
  });

  group('Part 2: GitHub API Models & Unified Pipeline Mapping Tests', () {
    test('GithubUserModel correctly parses JSON', () {
      final json = {
        'id': 12345,
        'login': 'octocat',
        'avatar_url': 'https://avatars.githubusercontent.com/u/12345',
        'name': 'The Octocat',
        'email': 'octocat@github.com',
        'public_repos': 18,
        'followers': 42,
        'following': 10,
      };

      final user = GithubUserModel.fromJson(json);
      expect(user.id, 12345);
      expect(user.login, 'octocat');
      expect(user.name, 'The Octocat');
      expect(user.publicRepos, 18);
    });

    test('GithubRepoModel correctly parses JSON', () {
      final json = {
        'id': 98765,
        'name': 'devopsflow',
        'full_name': 'octocat/devopsflow',
        'private': true,
        'owner': {'login': 'octocat'},
        'description': 'Mobile CI/CD Pipeline Monitoring',
        'default_branch': 'main',
        'stargazers_count': 142,
        'forks_count': 23,
        'open_issues_count': 5,
        'language': 'Dart',
        'html_url': 'https://github.com/octocat/devopsflow',
      };

      final repo = GithubRepoModel.fromJson(json);
      expect(repo.name, 'devopsflow');
      expect(repo.owner, 'octocat');
      expect(repo.isPrivate, true);
      expect(repo.language, 'Dart');
      expect(repo.stargazersCount, 142);
    });

    test('GithubWorkflowRunModel maps statuses and converts to PipelineEntity', () {
      final createdAt = DateTime.now().subtract(const Duration(minutes: 10));
      final runModel = GithubWorkflowRunModel(
        id: 54321,
        name: 'Continuous Integration',
        headBranch: 'feature/auth',
        headSha: 'f3a4b5c6d7e8',
        headCommitMessage: 'fix(fcm): configure push token',
        event: 'push',
        rawStatus: 'completed',
        rawConclusion: 'failure',
        mappedStatus: PipelineStatus.failed,
        runNumber: 18,
        htmlUrl: 'https://github.com/octocat/devopsflow/actions/runs/54321',
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        actorLogin: 'devops-bot',
        actorAvatarUrl: '',
        durationSeconds: 600,
      );

      final pipeline = runModel.toPipelineEntity(
        projectId: 'proj_devopsflow',
        projectName: 'octocat/devopsflow',
        ownerId: 'octocat',
      );
      expect(pipeline.id, 'gh_54321');
      expect(pipeline.status, PipelineStatus.failed);
      expect(pipeline.branch, 'feature/auth');
      expect(pipeline.triggeredBy, 'devops-bot');
      expect(pipeline.buildNumber, 18);
    });

    test('GithubJobModel parses steps and maps to PipelineStage', () {
      final jobModel = GithubJobModel(
        id: 111,
        runId: 54321,
        name: 'Unit & Widget Tests',
        rawStatus: 'completed',
        rawConclusion: 'failure',
        mappedStatus: StageStatus.failed,
        startedAt: DateTime.now().subtract(const Duration(seconds: 45)),
        completedAt: DateTime.now(),
        steps: [
          GithubJobStepModel(
            name: 'Set up Flutter SDK',
            status: 'completed',
            conclusion: 'success',
            number: 1,
            mappedStatus: StageStatus.success,
          ),
          GithubJobStepModel(
            name: 'Run flutter test',
            status: 'completed',
            conclusion: 'failure',
            number: 2,
            mappedStatus: StageStatus.failed,
          ),
        ],
      );

      expect(jobModel.name, 'Unit & Widget Tests');
      expect(jobModel.mappedStatus, StageStatus.failed);
      expect(jobModel.durationSeconds >= 0, true);

      final stage = jobModel.steps.last.toPipelineStage();
      expect(stage.name, 'Run flutter test');
      expect(stage.status, StageStatus.failed);
      expect(stage.durationSeconds >= 0, true);
    });
  });

  group('Part 2: AI Pipeline Assistant Service Tests', () {
    final ai = AiPipelineAssistantService.instance;

    test('Sanitizes GitHub PAT and Bearer secrets from logs', () {
      const rawLogs = 'Starting runner with token ghp_1234567890abcdef1234567890abcdef1234 and Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
      final cleanLogs = ai.sanitizeLogs(rawLogs);

      expect(cleanLogs.contains('ghp_1234567890abcdef1234567890abcdef1234'), false);
      expect(cleanLogs.contains('***REDACTED_SECRET***'), true);
    });

    test('Detects vulnerability gate failure and provides actionable fixes', () {
      const logs = 'Error: Trivy scan failed with CRITICAL CVE-2024-1234 in alpine:3.18. Security gate failed.';
      final result = ai.analyzeFailure(
        pipelineName: 'Security Gate',
        stageName: 'Container Vulnerability Scan',
        logs: logs,
      );

      expect(result.category, 'Security Vulnerability Gate');
      expect(result.suggestedFixes.isNotEmpty, true);
      expect(result.recommendedCommands.any((cmd) => cmd.contains('trivy')), true);
    });

    test('Detects test failures and provides recommended commands', () {
      const logs = 'FAILED: test/widget_test.dart - Expected findsOneWidget but found 0.';
      final result = ai.analyzeFailure(
        pipelineName: 'CI / Test',
        stageName: 'flutter test',
        logs: logs,
      );

      expect(result.category, 'Automated Test Regression');
      expect(result.recommendedCommands.contains('flutter test --reporter=expanded'), true);
    });

    test('Detects Docker build failure', () {
      const logs = 'Step 4/10 : RUN npm run build\nERROR: failed to solve: process returned non-zero exit code 127';
      final result = ai.analyzeFailure(
        pipelineName: 'Docker Publish',
        stageName: 'docker build',
        logs: logs,
      );

      expect(result.category, 'Container Build & Registry Error');
      expect(result.suggestedFixes.isNotEmpty, true);
    });
  });
}
