import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/pipeline_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_skeleton.dart';
import '../../../../shared/widgets/status_badge.dart';

class PipelinesScreen extends ConsumerStatefulWidget {
  const PipelinesScreen({super.key});

  @override
  ConsumerState<PipelinesScreen> createState() => _PipelinesScreenState();
}

class _PipelinesScreenState extends ConsumerState<PipelinesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  final _tabs = [
    'All',
    'Running',
    'Success',
    'Failed',
    'Pending',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pipelinesAsync = ref.watch(pipelinesStreamProvider);
    final projectsAsync = ref.watch(projectsStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pipelines),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
          onTap: (_) => setState(() {}),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Filter pipelines by name, branch, or commit...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
              ),
            ),
          ),

          // Pipeline List
          Expanded(
            child: pipelinesAsync.when(
              loading: () => ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: 5,
                separatorBuilder: (_, i) => const SizedBox(height: 10),
                itemBuilder: (_, i) => const LoadingSkeleton(height: 120),
              ),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (pipelines) {
                final currentTab = _tabs[_tabController.index];
                final filtered = pipelines.where((p) {
                  // Tab status filter
                  bool matchesTab = true;
                  if (currentTab == 'Running') {
                    matchesTab = p.status == PipelineStatus.running;
                  } else if (currentTab == 'Success') {
                    matchesTab = p.status == PipelineStatus.success;
                  } else if (currentTab == 'Failed') {
                    matchesTab = p.status == PipelineStatus.failed;
                  } else if (currentTab == 'Pending') {
                    matchesTab = p.status == PipelineStatus.pending;
                  }

                  // Search filter
                  final matchesSearch = p.name.toLowerCase().contains(_searchQuery) ||
                      p.branch.toLowerCase().contains(_searchQuery) ||
                      p.commitMessage.toLowerCase().contains(_searchQuery) ||
                      p.commitHash.toLowerCase().contains(_searchQuery);

                  return matchesTab && matchesSearch;
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyStateWidget(
                    title: l10n.noPipelinesFound,
                    subtitle: 'No pipelines match your current filter.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: filtered.length,
                  separatorBuilder: (_, i) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final pipe = filtered[index];
                    return DevOpsCard(
                      onTap: () => context.push('/pipelines/${pipe.id}', extra: pipe),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  StatusBadge.fromPipelineStatus(pipe.status),
                                  const SizedBox(width: 8),
                                  Text(
                                    '#${pipe.buildNumber}',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextMuted
                                          : AppColors.lightTextMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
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
                          const SizedBox(height: 8),
                          Text(
                            pipe.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            pipe.projectName,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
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
                              Icon(Icons.call_split,
                                  size: 13, color: AppColors.darkTextMuted),
                              const SizedBox(width: 4),
                              Text(
                                pipe.branch,
                                style: const TextStyle(fontSize: 11),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF21262D)
                                      : const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  pipe.commitHash,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Icon(Icons.timer_outlined,
                                  size: 13, color: AppColors.darkTextMuted),
                              const SizedBox(width: 4),
                              Text(
                                DateFormatter.formatDuration(
                                    pipe.durationSeconds),
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final projects = projectsAsync.value ?? [];
          if (projects.isNotEmpty) {
            _showTriggerDialog(context, projects);
          }
        },
        icon: const Icon(Icons.play_arrow),
        label: Text(l10n.triggerPipelineQuick),
      ),
    );
  }

  void _showTriggerDialog(BuildContext context, List<dynamic> projects) {
    final l10n = AppLocalizations.of(context);
    String selectedProjId = projects.first.id;
    final branchCtrl = TextEditingController(text: 'main');
    final commitCtrl = TextEditingController(text: 'feat: automated deployment test');

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: Text(l10n.triggerPipelineQuick),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedProjId,
                      decoration: InputDecoration(labelText: l10n.projectName),
                      items: projects.map<DropdownMenuItem<String>>((p) {
                        return DropdownMenuItem(value: p.id, child: Text(p.name));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedProjId = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: branchCtrl,
                      decoration: InputDecoration(labelText: l10n.branch),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: commitCtrl,
                      decoration: const InputDecoration(labelText: 'Commit Message'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final proj =
                        projects.firstWhere((p) => p.id == selectedProjId);
                    final repo = ref.read(pipelineRepositoryProvider);
                    await repo.triggerPipeline(
                      projectId: proj.id,
                      projectName: proj.name,
                      ownerId: proj.ownerId,
                      branch: branchCtrl.text.trim(),
                      commitHash: '',
                      commitMessage: commitCtrl.text.trim(),
                      triggeredBy: 'Operator Trigger',
                    );
                    ref.invalidate(pipelinesStreamProvider);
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
            );
          },
        );
      },
    );
  }
}
