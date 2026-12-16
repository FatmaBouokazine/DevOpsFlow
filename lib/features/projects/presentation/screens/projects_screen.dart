import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/project_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_skeleton.dart';
import '../../../../features/authentication/presentation/providers/auth_provider.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'all'; // all, public, private

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final projectsAsync = ref.watch(projectsStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          // Search & Filter Bar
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
                        horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilterChip(
                      selected: _selectedFilter == 'all',
                      label: Text(l10n.all),
                      onSelected: (_) => setState(() => _selectedFilter = 'all'),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: _selectedFilter == 'private',
                      label: const Text('Private'),
                      onSelected: (_) =>
                          setState(() => _selectedFilter = 'private'),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: _selectedFilter == 'public',
                      label: const Text('Public'),
                      onSelected: (_) =>
                          setState(() => _selectedFilter = 'public'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Project List
          Expanded(
            child: projectsAsync.when(
              loading: () => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: 4,
                separatorBuilder: (_, i) => const SizedBox(height: 12),
                itemBuilder: (_, i) => const LoadingSkeleton(height: 110),
              ),
              error: (err, _) => Center(
                child: Text('Error: $err'),
              ),
              data: (projects) {
                final filtered = projects.where((p) {
                  final matchesSearch = p.name.toLowerCase().contains(_searchQuery) ||
                      p.repositoryName.toLowerCase().contains(_searchQuery);
                  final matchesFilter = _selectedFilter == 'all' ||
                      (_selectedFilter == 'private' && p.isPrivate) ||
                      (_selectedFilter == 'public' && !p.isPrivate);
                  return matchesSearch && matchesFilter;
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyStateWidget(
                    title: l10n.noProjectsFound,
                    actionLabel: l10n.newProject,
                    onAction: () => _openCreateProjectModal(context),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, i) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final project = filtered[index];
                    return DevOpsCard(
                      onTap: () {
                        context.push('/projects/${project.id}', extra: project);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Hero(
                                      tag: 'project_icon_${project.id}',
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.folder,
                                          size: 18,
                                          color: AppColors.primaryLight,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Hero(
                                        tag: 'project_title_${project.id}',
                                        child: Material(
                                          color: Colors.transparent,
                                          child: Text(
                                            project.name,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? AppColors.darkTextPrimary
                                                  : AppColors.lightTextPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : AppColors.lightBorder,
                                  ),
                                ),
                                child: Text(
                                  project.isPrivate ? 'Private' : 'Public',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            project.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(
                                Icons.bookmark_border,
                                size: 14,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  project.repositoryName,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                    fontFamily: 'monospace',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                Icons.call_split,
                                size: 14,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                project.defaultBranch,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                DateFormatter.timeAgo(project.updatedAt),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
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
        onPressed: () => _openCreateProjectModal(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.newProject),
      ),
    );
  }

  void _openCreateProjectModal(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final repoCtrl = TextEditingController();
    final branchCtrl = TextEditingController(text: 'main');
    bool isPrivate = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final l10n = AppLocalizations.of(context);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.createProjectTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: nameCtrl,
                        label: l10n.projectName,
                        hint: 'e.g. Notification Service',
                        validator: (val) =>
                            val?.trim().isEmpty == true ? l10n.fieldRequired : null,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: descCtrl,
                        label: l10n.projectDescription,
                        hint: 'Brief summary of the repository',
                        maxLines: 2,
                        validator: (val) =>
                            val?.trim().isEmpty == true ? l10n.fieldRequired : null,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: repoCtrl,
                        label: l10n.repositoryName,
                        hint: 'organization/repo-name',
                        validator: (val) =>
                            val?.trim().isEmpty == true ? l10n.fieldRequired : null,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: branchCtrl,
                        label: l10n.defaultBranch,
                        hint: 'main',
                        validator: (val) =>
                            val?.trim().isEmpty == true ? l10n.fieldRequired : null,
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.isPrivate, style: const TextStyle(fontSize: 14)),
                        value: isPrivate,
                        onChanged: (val) {
                          setModalState(() {
                            isPrivate = val;
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          Navigator.pop(ctx);

                          final user = ref.read(currentUserProvider);
                          final projectRepo = ref.read(projectRepositoryProvider);

                          final newProject = ProjectEntity(
                            id: '',
                            ownerId: user?.id ?? 'default_user',
                            name: nameCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                            repositoryName: repoCtrl.text.trim(),
                            defaultBranch: branchCtrl.text.trim(),
                            isPrivate: isPrivate,
                            createdAt: DateTime.now(),
                            updatedAt: DateTime.now(),
                          );

                          await projectRepo.createProject(newProject);
                          ref.invalidate(projectsStreamProvider);

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.projectCreatedSuccess),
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
              ),
            );
          },
        );
      },
    );
  }
}
