import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/notification_item.dart';
import '../../../data/providers/notifications_provider.dart';
import '../../../l10n/app_strings.dart';

Future<void> showNotificationsSheet(BuildContext context) =>
    showProfileSheet<void>(
      context: context,
      child: const _NotificationsSheet(),
    );

class _NotificationsSheet extends ConsumerWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(context);
    final c = context.c;
    final items = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);

    return SheetScaffold(
      title: t.notificationsTitle,
      subtitle: t.notificationsSubtitle,
      body: items.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: c.muted,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🔔', style: TextStyle(fontSize: 32)),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t.notificationsEmpty,
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (items.any((n) => !n.read))
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: notifier.markAllRead,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            t.notificationsMarkAllRead,
                            style: TextStyle(
                              color: c.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ...items.map(
                    (n) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NotificationCard(
                        item: n,
                        onTap: () {
                          notifier.markRead(n.id);
                          _openNotificationTarget(context, n);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  IconData get _icon {
    switch (item.kind) {
      case NotificationKind.application:
        return LucideIcons.fileCheck;
      case NotificationKind.interview:
        return LucideIcons.calendarClock;
      case NotificationKind.message:
        return LucideIcons.messageCircle;
      case NotificationKind.system:
        return LucideIcons.sparkles;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.read ? c.background : c.accent.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.read ? c.border : c.accent.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(_icon, size: 18, color: c.foreground),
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
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.foreground,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!item.read)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: c.destructive,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.message,
                    style: TextStyle(
                      color: c.mutedForeground,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.time,
                    style: TextStyle(color: c.mutedForeground, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _openNotificationTarget(BuildContext context, NotificationItem item) {
  if (Navigator.of(context).canPop()) {
    Navigator.of(context).pop();
  }

  final jobId = item.targetJobId?.trim();
  if (jobId != null && jobId.isNotEmpty) {
    context.go('/job/$jobId');
    return;
  }

  switch (item.kind) {
    case NotificationKind.application:
    case NotificationKind.interview:
      context.go('/applications');
      break;
    case NotificationKind.message:
      context.go('/profile');
      break;
    case NotificationKind.system:
      context.go('/home');
      break;
  }
}
