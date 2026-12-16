import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/deployment_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_skeleton.dart';
import '../../../../shared/widgets/status_badge.dart';

class DeploymentsScreen extends ConsumerStatefulWidget {
  const DeploymentsScreen({super.key});

  @override
  ConsumerState<DeploymentsScreen> createState() => _DeploymentsScreenState();
}

class _DeploymentsScreenState extends ConsumerState<DeploymentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _tabs = ['All', 'Production', 'Staging', 'Preview'];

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
    final deploymentsAsync = ref.watch(deploymentsStreamProvider);
    final projectsAsync = ref.watch(projectsStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deployments),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          onTap: (_) => setState(() {}),
        ),
      ),
      body: deploymentsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 4,
          separatorBuilder: (_, i) => const SizedBox(height: 12),
          itemBuilder: (_, i) => const LoadingSkeleton(height: 120),
        ),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (deployments) {
          final currentTab = _tabs[_tabController.index];
          final filtered = deployments.where((d) {
            if (currentTab == 'Production') {
              return d.environment == DeploymentEnvironment.production;
            } else if (currentTab == 'Staging') {
              return d.environment == DeploymentEnvironment.staging;
            } else if (currentTab == 'Preview') {
              return d.environment == DeploymentEnvironment.preview;
            }
            return true;
          }).toList();

          if (filtered.isEmpty) {
            return EmptyStateWidget(
              title: l10n.noDeploymentsFound,
              actionLabel: l10n.triggerDeployment,
              onAction: () {
                final projects = projectsAsync.value ?? [];
                if (projects.isNotEmpty) {
                  _showNewDeploymentDialog(context, projects);
                }
              },
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            separatorBuilder: (_, i) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final dep = filtered[index];
              return DevOpsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.deployment.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                dep.environment.name.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.deploymentLight,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              dep.version,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        StatusBadge.fromDeploymentStatus(dep.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      dep.projectName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dep.url,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Deployed by ${dep.deployedBy} • ${DateFormatter.timeAgo(dep.deployedAt)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.darkTextMuted
                                : AppColors.lightTextMuted,
                          ),
                        ),
                        if (dep.status == DeploymentStatus.success)
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.failed,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () async {
                              final confirmed = await ConfirmDialog.show(
                                context,
                                title: 'Rollback Deployment',
                                message:
                                    'Are you sure you want to rollback ${dep.projectName} to the previous stable release?',
                                confirmText: 'Rollback',
                                confirmColor: AppColors.failed,
                              );
                              if (confirmed == true) {
                                final repo =
                                    ref.read(deploymentRepositoryProvider);
                                await repo.rollbackDeployment(dep.id);
                                ref.invalidate(deploymentsStreamProvider);
                              }
                            },
                            child: const Text('Rollback',
                                style: TextStyle(fontSize: 12)),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final projects = projectsAsync.value ?? [];
          if (projects.isNotEmpty) {
            _showNewDeploymentDialog(context, projects);
          }
        },
        icon: const Icon(Icons.rocket_launch),
        label: Text(l10n.triggerDeployment),
      ),
    );
  }

  void _showNewDeploymentDialog(BuildContext context, List<dynamic> projects) {
    final l10n = AppLocalizations.of(context);
    String selectedProjId = projects.first.id;
    DeploymentEnvironment selectedEnv = DeploymentEnvironment.production;
    final versionCtrl = TextEditingController(text: 'v1.1.0');

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: Text(l10n.triggerDeployment),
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
                    DropdownButtonFormField<DeploymentEnvironment>(
                      initialValue: selectedEnv,
                      decoration: InputDecoration(labelText: l10n.environment),
                      items: DeploymentEnvironment.values.map((env) {
                        return DropdownMenuItem(
                          value: env,
                          child: Text(env.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedEnv = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: versionCtrl,
                      decoration: InputDecoration(labelText: l10n.version),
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
                    final repo = ref.read(deploymentRepositoryProvider);
                    await repo.triggerDeployment(
                      projectId: proj.id,
                      projectName: proj.name,
                      ownerId: proj.ownerId,
                      environment: selectedEnv,
                      version: versionCtrl.text.trim(),
                      deployedBy: 'Operator',
                      url: 'https://${proj.name.toLowerCase().replaceAll(' ', '-')}.devopsflow.io',
                      commitHash: '9a8b7c6',
                    );
                    ref.invalidate(deploymentsStreamProvider);
                  },
                  child: Text(l10n.triggerDeployment),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
