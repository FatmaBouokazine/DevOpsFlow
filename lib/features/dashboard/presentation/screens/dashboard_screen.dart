import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/pipeline_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/ad_banner_widget.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/metric_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../features/authentication/presentation/providers/auth_provider.dart';
import '../widgets/activity_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final projectsAsync = ref.watch(projectsStreamProvider);
    final pipelinesAsync = ref.watch(pipelinesStreamProvider);
    final deploymentsAsync = ref.watch(deploymentsStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pipelines = pipelinesAsync.value ?? [];
    final projects = projectsAsync.value ?? [];
    final deployments = deploymentsAsync.value ?? [];

    final totalProjects = projects.length;
    final totalPipelines = pipelines.length;
    final successCount =
        pipelines.where((p) => p.status == PipelineStatus.success).length;
    final failedCount =
        pipelines.where((p) => p.status == PipelineStatus.failed).length;
    final runningCount =
        pipelines.where((p) => p.status == PipelineStatus.running).length;

    final successRate = totalPipelines > 0
        ? ((successCount / totalPipelines) * 100).toInt()
        : 100;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(projectsStreamProvider);
          ref.invalidate(pipelinesStreamProvider);
          ref.invalidate(deploymentsStreamProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.greeting} ${user?.name ?? "Developer"} 👋',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.dashboardSummary,
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                    ),
                    onPressed: () {
                      _showQuickTriggerModal(context, ref, projects);
                    },
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: Text(l10n.triggerPipelineQuick),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Metric Cards Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 600;
                  final crossAxisCount = isWide ? 4 : 2;

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      MetricCard(
                        title: l10n.totalProjects,
                        value: totalProjects.toString(),
                        icon: Icons.folder_outlined,
                        accentColor: AppColors.primaryLight,
                        onTap: () => context.go('/projects'),
                      ),
                      MetricCard(
                        title: l10n.totalPipelines,
                        value: totalPipelines.toString(),
                        icon: Icons.alt_route,
                        accentColor: AppColors.accent,
                        onTap: () => context.push('/pipelines'),
                      ),
                      MetricCard(
                        title: l10n.successfulPipelines,
                        value: successCount.toString(),
                        icon: Icons.check_circle_outline,
                        accentColor: AppColors.successLight,
                        subtitle: '$successRate% rate',
                      ),
                      MetricCard(
                        title: l10n.failedPipelines,
                        value: failedCount.toString(),
                        icon: Icons.highlight_off,
                        accentColor: AppColors.failedLight,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // Success Rate Banner Card
              DevOpsCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: CircularProgressIndicator(
                            value: successRate / 100,
                            strokeWidth: 6,
                            backgroundColor: isDark
                                ? const Color(0xFF21262D)
                                : const Color(0xFFE2E8F0),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.successLight,
                            ),
                          ),
                        ),
                        Text(
                          '$successRate%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.successRate,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$runningCount running, $successCount passed, $failedCount failed across all repositories.',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // GitHub Actions Live Integration Card
              Consumer(
                builder: (context, ref, _) {
                  final isConnectedAsync = ref.watch(githubConnectedProvider);
                  final currentUserAsync = ref.watch(githubCurrentUserProvider);

                  return isConnectedAsync.maybeWhen(
                    data: (connected) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: DevOpsCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          onTap: () => context.push(connected ? '/github/repos' : '/github/connect'),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: (connected ? AppColors.success : AppColors.primary).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.code,
                                  color: connected ? AppColors.success : AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      connected ? l10n.githubConnected : l10n.connectGithub,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Text(
                                      connected
                                          ? currentUserAsync.maybeWhen(
                                              data: (u) => '@${u?.login} • Browse Workflows & Runs',
                                              orElse: () => 'Browse Workflows & Runs',
                                            )
                                          : 'Monitor GitHub Actions workflows & runs in real time',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    orElse: () => const SizedBox.shrink(),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Activity Chart
              const ActivityChart(),
              const SizedBox(height: 24),

              // Recent Pipelines Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.recentPipelines,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/pipelines'),
                    child: Text(l10n.viewAll),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (pipelines.isEmpty)
                DevOpsCard(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(l10n.noPipelinesFound),
                    ),
                  ),
                )
              else
                ...pipelines.take(3).map((pipe) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DevOpsCard(
                      onTap: () => context.push('/pipelines/${pipe.id}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              StatusBadge.fromPipelineStatus(pipe.status),
                              Text(
                                DateFormatter.timeAgo(pipe.startedAt),
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            pipe.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pipe.commitMessage,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(
                                Icons.call_split,
                                size: 14,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                pipe.branch,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Icon(
                                Icons.timer_outlined,
                                size: 14,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                DateFormatter.formatDuration(pipe.durationSeconds),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),

              // Recent Deployments Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.recentDeployments,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/deployments'),
                    child: Text(l10n.viewAll),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (deployments.isEmpty)
                DevOpsCard(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(l10n.noDeploymentsFound),
                    ),
                  ),
                )
              else
                ...deployments.take(2).map((dep) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DevOpsCard(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.deployment.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.rocket_launch,
                              color: AppColors.deploymentLight,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dep.projectName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${dep.environment.name.toUpperCase()} • ${dep.version}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge.fromDeploymentStatus(dep.status),
                        ],
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 20),

              // Google Mobile Ads Official Banner Test Unit
              const AdBannerWidget(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuickTriggerModal(
    BuildContext context,
    WidgetRef ref,
    List<dynamic> projects,
  ) {
    if (projects.isEmpty) return;
    String selectedProjectId = projects.first.id;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final l10n = AppLocalizations.of(context);
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.triggerPipelineQuick,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedProjectId,
                    decoration: InputDecoration(
                      labelText: l10n.projectName,
                    ),
                    items: projects.map<DropdownMenuItem<String>>((p) {
                      return DropdownMenuItem(
                        value: p.id,
                        child: Text(p.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() {
                          selectedProjectId = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final selectedProj =
                          projects.firstWhere((p) => p.id == selectedProjectId);
                      final pipelineRepo = ref.read(pipelineRepositoryProvider);
                      await pipelineRepo.triggerPipeline(
                        projectId: selectedProj.id,
                        projectName: selectedProj.name,
                        ownerId: selectedProj.ownerId,
                        branch: selectedProj.defaultBranch,
                        commitHash: '',
                        commitMessage: 'Manual trigger from Dashboard quick action',
                        triggeredBy: 'Operator',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.pipelineTriggered),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    child: Text(l10n.triggerPipelineQuick),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
