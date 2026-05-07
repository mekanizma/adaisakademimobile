import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/check_in.dart';
import '../models/job.dart';
import 'mock_data.dart';

class CheckInsNotifier extends Notifier<List<CheckInRecord>> {
  @override
  List<CheckInRecord> build() => [];

  /// QR string'i ile eşleşen başvuruyu bulup en son kaydının tipine göre
  /// in/out toggle eder. Sonuç: işlenen kayıt veya `null` (kod tanınmadıysa).
  ({Application application, CheckInRecord record})? toggleByQrCode(
    String code,
  ) {
    final apps = ref.read(applicationsProvider.notifier);
    final app = apps.byQrCode(code);
    if (app == null) return null;

    final last = recordsForApplication(app.id).lastOrNull;
    final nextType = (last == null || last.type == CheckType.checkOut)
        ? CheckType.checkIn
        : CheckType.checkOut;

    final rec = CheckInRecord(
      id: 'r${DateTime.now().microsecondsSinceEpoch}',
      applicationId: app.id,
      type: nextType,
      timestamp: DateTime.now(),
    );
    state = [...state, rec];
    return (application: app, record: rec);
  }

  List<CheckInRecord> recordsForApplication(String applicationId) {
    final list = state.where((r) => r.applicationId == applicationId).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return list;
  }

  CheckInRecord? lastFor(String applicationId) {
    final list = recordsForApplication(applicationId);
    return list.isEmpty ? null : list.last;
  }
}

final checkInsProvider =
    NotifierProvider<CheckInsNotifier, List<CheckInRecord>>(
      CheckInsNotifier.new,
    );
