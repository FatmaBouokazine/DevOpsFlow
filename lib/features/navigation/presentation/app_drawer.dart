import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../authentication/presentation/providers/auth_provider.dart';

class AppDrawer extends ConsumerWidget {
  final int currentNavIndex;
  const AppDrawer({super.key, this.currentNavIndex = 0});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final authRepo = ref.read(authRepositoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161B22) : const Color(0xFFF6F8FA),
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      user?.name.isNotEmpty == true
                          ? user!.name.substring(0, 1).toUpperCase()
                          : 'D',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'DevOps Engineer',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'engineer@devopsflow.io',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            l10n.roleTitle,
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _DrawerItem(
                    icon: Icons.dashboard_outlined,
                    activeIcon: Icons.dashboard,
                    title: l10n.dashboard,
                    isSelected: currentNavIndex == 0,
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/dashboard');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.folder_outlined,
                    activeIcon: Icons.folder,
                    title: l10n.projects,
                    isSelected: currentNavIndex == 1,
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/projects');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.alt_route,
                    activeIcon: Icons.alt_route,
                    title: l10n.pipelines,
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/pipelines');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.rocket_launch_outlined,
                    activeIcon: Icons.rocket_launch,
                    title: l10n.deployments,
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/deployments');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.notifications_none,
                    activeIcon: Icons.notifications,
                    title: l10n.notifications,
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/notifications');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.code,
                    activeIcon: Icons.code,
                    title: l10n.gitHubRepos,
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/github/repos');
                    },
                  ),
                  const Divider(),
                  _DrawerItem(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings,
                    title: l10n.settings,
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/settings');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.info_outline,
                    activeIcon: Icons.info,
                    title: l10n.about,
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/about');
                    },
                  ),
                ],
              ),
            ),

            // Sign out at bottom
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.failed),
              title: Text(
                l10n.signOut,
                style: const TextStyle(
                  color: AppColors.failed,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                final shouldSignOut = await ConfirmDialog.show(
                  context,
                  title: l10n.signOutConfirmTitle,
                  message: l10n.signOutConfirmMsg,
                  confirmText: l10n.signOut,
                  confirmColor: AppColors.failed,
                );
                if (shouldSignOut == true) {
                  await authRepo.signOut();
                  ref.read(currentUserProvider.notifier).setUser(null);
                  if (context.mounted) {
                    context.go('/login');
                  }
                }
              },
            ),
            const SizedBox(height: 8),
            Text(
              '${AppConstants.appName} • ${AppConstants.appVersion}',
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.activeIcon,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        selected: isSelected,
        selectedTileColor: AppColors.primary.withValues(alpha: 0.15),
        leading: Icon(
          isSelected ? activeIcon : icon,
          color: isSelected
              ? AppColors.primaryLight
              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? AppColors.primaryLight
                : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
