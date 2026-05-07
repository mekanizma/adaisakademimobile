import 'package:flutter/foundation.dart';

@immutable
class Shift {
  const Shift({
    required this.id,
    required this.postingId,
    required this.name,
    required this.startMinutes,
    required this.endMinutes,
  });

  final String id;
  final String postingId;
  final String name;

  /// Gün başından itibaren dakika (0..1439).
  final int startMinutes;

  /// Gün başından itibaren dakika. `endMinutes <= startMinutes` ise gece
  /// vardiyası (overnight) olarak değerlendirilir.
  final int endMinutes;

  bool get isOvernight => endMinutes <= startMinutes;

  /// Verilen dakika içeriyor mu? Overnight için iki aralık birleşik kontrol.
  bool containsMinute(int m) {
    if (!isOvernight) return m >= startMinutes && m < endMinutes;
    return m >= startMinutes || m < endMinutes;
  }

  String get rangeLabel => '${_fmt(startMinutes)} – ${_fmt(endMinutes)}';

  static String _fmt(int m) {
    final h = (m ~/ 60) % 24;
    final mm = m % 60;
    return '${h.toString().padLeft(2, '0')}:${mm.toString().padLeft(2, '0')}';
  }
}
