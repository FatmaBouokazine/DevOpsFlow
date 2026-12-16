import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../domain/entities/github_user_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/devops_card.dart';

class GithubConnectScreen extends ConsumerStatefulWidget {
  const GithubConnectScreen({super.key});

  @override
  ConsumerState<GithubConnectScreen> createState() => _GithubConnectScreenState();
}

class _GithubConnectScreenState extends ConsumerState<GithubConnectScreen> {
  final _tokenController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _handleConnect() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(githubRepositoryProvider);
      final user = await repo.connectAccount(_tokenController.text.trim());
      ref.invalidate(githubConnectedProvider);
      ref.invalidate(githubCurrentUserProvider);
      ref.invalidate(githubRepositoriesProvider);

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.githubConnected} (${user?.login})'),
            backgroundColor: AppColors.success,
          ),
        );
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

  Future<void> _handleDisconnect() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.disconnectGithub,
      message: l10n.disconnectConfirm,
      confirmText: l10n.disconnectGithub,
      confirmColor: AppColors.failed,
    );

    if (confirmed == true) {
      final repo = ref.read(githubRepositoryProvider);
      await repo.disconnectAccount();
      _tokenController.clear();
      ref.invalidate(githubConnectedProvider);
      ref.invalidate(githubCurrentUserProvider);
      ref.invalidate(githubRepositoriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.githubDisconnected),
            backgroundColor: AppColors.darkCard,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isConnectedAsync = ref.watch(githubConnectedProvider);
    final userAsync = ref.watch(githubCurrentUserProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isConnected = isConnectedAsync.value ?? false;
    final githubUser = userAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.githubIntegration),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            DevOpsCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF21262D) : const Color(0xFFF0F6FC),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isConnected ? AppColors.successLight : AppColors.darkBorder,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.code,
                      size: 32,
                      color: isConnected ? AppColors.successLight : AppColors.darkTextMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isConnected ? l10n.githubConnected : l10n.connectGithub,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isConnected
                        ? '${l10n.connectedAs} @${githubUser?.login ?? "user"}'
                        : 'Connect your GitHub account using a Personal Access Token to monitor live GitHub Actions workflows, jobs, and logs.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (isConnected && githubUser != null) ...[
              // Connected User Details Card
              _buildConnectedUserCard(githubUser, isDark, l10n),
              const SizedBox(height: 20),

              // Action buttons: View Repositories & Disconnect
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed('/github/repos');
                },
                icon: const Icon(Icons.folder_shared_outlined),
                label: Text(l10n.gitHubRepos),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.failed,
                  side: const BorderSide(color: AppColors.failed),
                ),
                onPressed: _handleDisconnect,
                icon: const Icon(Icons.link_off),
                label: Text(l10n.disconnectGithub),
              ),
            ] else ...[
              // Connection Form Card
              DevOpsCard(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.failedBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.failed.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, size: 18, color: AppColors.failed),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: AppColors.failedLight, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      CustomTextField(
                        controller: _tokenController,
                        label: l10n.personalAccessToken,
                        hint: l10n.patHint,
                        prefixIcon: Icons.key_outlined,
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.fieldRequired;
                          }
                          if (!value.trim().startsWith('ghp_') && !value.trim().startsWith('github_pat_')) {
                            return 'Token should start with ghp_ or github_pat_';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Token Security Guide
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.security, size: 16, color: AppColors.primaryLight),
                                const SizedBox(width: 6),
                                Text(
                                  'Security & Required Scopes',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '• repo: Full control of private repositories & workflow runs\n'
                              '• workflow: Update GitHub Actions workflows\n'
                              '• read:user: Read user profile data\n\n'
                              'Tokens are stored strictly on device encrypted storage (Keystore/Keychain) and never sent to external servers.',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleConnect,
                        child: _isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(l10n.verifyAndSave),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectedUserCard(GithubUserEntity user, bool isDark, AppLocalizations l10n) {
    return DevOpsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(user.avatarUrl),
                backgroundColor: AppColors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name.isNotEmpty ? user.name : user.login,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      '@${user.login}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, size: 14, color: AppColors.successLight),
                    SizedBox(width: 4),
                    Text(
                      'Verified',
                      style: TextStyle(color: AppColors.successLight, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _UserStatItem(label: 'Public Repos', value: '${user.publicRepos}'),
              _UserStatItem(label: 'Private Repos', value: '${user.totalPrivateRepos}'),
              _UserStatItem(label: 'API Status', value: 'Healthy'),
            ],
          ),
        ],
      ),
    );
  }
}

class _UserStatItem extends StatelessWidget {
  final String label;
  final String value;

  const _UserStatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
        ),
      ],
    );
  }
}
