import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/project_entity.dart';
import '../../../../domain/entities/pipeline_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/status_badge.dart';

class ProjectDetailsScreen extends ConsumerStatefulWidget {
  final String projectId;
  final ProjectEntity? initialProject;

  const ProjectDetailsScreen({
    super.key,
    required this.projectId,
    this.initialProject,
  });

  @override
  ConsumerState<ProjectDetailsScreen> createState() =>
      _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends ConsumerState<ProjectDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ProjectEntity? _project;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _project = widget.initialProject;
    _loadProject();
  }

  Future<void> _loadProject() async {
    final repo = ref.read(projectRepositoryProvider);
    final p = await repo.getProjectById(widget.projectId);
    if (mounted && p != null) {
      setState(() {
        _project = p;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final project = _project;
    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.projectDetails)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final pipelinesStream =
        ref.watch(pipelineRepositoryProvider).watchPipelinesByProject(project.id);
    final deploymentsStream =
        ref.watch(deploymentRepositoryProvider).watchDeploymentsByProject(project.id);

    return Scaffold(
      appBar: AppBar(
        title: Hero(
          tag: 'project_title_${project.id}',
          child: Material(
            color: Colors.transparent,
            child: Text(
              project.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_circle_outline),
            tooltip: l10n.triggerPipelineQuick,
            onPressed: () => _triggerPipeline(project),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(text: l10n.overviewTab),
            Tab(text: l10n.pipelinesTab),
            Tab(text: l10n.deploymentsTab),
            Tab(text: l10n.settingsTab),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Overview Tab
          _buildOverviewTab(project, isDark, l10n),

          // 2. Pipelines Tab
          _buildPipelinesTab(pipelinesStream, project, isDark, l10n),

          // 3. Deployments Tab
          _buildDeploymentsTab(deploymentsStream, project, isDark, l10n),

          // 4. Settings Tab
          _buildSettingsTab(project, isDark, l10n),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(ProjectEntity project, bool isDark, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          DevOpsCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: 'project_icon_${project.id}',
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.folder,
                          size: 24,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            project.repositoryName,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: project.isPrivate
                            ? AppColors.darkCard
                            : AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        ),
                      ),
                      child: Text(
                        project.isPrivate ? 'Private' : 'Public',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  project.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _InfoRow(
                      icon: Icons.call_split,
                      label: l10n.defaultBranch,
                      value: project.defaultBranch,
                    ),
                    _InfoRow(
                      icon: Icons.access_time,
                      label: l10n.updated,
                      value: DateFormatter.timeAgo(project.updatedAt),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Action Card: Trigger Pipeline
          DevOpsCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Automated Workflow',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Trigger CI/CD build run for ${project.defaultBranch}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _triggerPipeline(project),
                  icon: const Icon(Icons.play_arrow, size: 16),
                  label: Text(l10n.triggerPipelineQuick),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPipelinesTab(
    Stream<List<PipelineEntity>> stream,
    ProjectEntity project,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return StreamBuilder<List<PipelineEntity>>(
      stream: stream,
      builder: (context, snapshot) {
        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return EmptyStateWidget(
            title: l10n.noPipelinesFound,
            actionLabel: l10n.triggerPipelineQuick,
            onAction: () => _triggerPipeline(project),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, i) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final pipe = list[index];
            return DevOpsCard(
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
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pipe.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pipe.commitMessage,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.call_split, size: 13, color: AppColors.darkTextMuted),
                      const SizedBox(width: 4),
                      Text(pipe.branch, style: const TextStyle(fontSize: 11)),
                      const SizedBox(width: 12),
                      Icon(Icons.timer_outlined, size: 13, color: AppColors.darkTextMuted),
                      const SizedBox(width: 4),
                      Text(DateFormatter.formatDuration(pipe.durationSeconds), style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDeploymentsTab(
    Stream<dynamic> stream,
    ProjectEntity project,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return StreamBuilder<dynamic>(
      stream: stream,
      builder: (context, snapshot) {
        final list = (snapshot.data as List<dynamic>?) ?? [];
        if (list.isEmpty) {
          return EmptyStateWidget(title: l10n.noDeploymentsFound);
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, i) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final dep = list[index];
            return DevOpsCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.deployment.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.rocket_launch, color: AppColors.deploymentLight, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${dep.environment.name.toUpperCase()} • ${dep.version}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        Text(
                          dep.url,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge.fromDeploymentStatus(dep.status),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSettingsTab(ProjectEntity project, bool isDark, AppLocalizations l10n) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: project.name);
    final descCtrl = TextEditingController(text: project.description);
    final branchCtrl = TextEditingController(text: project.defaultBranch);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DevOpsCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.settingsTab,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: nameCtrl,
                    label: l10n.projectName,
                    validator: (val) => val?.trim().isEmpty == true ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: descCtrl,
                    label: l10n.projectDescription,
                    maxLines: 2,
                    validator: (val) => val?.trim().isEmpty == true ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: branchCtrl,
                    label: l10n.defaultBranch,
                    validator: (val) => val?.trim().isEmpty == true ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final updated = project.copyWith(
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        defaultBranch: branchCtrl.text.trim(),
                        updatedAt: DateTime.now(),
                      );
                      final repo = ref.read(projectRepositoryProvider);
                      await repo.updateProject(updated);
                      setState(() {
                        _project = updated;
                      });
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.projectUpdatedSuccess),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Danger Zone
            DevOpsCard(
              padding: const EdgeInsets.all(18),
              borderColor: AppColors.failed.withValues(alpha: 0.4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Danger Zone',
                    style: TextStyle(
                      color: AppColors.failed,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.deleteProjectConfirm,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.failed,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final confirmed = await ConfirmDialog.show(
                        context,
                        title: l10n.delete,
                        message: l10n.deleteProjectConfirm,
                        confirmText: l10n.delete,
                        confirmColor: AppColors.failed,
                      );
                      if (confirmed == true) {
                        final repo = ref.read(projectRepositoryProvider);
                        await repo.deleteProject(project.id);
                        ref.invalidate(projectsStreamProvider);
                        if (mounted) {
                          context.pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.projectDeletedSuccess),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      }
                    },
                    child: Text(l10n.delete),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _triggerPipeline(ProjectEntity project) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(pipelineRepositoryProvider);
    await repo.triggerPipeline(
      projectId: project.id,
      projectName: project.name,
      ownerId: project.ownerId,
      branch: project.defaultBranch,
      commitHash: '',
      commitMessage: 'Manual run triggered from project overview',
      triggeredBy: 'Operator',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pipelineTriggered),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.darkTextMuted),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.darkTextMuted),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}
