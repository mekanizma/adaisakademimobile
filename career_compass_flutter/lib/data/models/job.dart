import 'package:flutter/material.dart';

class Job {
  const Job({
    required this.id,
    required this.title,
    required this.company,
    required this.logo,
    required this.logoBg,
    required this.logoFg,
    required this.location,
    required this.type,
    required this.salary,
    required this.tags,
    required this.postedAt,
    this.featured = false,
    required this.description,
    required this.responsibilities,
    required this.requirements,
    required this.applicants,
  });

  final String id;
  final String title;
  final String company;
  final String logo;
  final Color logoBg;
  final Color logoFg;
  final String location;
  final String type;
  final String salary;
  final List<String> tags;
  final String postedAt;
  final bool featured;
  final String description;
  final List<String> responsibilities;
  final List<String> requirements;
  final int applicants;
}

enum AppStatus { pending, reviewed, interview, rejected, offer }

class Application {
  const Application({
    required this.id,
    required this.jobId,
    required this.status,
    required this.appliedAt,
    required this.qrCode,
  });

  final String id;
  final String jobId;
  final AppStatus status;
  final String appliedAt;

  /// Check-in/out için kullanılan kişiye özel kod (örn. `ADA-APP-a1-7Q3`).
  final String qrCode;

  Application copyWith({
    String? id,
    String? jobId,
    AppStatus? status,
    String? appliedAt,
    String? qrCode,
  }) {
    return Application(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
      qrCode: qrCode ?? this.qrCode,
    );
  }
}

class JobCategory {
  const JobCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.count,
  });
  final String id;
  final String label;
  final String icon;
  final int count;
}
