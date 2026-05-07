import 'package:flutter/material.dart';

enum PostingStatus { active, paused, closed }

class Posting {
  const Posting({
    required this.id,
    required this.title,
    required this.department,
    required this.location,
    required this.type,
    required this.status,
    required this.applicants,
    required this.views,
    required this.newToday,
    required this.postedAt,
  });

  final String id;
  final String title;
  final String department;
  final String location;
  final String type;
  final PostingStatus status;
  final int applicants;
  final int views;
  final int newToday;
  final String postedAt;

  Posting copyWith({
    String? id,
    String? title,
    String? department,
    String? location,
    String? type,
    PostingStatus? status,
    int? applicants,
    int? views,
    int? newToday,
    String? postedAt,
  }) {
    return Posting(
      id: id ?? this.id,
      title: title ?? this.title,
      department: department ?? this.department,
      location: location ?? this.location,
      type: type ?? this.type,
      status: status ?? this.status,
      applicants: applicants ?? this.applicants,
      views: views ?? this.views,
      newToday: newToday ?? this.newToday,
      postedAt: postedAt ?? this.postedAt,
    );
  }
}

enum CandStatus { newC, shortlist, interview, rejected, offer, accepted }

class Candidate {
  const Candidate({
    required this.id,
    required this.name,
    required this.title,
    required this.avatar,
    required this.bg,
    required this.fg,
    required this.postingId,
    required this.matchScore,
    required this.status,
    required this.appliedAt,
    required this.location,
  });

  final String id;
  final String name;
  final String title;
  final String avatar;
  final Color bg;
  final Color fg;
  final String postingId;
  final int matchScore;
  final CandStatus status;
  final String appliedAt;
  final String location;

  Candidate copyWith({
    String? id,
    String? name,
    String? title,
    String? avatar,
    Color? bg,
    Color? fg,
    String? postingId,
    int? matchScore,
    CandStatus? status,
    String? appliedAt,
    String? location,
  }) {
    return Candidate(
      id: id ?? this.id,
      name: name ?? this.name,
      title: title ?? this.title,
      avatar: avatar ?? this.avatar,
      bg: bg ?? this.bg,
      fg: fg ?? this.fg,
      postingId: postingId ?? this.postingId,
      matchScore: matchScore ?? this.matchScore,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
      location: location ?? this.location,
    );
  }
}

class WeeklyStat {
  const WeeklyStat({required this.day, required this.value});
  final String day;
  final int value;
}
