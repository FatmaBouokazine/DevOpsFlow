import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/ad_banner_widget.dart';
import '../../../../shared/widgets/devops_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final prefs = ref.watch(preferencesServiceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appearance & Theme Section
            Text(
              l10n.appearance,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
            DevOpsCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.palette_outlined, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        l10n.theme,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ThemeTile(
                    label: l10n.themeDark,
                    icon: Icons.dark_mode_outlined,
                    isSelected: themeMode == ThemeMode.dark,
                    onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark),
                  ),
                  _ThemeTile(
                    label: l10n.themeLight,
                    icon: Icons.light_mode_outlined,
                    isSelected: themeMode == ThemeMode.light,
                    onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light),
                  ),
                  _ThemeTile(
                    label: l10n.themeSystem,
                    icon: Icons.brightness_auto_outlined,
                    isSelected: themeMode == ThemeMode.system,
                    onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Language & Localization Section
            Text(
              l10n.language,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
            DevOpsCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.language, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        l10n.language,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _LanguageTile(
                    code: 'en',
                    label: l10n.english,
                    currentCode: locale.languageCode,
                    onSelect: () => ref.read(localeProvider.notifier).setLocale('en'),
                  ),
                  _LanguageTile(
                    code: 'fr',
                    label: l10n.french,
                    currentCode: locale.languageCode,
                    onSelect: () => ref.read(localeProvider.notifier).setLocale('fr'),
                  ),
                  _LanguageTile(
                    code: 'ar',
                    label: l10n.arabic,
                    currentCode: locale.languageCode,
                    isRtl: true,
                    onSelect: () => ref.read(localeProvider.notifier).setLocale('ar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Notification Preferences
            Text(
              l10n.notificationsSettings,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
            DevOpsCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  StatefulBuilder(
                    builder: (context, setTileState) {
                      final val = prefs.getNotifyOnFailures();
                      return SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.notifyOnFailures, style: const TextStyle(fontSize: 13)),
                        value: val,
                        onChanged: (newVal) async {
                          await prefs.setNotifyOnFailures(newVal);
                          setTileState(() {});
                        },
                      );
                    },
                  ),
                  const Divider(height: 1),
                  StatefulBuilder(
                    builder: (context, setTileState) {
                      final val = prefs.getNotifyOnDeployments();
                      return SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.notifyOnDeployments, style: const TextStyle(fontSize: 13)),
                        value: val,
                        onChanged: (newVal) async {
                          await prefs.setNotifyOnDeployments(newVal);
                          setTileState(() {});
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Part 2: GitHub CI/CD Integration
            Text(
              l10n.githubIntegration,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Consumer(
              builder: (context, ref, _) {
                final isConnectedAsync = ref.watch(githubConnectedProvider);
                final currentUserAsync = ref.watch(githubCurrentUserProvider);

                return DevOpsCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.code, size: 22, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.githubIntegration,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                isConnectedAsync.when(
                                  data: (connected) => Text(
                                    connected
                                        ? currentUserAsync.maybeWhen(
                                            data: (u) => '${l10n.connectedAs} @${u?.login}',
                                            orElse: () => l10n.githubConnected,
                                          )
                                        : l10n.githubDisconnected,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: connected ? AppColors.success : AppColors.failed,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  loading: () => const Text('Checking...', style: TextStyle(fontSize: 12)),
                                  error: (_, __) => const Text('Error', style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onPressed: () => context.push('/github/connect'),
                            child: Text(
                              isConnectedAsync.maybeWhen(
                                data: (c) => c ? 'Manage' : 'Connect',
                                orElse: () => 'Connect',
                              ),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.folder_copy_outlined, size: 20),
                        title: Text(l10n.gitHubRepos, style: const TextStyle(fontSize: 13)),
                        trailing: const Icon(Icons.chevron_right, size: 18),
                        onTap: () => context.push('/github/repos'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Part 2: Push Notifications & FCM Diagnostic
            Text(
              l10n.pushNotifications,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
            DevOpsCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined, size: 22, color: AppColors.running),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.pushNotifications,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            Text(
                              NotificationService.instance.fcmToken != null
                                  ? 'FCM Token active and registered'
                                  : 'Device ready for notifications',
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
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                    ),
                    icon: const Icon(Icons.send_outlined, size: 16),
                    label: Text(l10n.testPushNotification, style: const TextStyle(fontSize: 13)),
                    onPressed: () async {
                      await NotificationService.instance.triggerTestNotification(
                        title: '⚠️ Pipeline Alert: Build Failed',
                        body: 'GitHub Actions workflow "CI / Release" failed on branch main at commit 9f4a12.',
                        pipelineId: 'pipe_1',
                        projectName: 'DevOpsFlow App',
                        status: 'failed',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.notificationSent),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Google Mobile Ads Official Test Banner Unit
            Text(
              l10n.adSupport,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
            const AdBannerWidget(),
            const SizedBox(height: 20),

            // App Info
            Center(
              child: Column(
                children: [
                  Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Flutter • Firebase • Riverpod • Clean Architecture',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String code;
  final String label;
  final String currentCode;
  final bool isRtl;
  final VoidCallback onSelect;

  const _LanguageTile({
    required this.code,
    required this.label,
    required this.currentCode,
    this.isRtl = false,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = code == currentCode;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.2)
              : const Color(0xFF21262D),
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Text(
          code.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? AppColors.primaryLight : AppColors.darkTextSecondary,
          ),
        ),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, size: 20, color: AppColors.primaryLight)
          : null,
      onTap: onSelect,
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        size: 20,
        color: isSelected ? AppColors.primaryLight : AppColors.darkTextSecondary,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.primaryLight : AppColors.darkTextMuted,
            width: 2,
          ),
          color: isSelected ? AppColors.primaryLight : Colors.transparent,
        ),
        child: isSelected
            ? const Center(
                child: Icon(Icons.check, size: 12, color: Colors.white),
              )
            : null,
      ),
      onTap: onTap,
    );
  }
}
