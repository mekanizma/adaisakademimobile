import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../models/notification_item.dart';
import 'auth_session_provider.dart';

class NotificationsNotifier extends Notifier<List<NotificationItem>> {
  final ApiClient _api = ApiClient();

  @override
  List<NotificationItem> build() {
    Future.microtask(_hydrateFromApi);
    if (!kDebugMode) return const <NotificationItem>[];
    return const [
    NotificationItem(
      id: 'n1',
      title: 'Mülakat daveti',
      message:
          "Notion · Senior Product Designer pozisyonu için mülakata davet edildin.",
      time: '5 dk önce',
      kind: NotificationKind.interview,
      targetJobId: '1',
    ),
    NotificationItem(
      id: 'n2',
      title: 'Başvurun incelendi',
      message: 'Stripe başvurunu inceledi. Yakında geri dönüş yapılacak.',
      time: '2 sa önce',
      kind: NotificationKind.application,
      targetJobId: '2',
    ),
    NotificationItem(
      id: 'n3',
      title: 'Yeni mesaj',
      message: 'Trendyol İK ekibinden yeni bir mesajın var.',
      time: 'Dün',
      kind: NotificationKind.message,
    ),
    NotificationItem(
      id: 'n4',
      title: 'Profil önerisi',
      message: "CV'ne yeni bir yetenek ekleyerek görünürlüğünü artırabilirsin.",
      time: '2 gün önce',
      kind: NotificationKind.system,
      read: true,
    ),
    ];
  }

  Future<void> _hydrateFromApi() async {
    final token = ref.read(authSessionProvider).accessToken;
    if (token == null || token.isEmpty) return;
    try {
      final res = await _api.post('/SystemUsers/MyNotifications', bearerToken: token);
      final rawData = res['data'];
      final data = switch (rawData) {
        List<dynamic> l => l,
        Map<dynamic, dynamic> m => (m['data'] as List?)?.cast<dynamic>() ?? const [],
        _ => const <dynamic>[],
      };
      if (data.isEmpty) return;
      state = data.whereType<Map>().map((raw) {
        final m = raw.cast<String, dynamic>();
        final template = m['templateCode']?.toString().toLowerCase() ?? '';
        final kind = template.contains('interview')
            ? NotificationKind.interview
            : (template.contains('application') || template.contains('apply'))
            ? NotificationKind.application
            : template.contains('message')
            ? NotificationKind.message
            : NotificationKind.system;
        return NotificationItem(
          id: m['id'].toString(),
          title: m['title']?.toString() ?? 'Bildirim',
          message: m['body']?.toString() ?? '',
          time: m['createdAt']?.toString() ?? '-',
          kind: kind,
          targetJobId: _extractJobId(m),
          read: m['isRead'] == true,
        );
      }).toList();
    } catch (_) {}
  }

  int get unreadCount => state.where((n) => !n.read).length;

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(read: true) else n,
    ];
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(read: true)];
  }
}

String? _extractJobId(Map<String, dynamic> m) {
  const candidateKeys = ['jobPostingId', 'jobId', 'relatedJobId', 'entityId'];
  for (final key in candidateKeys) {
    final raw = m[key];
    final parsed = raw?.toString().trim();
    if (parsed != null && parsed.isNotEmpty) return parsed;
  }

  final payload = (m['payload'] as Map?)?.cast<String, dynamic>();
  if (payload != null) {
    for (final key in candidateKeys) {
      final raw = payload[key];
      final parsed = raw?.toString().trim();
      if (parsed != null && parsed.isNotEmpty) return parsed;
    }
  }
  return null;
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<NotificationItem>>(
      NotificationsNotifier.new,
    );

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider);
  return list.where((n) => !n.read).length;
});
