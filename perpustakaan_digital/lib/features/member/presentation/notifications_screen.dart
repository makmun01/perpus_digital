import 'package:flutter/material.dart';
import '../../../core/models/notification_model.dart';
import '../../../core/services/app_state_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/state_views.dart';

class NotificationsScreen extends StatelessWidget {
  final AppStateProvider appState;

  const NotificationsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final notifications = appState.memberNotifications;
        final unreadCount = appState.unreadNotificationCount;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppHeader(
            title: 'Notifikasi',
            subtitle: unreadCount > 0
                ? '$unreadCount pemberitahuan belum dibaca'
                : 'Semua pemberitahuan sudah dibaca',
            actions: [
              if (unreadCount > 0)
                TextButton(
                  onPressed: appState.markAllNotificationsRead,
                  child: const Text('Tandai Semua'),
                ),
            ],
          ),
          body: notifications.isEmpty
              ? const EmptyStateView(
                  icon: Icons.notifications_none_rounded,
                  title: 'Belum Ada Notifikasi',
                  message:
                      'Pemberitahuan peminjaman, pembayaran, dan batas waktu pengembalian akan muncul di sini.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notif = notifications[index];
                    return InkWell(
                      onTap: () => appState.markNotificationRead(notif.id),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: notif.isRead
                              ? AppColors.surface
                              : AppColors.accentLight.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: notif.isRead ? AppColors.border : AppColors.accentSky,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _iconColor(notif.type).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _iconForType(notif.type),
                                color: _iconColor(notif.type),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notif.title,
                                          style: AppTypography.titleMedium.copyWith(
                                            fontWeight: notif.isRead
                                                ? FontWeight.w600
                                                : FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (!notif.isRead)
                                        Container(
                                          width: 8,
                                          height: 8,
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
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatTime(notif.createdAt),
                                    style: AppTypography.labelSmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  IconData _iconForType(NotificationType type) {
    return switch (type) {
      NotificationType.loan => Icons.menu_book_rounded,
      NotificationType.payment => Icons.verified_rounded,
      NotificationType.reminder => Icons.alarm_rounded,
      NotificationType.returnBook => Icons.assignment_turned_in_rounded,
      NotificationType.system => Icons.info_outline_rounded,
    };
  }

  Color _iconColor(NotificationType type) {
    return switch (type) {
      NotificationType.loan => AppColors.primary,
      NotificationType.payment => AppColors.success,
      NotificationType.reminder => AppColors.warning,
      NotificationType.returnBook => AppColors.accentSky,
      NotificationType.system => AppColors.primaryNavy,
    };
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inDays < 1) return '${diff.inHours} jam lalu';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
