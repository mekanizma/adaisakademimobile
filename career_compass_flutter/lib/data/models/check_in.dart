import 'package:flutter/foundation.dart';

enum CheckType { checkIn, checkOut }

@immutable
class CheckInRecord {
  const CheckInRecord({
    required this.id,
    required this.applicationId,
    required this.type,
    required this.timestamp,
  });

  final String id;
  final String applicationId;
  final CheckType type;
  final DateTime timestamp;
}
