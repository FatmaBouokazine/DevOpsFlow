import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/notification_entity.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/widgets/devops_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_skeleton.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _onlyUnread = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notificationsAsync = ref.watch(notificationsStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        actions: [
          TextButton(
            onPressed: () async {
              final repo = ref.read(notificationRepositoryProvider);
              await repo.markAllAsRead('default_user');
              ref.invalidate(notificationsStreamProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.notificationMarked),
                    backgroundColor: AppColors.primary,
                  ),
                );
              }
            },
            child: Text(l10n.markAllAsRead),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: Border(
                bottom: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
            child: Row(
              children: [
                FilterChip(
                  selected: !_onlyUnread,
                  label: Text(l10n.all),
                  onSelected: (_) => setState(() => _onlyUnread = false),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  selected: _onlyUnread,
                  label: const Text('Unread Only'),
                  onSelected: (_) => setState(() => _onlyUnread = true),
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: notificationsAsync.when(
              loading: () => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: 4,
                separatorBuilder: (_, i) => const SizedBox(height: 10),
                itemBuilder: (_, i) => const LoadingSkeleton(height: 80),
              ),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (notifications) {
                final filtered = _onlyUnread
                    ? notifications.where((n) => !n.isRead).toList()
                    : notifications;

                if (filtered.isEmpty) {
                  return EmptyStateWidget(
                    title: l10n.noNotifications,
                    icon: Icons.notifications_none,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, i) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final notif = filtered[index];
                    return DevOpsCard(
                      backgroundColor: notif.isRead
                          ? null
                          : (isDark
                              ? const Color(0xFF1C2128)
                              : const Color(0xFFF0F6FC)),
                      onTap: () async {
                        if (!notif.isRead) {
                          final repo = ref.read(notificationRepositoryProvider);
                          await repo.markAsRead(notif.id);
                          ref.invalidate(notificationsStreamProvider);
                        }
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildNotificationIcon(notif.type),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notif.title,
                                        style: TextStyle(
                                          fontWeight: notif.isRead
                                              ? FontWeight.w600
                                              : FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    if (!notif.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        margin: const EdgeInsets.only(left: 6),
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notif.message,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  DateFormatter.timeAgo(notif.createdAt),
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

  Widget _buildNotificationIcon(NotificationType type) {
    Color color;
    IconData icon;

    switch (type) {
      case NotificationType.pipelineFailed:
        color = AppColors.failedLight;
        icon = Icons.cancel;
        break;
      case NotificationType.pipelineSuccess:
        color = AppColors.successLight;
        icon = Icons.check_circle;
        break;
      case NotificationType.deploymentSuccess:
        color = AppColors.deploymentLight;
        icon = Icons.rocket_launch;
        break;
      case NotificationType.deploymentFailed:
        color = AppColors.failedLight;
        icon = Icons.error_outline;
        break;
      case NotificationType.systemAlert:
        color = AppColors.runningLight;
        icon = Icons.notifications_active;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}
