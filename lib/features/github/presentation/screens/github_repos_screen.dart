import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../domain/entities/github_repo_entity.dart';
import '../../../../domain/entities/github_workflow_entity.dart';
import '../../../../domain/entities/github_workflow_run_entity.dart';
import '../../../../domain/entities/project_entity.dart';
import '../../../../domain/entities/pipeline_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_skeleton.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../widgets/workflow_dispatch_dialog.dart';

class GithubReposScreen extends ConsumerStatefulWidget {
  const GithubReposScreen({super.key});

  @override
  ConsumerState<GithubReposScreen> createState() => _GithubReposScreenState();
}

class _GithubReposScreenState extends ConsumerState<GithubReposScreen> {
  String _searchQuery = '';
  String _selectedLanguage = 'All';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isConnectedAsync = ref.watch(githubConnectedProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gitHubRepos),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: () {
              ref.invalidate(githubRepositoriesProvider);
              ref.invalidate(githubConnectedProvider);
              ref.invalidate(githubCurrentUserProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: l10n.githubIntegration,
            onPressed: () => context.push('/github/connect'),
          ),
        ],
      ),
      body: isConnectedAsync.when(
        data: (isConnected) {
          if (!isConnected) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: EmptyStateWidget(
                  icon: Icons.code,
                  title: l10n.githubDisconnected,
                  subtitle: l10n.patHelp,
                  actionLabel: l10n.connectGithub,
                  onAction: () => context.push('/github/connect'),
                ),
              ),
            );
          }

          final reposAsync = ref.watch(githubRepositoriesProvider);

          return reposAsync.when(
            data: (repos) {
              final languages = <String>{'All'};
              for (final r in repos) {
                if (r.language != null && r.language!.isNotEmpty) {
                  languages.add(r.language!);
                }
              }

              final filteredRepos = repos.where((repo) {
                final matchesQuery = _searchQuery.isEmpty ||
                    repo.name.toLowerCase().contains(_searchQuery) ||
                    repo.fullName.toLowerCase().contains(_searchQuery) ||
                    (repo.description?.toLowerCase().contains(_searchQuery) ?? false);

                final matchesLang =
                    _selectedLanguage == 'All' || repo.language == _selectedLanguage;

                return matchesQuery && matchesLang;
              }).toList();

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(githubRepositoriesProvider);
                },
                child: Column(
                  children: [
                    // Search & Language Filter Bar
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val.trim().toLowerCase();
                              });
                            },
                            decoration: InputDecoration(
                              hintText: l10n.search,
                              prefixIcon: const Icon(Icons.search, size: 20),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                          ),
                          if (languages.length > 2) ...[
                            const SizedBox(height: 10),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: languages.map((lang) {
                                  final isSelected = _selectedLanguage == lang;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(lang),
                                      selected: isSelected,
                                      onSelected: (val) {
                                        setState(() {
                                          _selectedLanguage = lang;
                                        });
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Repositories List
                    Expanded(
                      child: filteredRepos.isEmpty
                          ? Center(
                              child: EmptyStateWidget(
                                icon: Icons.folder_open,
                                title: l10n.empty,
                                subtitle: 'No GitHub repositories matching filters',
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: filteredRepos.length,
                              itemBuilder: (context, index) {
                                final repo = filteredRepos[index];
                                return _buildRepoCard(context, repo, isDark, l10n);
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
            loading: () => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 4,
              itemBuilder: (_, __) => const LoadingSkeleton(height: 110),
            ),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.failed, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      err.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.failed),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(githubRepositoriesProvider),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildRepoCard(
    BuildContext context,
    GithubRepoEntity repo,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DevOpsCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Icon + Name + Visibility Badge
            Row(
              children: [
                Icon(
                  repo.isFork ? Icons.call_split : Icons.book_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    repo.fullName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: Text(
                    repo.isPrivate ? 'Private' : 'Public',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                ),
              ],
            ),

            if (repo.description != null && repo.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                repo.description!,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            const SizedBox(height: 12),

            // Metadata Row: Language + Stars + Forks + Default Branch
            Row(
              children: [
                if (repo.language != null) ...[
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _getLanguageColor(repo.language!),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    repo.language!,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                const Icon(Icons.star_outline, size: 15, color: Color(0xFFE3B341)),
                const SizedBox(width: 4),
                Text(
                  '${repo.stargazersCount}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
                const SizedBox(width: 14),
                Icon(
                  Icons.call_split,
                  size: 15,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  repo.defaultBranch,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
              ],
            ),

            const Divider(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    icon: const Icon(Icons.account_tree_outlined, size: 16),
                    label: Text(
                      l10n.gitHubWorkflows,
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => _showRepoWorkflowsSheet(context, repo),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    icon: const Icon(Icons.playlist_add, size: 16),
                    label: const Text(
                      'Import Project',
                      style: TextStyle(fontSize: 12),
                    ),
                    onPressed: () => _handleImportProject(context, repo),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleImportProject(BuildContext context, GithubRepoEntity repo) async {
    final l10n = AppLocalizations.of(context);
    final projectsAsync = ref.read(projectsStreamProvider);

    // Check if project already imported
    final existing = projectsAsync.maybeWhen(
      data: (list) => list.any((p) => p.repositoryName == repo.fullName),
      orElse: () => false,
    );

    if (existing) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${repo.fullName} is already imported in DevOpsFlow projects!'),
            backgroundColor: AppColors.running,
          ),
        );
      }
      return;
    }

    try {
      final projectRepo = ref.read(projectRepositoryProvider);
      final newProject = ProjectEntity(
        id: '',
        ownerId: repo.owner,
        name: repo.name,
        description: repo.description ?? 'Imported from GitHub repository',
        repositoryName: repo.fullName,
        defaultBranch: repo.defaultBranch,
        isPrivate: repo.isPrivate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await projectRepo.createProject(newProject);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Project "${repo.name}" successfully imported!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to import project: $e'),
            backgroundColor: AppColors.failed,
          ),
        );
      }
    }
  }

  void _showRepoWorkflowsSheet(BuildContext context, GithubRepoEntity repo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _RepoWorkflowsSheet(repo: repo),
    );
  }

  Color _getLanguageColor(String language) {
    switch (language.toLowerCase()) {
      case 'dart':
        return const Color(0xFF00B4AB);
      case 'flutter':
        return const Color(0xFF02569B);
      case 'typescript':
        return const Color(0xFF3178C6);
      case 'javascript':
        return const Color(0xFFF7DF1E);
      case 'python':
        return const Color(0xFF3572A5);
      case 'go':
        return const Color(0xFF00ADD8);
      case 'rust':
        return const Color(0xFFDEA584);
      case 'html':
        return const Color(0xFFE34C26);
      case 'css':
        return const Color(0xFF563D7C);
      case 'shell':
      case 'bash':
        return const Color(0xFF89E051);
      case 'java':
        return const Color(0xFFB07219);
      case 'kotlin':
        return const Color(0xFFA97BFF);
      case 'swift':
        return const Color(0xFFF05138);
      default:
        return AppColors.primary;
    }
  }
}

class _RepoWorkflowsSheet extends ConsumerWidget {
  final GithubRepoEntity repo;

  const _RepoWorkflowsSheet({required this.repo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final workflowsAsync = ref.watch(
      githubWorkflowsProvider((owner: repo.owner, repo: repo.name)),
    );
    final runsAsync = ref.watch(
      githubWorkflowRunsProvider((owner: repo.owner, repo: repo.name, workflowId: null)),
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Drag Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              // Sheet Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    const Icon(Icons.rocket_launch, color: AppColors.primary, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            repo.fullName,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            l10n.gitHubWorkflows,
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
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      icon: const Icon(Icons.play_arrow, size: 16),
                      label: Text(l10n.triggerWorkflow, style: const TextStyle(fontSize: 11)),
                      onPressed: () => WorkflowDispatchDialog.show(context, repo: repo),
                    ),
                  ],
                ),
              ),

              const Divider(height: 20),

              // Tab-like Content: Recent Runs
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Workflows List Header
                    Text(
                      'Defined Workflows',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    workflowsAsync.when(
                      data: (workflows) {
                        if (workflows.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text('No workflow YAML files configured in .github/workflows'),
                          );
                        }
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: workflows.map((wf) {
                            return ActionChip(
                              avatar: const Icon(Icons.play_circle_outline, size: 16),
                              label: Text(wf.name, style: const TextStyle(fontSize: 12)),
                              onPressed: () {
                                WorkflowDispatchDialog.show(
                                  context,
                                  repo: repo,
                                  initialWorkflow: wf,
                                );
                              },
                            );
                          }).toList(),
                        );
                      },
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('Error loading workflows: $e'),
                    ),

                    const SizedBox(height: 20),

                    // Runs List Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.workflowRuns,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh, size: 18),
                          onPressed: () {
                            ref.invalidate(githubWorkflowRunsProvider);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    runsAsync.when(
                      data: (runs) {
                        if (runs.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: Text('No workflow runs recorded yet')),
                          );
                        }
                        return Column(
                          children: runs.map((run) {
                            final pipelineEntity = run.toPipelineEntity(
                              projectId: 'gh_${repo.name}',
                              projectName: repo.fullName,
                              ownerId: repo.owner,
                            );
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: DevOpsCard(
                                padding: const EdgeInsets.all(12),
                                onTap: () {
                                  Navigator.pop(context);
                                  context.push(
                                    '/pipelines/${pipelineEntity.id}',
                                    extra: pipelineEntity,
                                  );
                                },
                                child: Row(
                                  children: [
                                    StatusBadge.fromPipelineStatus(pipelineEntity.status),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            run.name,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '#${run.runNumber} • ${run.headBranch} • ${run.actorLogin}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark
                                                  ? AppColors.darkTextMuted
                                                  : AppColors.lightTextMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, size: 18),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                      loading: () => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      error: (err, _) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Error loading runs: $err',
                          style: const TextStyle(color: AppColors.failed),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
