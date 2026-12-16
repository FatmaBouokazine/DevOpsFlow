import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/ads_service.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/pipeline_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../github/presentation/widgets/ai_log_analysis_sheet.dart';

class PipelineDetailsScreen extends ConsumerStatefulWidget {
  final String pipelineId;
  final PipelineEntity? initialPipeline;

  const PipelineDetailsScreen({
    super.key,
    required this.pipelineId,
    this.initialPipeline,
  });

  @override
  ConsumerState<PipelineDetailsScreen> createState() =>
      _PipelineDetailsScreenState();
}

class _PipelineDetailsScreenState extends ConsumerState<PipelineDetailsScreen> {
  PipelineEntity? _pipeline;

  @override
  void initState() {
    super.initState();
    _pipeline = widget.initialPipeline;
    _fetchPipeline();
  }

  Future<void> _fetchPipeline() async {
    final repo = ref.read(pipelineRepositoryProvider);
    final p = await repo.getPipelineById(widget.pipelineId);
    if (mounted && p != null) {
      setState(() {
        _pipeline = p;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pipeline = _pipeline;
    if (pipeline == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.pipelineDetails)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isGitHub = pipeline.id.startsWith('gh_');

    return Scaffold(
      appBar: AppBar(
        title: Text(pipeline.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: AppColors.primary),
            tooltip: l10n.aiLogAssistant,
            onPressed: () => _openAiAssistant(pipeline),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.reRunPipeline,
            onPressed: () => _handleReRun(pipeline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Overview Card
            DevOpsCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge.fromPipelineStatus(pipeline.status),
                      Text(
                        'Build #${pipeline.buildNumber}',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    pipeline.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pipeline.commitMessage,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 14),

                  // Metadata Grid
                  _buildMetadataGrid(pipeline, isDark, l10n),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stages Breakdown
            Text(
              l10n.stages,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...pipeline.stages.map((stage) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DevOpsCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      _buildStageIcon(stage.status),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          stage.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${stage.durationSeconds}s',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),

            // AI Failure Diagnostic Banner
            if (pipeline.status == PipelineStatus.failed) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.12),
                      AppColors.failed.withValues(alpha: 0.15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.failed.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.failed.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome, color: AppColors.failed, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.aiLogAssistant,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Automated root-cause analysis with actionable fixes',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      icon: const Icon(Icons.psychology, size: 16),
                      label: Text(l10n.aiAnalyzeFailure, style: const TextStyle(fontSize: 11)),
                      onPressed: () => _openAiAssistant(pipeline),
                    ),
                  ],
                ),
              ),
            ],

            // Terminal Logs Console Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.logsConsole,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      tooltip: 'Copy logs',
                      onPressed: () {
                        Clipboard.setData(ClipboardData(
                          text: pipeline.logSummary ?? 'No logs recorded.',
                        ));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Logs copied to clipboard'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.auto_awesome, size: 18, color: AppColors.primary),
                      tooltip: l10n.aiLogAssistant,
                      onPressed: () => _openAiAssistant(pipeline),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF090D13), // Deep terminal dark
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF30363D)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFF5F56), shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFFBD2E), shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF27C93F), shape: BoxShape.circle)),
                      const SizedBox(width: 12),
                      Text(
                        isGitHub ? 'github-actions: runner-ubuntu-latest' : 'bash: runner-ubuntu-latest',
                        style: const TextStyle(color: Color(0xFF8B949E), fontSize: 11, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFF30363D), height: 20),
                  Text(
                    pipeline.logSummary ??
                        '[INFO] Initializing CI/CD Runner...\n[INFO] Checking out commit ${pipeline.commitHash}...\n[EXEC] Executing workflow steps...\n[SUCCESS] Completed stage execution.',
                    style: const TextStyle(
                      color: Color(0xFF58A6FF),
                      fontFamily: 'monospace',
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Actions Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _handleReRun(pipeline),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(l10n.reRunPipeline),
                  ),
                ),
                if (pipeline.status == PipelineStatus.running) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.failed,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _handleCancel(pipeline),
                      icon: const Icon(Icons.stop, size: 18),
                      label: Text(l10n.cancelPipeline),
                    ),
                  ),
                ],
                if (isGitHub) ...[
                  const SizedBox(width: 12),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.open_in_new, size: 18),
                    tooltip: l10n.viewOnGithub,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                        text: 'https://github.com/${pipeline.projectName}/actions/runs/${pipeline.id.replaceFirst('gh_', '')}',
                      ));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Workflow URL copied: https://github.com/${pipeline.projectName}/actions'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataGrid(
      PipelineEntity pipeline, bool isDark, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _MetaItem(
                icon: Icons.call_split,
                label: l10n.branch,
                value: pipeline.branch,
              ),
            ),
            Expanded(
              child: _MetaItem(
                icon: Icons.tag,
                label: l10n.commit,
                value: pipeline.commitHash,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetaItem(
                icon: Icons.timer_outlined,
                label: l10n.duration,
                value: DateFormatter.formatDuration(pipeline.durationSeconds),
              ),
            ),
            Expanded(
              child: _MetaItem(
                icon: Icons.person_outline,
                label: l10n.triggeredBy,
                value: pipeline.triggeredBy,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStageIcon(StageStatus status) {
    switch (status) {
      case StageStatus.success:
        return const Icon(Icons.check_circle, color: AppColors.successLight, size: 18);
      case StageStatus.failed:
        return const Icon(Icons.cancel, color: AppColors.failedLight, size: 18);
      case StageStatus.running:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.runningLight),
        );
      case StageStatus.pending:
        return const Icon(Icons.hourglass_empty, color: AppColors.darkTextMuted, size: 18);
      case StageStatus.skipped:
        return const Icon(Icons.remove_circle_outline, color: AppColors.darkTextMuted, size: 18);
    }
  }

  Future<void> _handleReRun(PipelineEntity pipeline) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(pipelineRepositoryProvider);
    await repo.reRunPipeline(pipeline.id);

    // Show Interstitial Ad (Google Mobile Ads Test)
    AdsService.instance.showInterstitialAd();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pipelineTriggered),
          backgroundColor: AppColors.success,
        ),
      );
      _fetchPipeline();
    }
  }

  Future<void> _handleCancel(PipelineEntity pipeline) async {
    final repo = ref.read(pipelineRepositoryProvider);
    await repo.cancelPipeline(pipeline.id);
    if (mounted) {
      _fetchPipeline();
    }
  }

  void _openAiAssistant(PipelineEntity pipeline) {
    final failedStage = pipeline.stages
        .where((s) => s.status == StageStatus.failed)
        .firstOrNull;
    final stageName = failedStage?.name ?? 'Build & Test Step';
    final logs = pipeline.logSummary ??
        '[ERROR] Step failed with non-zero exit code: 1\n[ERROR] Pipeline run interrupted.';

    AiLogAnalysisSheet.show(
      context,
      pipelineName: pipeline.name,
      stageName: stageName,
      logs: logs,
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.darkTextMuted),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: AppColors.darkTextMuted)),
            Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
