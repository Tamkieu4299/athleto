import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final notificationsAsync = ref.watch(notificationsProvider);
    final data = notificationsAsync.valueOrNull;
    final notifications = (data?['notifications'] as List?)?.whereType<Map>().toList() ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () async {
                final client = ref.read(apiClientProvider);
                if (auth.accessToken == null) return;
                await client.markAllNotificationsRead(auth.accessToken!);
                ref.invalidate(notificationsProvider);
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notificationsAsync.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text(
                        'No notifications',
                        style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Booking updates will appear here.',
                        style: TextStyle(color: Colors.grey[500], fontSize: 13),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final notif = notifications[index];
                    final isRead = notif['read'] == true;
                    final type = notif['type']?.toString() ?? '';
                    final iconData = type == 'booking_confirmed'
                        ? Icons.check_circle_outline
                        : type == 'booking_cancelled'
                            ? Icons.cancel_outlined
                            : type == 'new_booking'
                                ? Icons.calendar_month
                                : Icons.notifications_outlined;
                    final iconColor = type == 'booking_confirmed'
                        ? const Color(0xFF005A3C)
                        : type == 'booking_cancelled'
                            ? const Color(0xFFCC3333)
                            : const Color(0xFF003EC7);

                    return GestureDetector(
                      onTap: () async {
                        if (!isRead) {
                          final client = ref.read(apiClientProvider);
                          if (auth.accessToken == null) return;
                          await client.markNotificationRead(notif['id'] as String, auth.accessToken!);
                          ref.invalidate(notificationsProvider);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isRead ? Colors.white : const Color(0xFFFAFBFF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isRead ? const Color(0xFFE0E3E5) : const Color(0xFFDDE1FF),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: iconColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(iconData, size: 20, color: iconColor),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    notif['title']?.toString() ?? '',
                                    style: TextStyle(
                                      fontWeight: isRead ? FontWeight.w600 : FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    notif['body']?.toString() ?? '',
                                    style: const TextStyle(color: Color(0xFF515F74), fontSize: 13, height: 1.3),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    notif['created_at']?.toString().substring(0, 16) ?? '',
                                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            if (!isRead)
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(left: 8, top: 4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF003EC7),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
