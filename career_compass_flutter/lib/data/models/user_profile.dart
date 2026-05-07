import 'package:flutter/foundation.dart';

@immutable
class Cv {
  const Cv({
    required this.id,
    required this.name,
    required this.sizeKb,
    required this.updatedAt,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final int sizeKb;
  final DateTime updatedAt;
  final bool isPrimary;

  Cv copyWith({
    String? id,
    String? name,
    int? sizeKb,
    DateTime? updatedAt,
    bool? isPrimary,
  }) {
    return Cv(
      id: id ?? this.id,
      name: name ?? this.name,
      sizeKb: sizeKb ?? this.sizeKb,
      updatedAt: updatedAt ?? this.updatedAt,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}

@immutable
class Skill {
  const Skill({required this.id, required this.name, required this.level});

  /// 1..5 arası yetkinlik seviyesi.
  final int level;
  final String id;
  final String name;

  Skill copyWith({String? id, String? name, int? level}) {
    return Skill(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
    );
  }
}

@immutable
class Experience {
  const Experience({
    required this.id,
    required this.company,
    required this.title,
    required this.startDate,
    this.endDate,
    this.description = '',
  });

  final String id;
  final String company;
  final String title;

  /// Görüntülenecek format: `Oca 2022`
  final String startDate;

  /// `null` ise hâlâ devam ediyor.
  final String? endDate;
  final String description;

  bool get isCurrent => endDate == null || endDate!.trim().isEmpty;

  Experience copyWith({
    String? id,
    String? company,
    String? title,
    String? startDate,
    Object? endDate = _sentinel,
    String? description,
  }) {
    return Experience(
      id: id ?? this.id,
      company: company ?? this.company,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate == _sentinel ? this.endDate : endDate as String?,
      description: description ?? this.description,
    );
  }
}

const Object _sentinel = Object();

enum ProfileVisibility { public, recruitersOnly, private }

@immutable
class PrivacySettings {
  const PrivacySettings({
    this.visibility = ProfileVisibility.public,
    this.allowMessages = true,
    this.showEmail = true,
    this.showPhone = false,
    this.showActivity = true,
    this.appearInSearch = true,
  });

  final ProfileVisibility visibility;
  final bool allowMessages;
  final bool showEmail;
  final bool showPhone;
  final bool showActivity;
  final bool appearInSearch;

  PrivacySettings copyWith({
    ProfileVisibility? visibility,
    bool? allowMessages,
    bool? showEmail,
    bool? showPhone,
    bool? showActivity,
    bool? appearInSearch,
  }) {
    return PrivacySettings(
      visibility: visibility ?? this.visibility,
      allowMessages: allowMessages ?? this.allowMessages,
      showEmail: showEmail ?? this.showEmail,
      showPhone: showPhone ?? this.showPhone,
      showActivity: showActivity ?? this.showActivity,
      appearInSearch: appearInSearch ?? this.appearInSearch,
    );
  }
}

enum AppLanguage { tr, en, es, fr, ru, ar }

@immutable
class AppSettings {
  const AppSettings({
    this.notifications = true,
    this.jobAlerts = true,
    this.applicationUpdates = true,
    this.marketingEmails = false,
    this.language = AppLanguage.tr,
    this.biometricLock = false,
    this.soundEffects = true,
  });

  final bool notifications;
  final bool jobAlerts;
  final bool applicationUpdates;
  final bool marketingEmails;
  final AppLanguage language;
  final bool biometricLock;
  final bool soundEffects;

  AppSettings copyWith({
    bool? notifications,
    bool? jobAlerts,
    bool? applicationUpdates,
    bool? marketingEmails,
    AppLanguage? language,
    bool? biometricLock,
    bool? soundEffects,
  }) {
    return AppSettings(
      notifications: notifications ?? this.notifications,
      jobAlerts: jobAlerts ?? this.jobAlerts,
      applicationUpdates: applicationUpdates ?? this.applicationUpdates,
      marketingEmails: marketingEmails ?? this.marketingEmails,
      language: language ?? this.language,
      biometricLock: biometricLock ?? this.biometricLock,
      soundEffects: soundEffects ?? this.soundEffects,
    );
  }
}

@immutable
class UserProfile {
  const UserProfile({
    required this.name,
    required this.title,
    required this.location,
    required this.avatarLetter,
    this.avatarPath,
    required this.applications,
    required this.views,
    required this.saved,
    required this.cvs,
    required this.skills,
    required this.experiences,
    required this.privacy,
    required this.settings,
  });

  final String name;
  final String title;
  final String location;
  final String avatarLetter;

  /// Cihazdan seçilmiş profil fotoğrafının dosya yolu. `null` ise harf
  /// avatar kullanılır.
  final String? avatarPath;
  final int applications;
  final int views;
  final int saved;

  final List<Cv> cvs;
  final List<Skill> skills;
  final List<Experience> experiences;
  final PrivacySettings privacy;
  final AppSettings settings;

  UserProfile copyWith({
    String? name,
    String? title,
    String? location,
    String? avatarLetter,
    Object? avatarPath = _sentinel,
    int? applications,
    int? views,
    int? saved,
    List<Cv>? cvs,
    List<Skill>? skills,
    List<Experience>? experiences,
    PrivacySettings? privacy,
    AppSettings? settings,
  }) {
    return UserProfile(
      name: name ?? this.name,
      title: title ?? this.title,
      location: location ?? this.location,
      avatarLetter: avatarLetter ?? this.avatarLetter,
      avatarPath: avatarPath == _sentinel
          ? this.avatarPath
          : avatarPath as String?,
      applications: applications ?? this.applications,
      views: views ?? this.views,
      saved: saved ?? this.saved,
      cvs: cvs ?? this.cvs,
      skills: skills ?? this.skills,
      experiences: experiences ?? this.experiences,
      privacy: privacy ?? this.privacy,
      settings: settings ?? this.settings,
    );
  }
}
