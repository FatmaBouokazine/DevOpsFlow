import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/activity_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_skeleton.dart';

class ActivityHistoryScreen extends ConsumerStatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  ConsumerState<ActivityHistoryScreen> createState() =>
      _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends ConsumerState<ActivityHistoryScreen> {
  String _selectedFilter = 'all'; // all, pipeline, deployment, project

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activitiesAsync = ref.watch(activitiesStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: Border(
                bottom: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    selected: _selectedFilter == 'all',
                    label: Text(l10n.allActivity),
                    onSelected: (_) => setState(() => _selectedFilter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    selected: _selectedFilter == 'pipeline',
                    label: Text(l10n.pipelineRuns),
                    onSelected: (_) =>
                        setState(() => _selectedFilter = 'pipeline'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    selected: _selectedFilter == 'deployment',
                    label: Text(l10n.deploymentEvents),
                    onSelected: (_) =>
                        setState(() => _selectedFilter = 'deployment'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    selected: _selectedFilter == 'project',
                    label: Text(l10n.projectEvents),
                    onSelected: (_) =>
                        setState(() => _selectedFilter = 'project'),
                  ),
                ],
              ),
            ),
          ),

          // Timeline List
          Expanded(
            child: activitiesAsync.when(
              loading: () => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: 5,
                separatorBuilder: (_, i) => const SizedBox(height: 12),
                itemBuilder: (_, i) => const LoadingSkeleton(height: 90),
              ),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (activities) {
                final filtered = activities.where((act) {
                  if (_selectedFilter == 'pipeline') {
                    return act.type == ActivityType.pipelineRun;
                  } else if (_selectedFilter == 'deployment') {
                    return act.type == ActivityType.deployment;
                  } else if (_selectedFilter == 'project') {
                    return act.type == ActivityType.projectCreated;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyStateWidget(title: l10n.noActivityFound);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final act = filtered[index];
                    final isLast = index == filtered.length - 1;

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Timeline indicator column
                          Column(
                            children: [
                              _buildActivityIcon(act.type, act.status),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : AppColors.lightBorder,
                                    margin: const EdgeInsets.symmetric(vertical: 4),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 14),

                          // Activity Content Card
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: DevOpsCard(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            act.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          DateFormatter.timeAgo(act.createdAt),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark
                                                ? AppColors.darkTextMuted
                                                : AppColors.lightTextMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      act.description,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark
                                            ? AppColors.darkTextSecondary
                                            : AppColors.lightTextSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      act.projectName,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.primaryLight
                                            : AppColors.primaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityIcon(ActivityType type, String status) {
    Color iconColor;
    IconData icon;

    switch (type) {
      case ActivityType.pipelineRun:
        if (status == 'failed') {
          iconColor = AppColors.failedLight;
          icon = Icons.highlight_off;
        } else if (status == 'running') {
          iconColor = AppColors.runningLight;
          icon = Icons.sync;
        } else {
          iconColor = AppColors.successLight;
          icon = Icons.check_circle_outline;
        }
        break;
      case ActivityType.deployment:
        iconColor = AppColors.deploymentLight;
        icon = Icons.rocket_launch;
        break;
      case ActivityType.projectCreated:
        iconColor = AppColors.primaryLight;
        icon = Icons.create_new_folder_outlined;
        break;
      case ActivityType.commitPushed:
        iconColor = AppColors.accent;
        icon = Icons.commit;
        break;
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: iconColor.withValues(alpha: 0.4)),
      ),
      child: Icon(icon, color: iconColor, size: 16),
    );
  }
}
