import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../domain/entities/github_repo_entity.dart';
import '../../../../domain/entities/github_workflow_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/custom_text_field.dart';

class WorkflowDispatchDialog extends ConsumerStatefulWidget {
  final GithubRepoEntity repo;
  final GithubWorkflowEntity? initialWorkflow;

  const WorkflowDispatchDialog({
    super.key,
    required this.repo,
    this.initialWorkflow,
  });

  static Future<bool?> show(
    BuildContext context, {
    required GithubRepoEntity repo,
    GithubWorkflowEntity? initialWorkflow,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => WorkflowDispatchDialog(
        repo: repo,
        initialWorkflow: initialWorkflow,
      ),
    );
  }

  @override
  ConsumerState<WorkflowDispatchDialog> createState() =>
      _WorkflowDispatchDialogState();
}

class _WorkflowDispatchDialogState
    extends ConsumerState<WorkflowDispatchDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _branchController;
  GithubWorkflowEntity? _selectedWorkflow;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _branchController = TextEditingController(text: widget.repo.defaultBranch);
    _selectedWorkflow = widget.initialWorkflow;
  }

  @override
  void dispose() {
    _branchController.dispose();
    super.dispose();
  }

  Future<void> _handleDispatch() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedWorkflow == null) {
      setState(() {
        _errorMessage = 'Please select a workflow to trigger';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(githubRepositoryProvider);
      await repo.dispatchWorkflow(
        widget.repo.owner,
        widget.repo.name,
        _selectedWorkflow!.id,
        ref: _branchController.text.trim(),
      );

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.dispatchSuccess),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final workflowsAsync = ref.watch(
      githubWorkflowsProvider((owner: widget.repo.owner, repo: widget.repo.name)),
    );

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.play_circle_outline, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.triggerWorkflow,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  widget.repo.fullName,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.failed.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.failed.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.failed, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppColors.failed, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Workflow Selector
              Text(
                l10n.gitHubWorkflows,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              workflowsAsync.when(
                data: (workflows) {
                  if (workflows.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'No workflows found in this repository (.github/workflows/*.yml)',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    );
                  }

                  _selectedWorkflow ??= workflows.first;

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<GithubWorkflowEntity>(
                        isExpanded: true,
                        value: _selectedWorkflow,
                        items: workflows.map((wf) {
                          return DropdownMenuItem<GithubWorkflowEntity>(
                            value: wf,
                            child: Text(
                              wf.name,
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedWorkflow = val;
                          });
                        },
                      ),
                    ),
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                error: (err, _) => Text(
                  'Failed to load workflows: $err',
                  style: const TextStyle(color: AppColors.failed, fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),

              // Branch Input
              CustomTextField(
                controller: _branchController,
                label: l10n.branchToRun,
                hint: 'e.g. main, develop',
                prefixIcon: Icons.call_split,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.fieldRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Text(
                'GitHub Actions requires workflow_dispatch event trigger in the workflow file.',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _handleDispatch,
          icon: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.rocket_launch, size: 16),
          label: Text(l10n.triggerWorkflow),
        ),
      ],
    );
  }
}
