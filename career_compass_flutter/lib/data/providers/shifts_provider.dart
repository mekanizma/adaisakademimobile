import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/shift.dart';

class ShiftsNotifier extends Notifier<List<Shift>> {
  @override
  List<Shift> build() => const [
    Shift(
      id: 'sh-p1-morning',
      postingId: 'p1',
      name: 'Sabah',
      startMinutes: 9 * 60,
      endMinutes: 17 * 60,
    ),
    Shift(
      id: 'sh-p1-evening',
      postingId: 'p1',
      name: 'Akşam',
      startMinutes: 17 * 60,
      endMinutes: 23 * 60,
    ),
    Shift(
      id: 'sh-p2-day',
      postingId: 'p2',
      name: 'Gündüz',
      startMinutes: 9 * 60,
      endMinutes: 18 * 60,
    ),
    Shift(
      id: 'sh-p2-night',
      postingId: 'p2',
      name: 'Gece',
      startMinutes: 22 * 60,
      endMinutes: 6 * 60,
    ),
    Shift(
      id: 'sh-p3-flex',
      postingId: 'p3',
      name: 'Esnek',
      startMinutes: 10 * 60,
      endMinutes: 19 * 60,
    ),
    Shift(
      id: 'sh-p4-day',
      postingId: 'p4',
      name: 'Tek Vardiya',
      startMinutes: 8 * 60 + 30,
      endMinutes: 17 * 60 + 30,
    ),
  ];

  List<Shift> forPosting(String postingId) =>
      state.where((s) => s.postingId == postingId).toList();

  /// O an aktif olan vardiyayı döner. Birden çok vardiya çakışırsa ilkini.
  /// Hiç eşleşmezse `null`.
  Shift? activeShiftFor(String postingId, {DateTime? now}) {
    final t = now ?? DateTime.now();
    final m = t.hour * 60 + t.minute;
    for (final s in forPosting(postingId)) {
      if (s.containsMinute(m)) return s;
    }
    return null;
  }
}

final shiftsProvider = NotifierProvider<ShiftsNotifier, List<Shift>>(
  ShiftsNotifier.new,
);
