import 'package:flutter/foundation.dart';

enum NotificationKind { application, interview, system, message }

@immutable
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.kind,
    this.targetJobId,
    this.read = false,
  });

  final String id;
  final String title;
  final String message;
  final String time;
  final NotificationKind kind;
  final String? targetJobId;
  final bool read;

  NotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    String? time,
    NotificationKind? kind,
    Object? targetJobId = _sentinel,
    bool? read,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      kind: kind ?? this.kind,
      targetJobId: targetJobId == _sentinel
          ? this.targetJobId
          : targetJobId as String?,
      read: read ?? this.read,
    );
  }
}

const Object _sentinel = Object();
