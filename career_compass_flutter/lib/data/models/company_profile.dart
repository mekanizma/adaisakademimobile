import 'package:flutter/foundation.dart';

@immutable
class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.isOwner = false,
  });

  final String id;
  final String name;
  final String role;
  final String email;
  final bool isOwner;

  String get avatarLetter =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  TeamMember copyWith({
    String? id,
    String? name,
    String? role,
    String? email,
    bool? isOwner,
  }) {
    return TeamMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      isOwner: isOwner ?? this.isOwner,
    );
  }
}

/// Faturalandırma döngüsü.
enum BillingPeriod { daily, monthly }

extension BillingPeriodX on BillingPeriod {
  String get label => switch (this) {
    BillingPeriod.daily => 'Günlük',
    BillingPeriod.monthly => 'Aylık',
  };

  String get unit => switch (this) {
    BillingPeriod.daily => 'gün',
    BillingPeriod.monthly => 'ay',
  };
}

/// Kabul edilen / işe alınan aday. Faturalandırma birimidir.
@immutable
class AcceptedCandidate {
  const AcceptedCandidate({
    required this.id,
    required this.name,
    required this.position,
    required this.acceptedAt,
    required this.fee,
  });

  final String id;
  final String name;
  final String position;
  final DateTime acceptedAt;

  /// Kabul anındaki aday başına ücret (TL).
  final int fee;

  AcceptedCandidate copyWith({
    String? id,
    String? name,
    String? position,
    DateTime? acceptedAt,
    int? fee,
  }) {
    return AcceptedCandidate(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      fee: fee ?? this.fee,
    );
  }
}

@immutable
class BillingInfo {
  const BillingInfo({
    required this.period,
    required this.feePerCandidate,
    required this.acceptedCandidates,
  });

  /// Aktif faturalandırma döngüsü.
  final BillingPeriod period;

  /// Aday başına alınan ücret (TL).
  final int feePerCandidate;

  /// Tüm kabul edilen adaylar (kronolojik).
  final List<AcceptedCandidate> acceptedCandidates;

  BillingInfo copyWith({
    BillingPeriod? period,
    int? feePerCandidate,
    List<AcceptedCandidate>? acceptedCandidates,
  }) {
    return BillingInfo(
      period: period ?? this.period,
      feePerCandidate: feePerCandidate ?? this.feePerCandidate,
      acceptedCandidates: acceptedCandidates ?? this.acceptedCandidates,
    );
  }
}

@immutable
class ActiveSession {
  const ActiveSession({
    required this.id,
    required this.device,
    required this.location,
    required this.lastActive,
    this.isCurrent = false,
  });

  final String id;
  final String device;
  final String location;
  final DateTime lastActive;
  final bool isCurrent;
}

@immutable
class SecuritySettings {
  const SecuritySettings({
    this.twoFactorEnabled = true,
    this.ssoEnabled = false,
    this.loginAlerts = true,
    this.passwordLastChanged,
    this.sessions = const [],
  });

  final bool twoFactorEnabled;
  final bool ssoEnabled;
  final bool loginAlerts;
  final DateTime? passwordLastChanged;
  final List<ActiveSession> sessions;

  SecuritySettings copyWith({
    bool? twoFactorEnabled,
    bool? ssoEnabled,
    bool? loginAlerts,
    DateTime? passwordLastChanged,
    List<ActiveSession>? sessions,
  }) {
    return SecuritySettings(
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      ssoEnabled: ssoEnabled ?? this.ssoEnabled,
      loginAlerts: loginAlerts ?? this.loginAlerts,
      passwordLastChanged: passwordLastChanged ?? this.passwordLastChanged,
      sessions: sessions ?? this.sessions,
    );
  }
}

enum CompanyAppLanguage { tr, en }

@immutable
class CompanyAppSettings {
  const CompanyAppSettings({
    this.language = CompanyAppLanguage.tr,
    this.newApplicationNotifs = true,
    this.candidateMessageNotifs = true,
    this.systemUpdates = true,
    this.weeklyReport = true,
    this.marketing = false,
  });

  final CompanyAppLanguage language;
  final bool newApplicationNotifs;
  final bool candidateMessageNotifs;
  final bool systemUpdates;
  final bool weeklyReport;
  final bool marketing;

  CompanyAppSettings copyWith({
    CompanyAppLanguage? language,
    bool? newApplicationNotifs,
    bool? candidateMessageNotifs,
    bool? systemUpdates,
    bool? weeklyReport,
    bool? marketing,
  }) {
    return CompanyAppSettings(
      language: language ?? this.language,
      newApplicationNotifs: newApplicationNotifs ?? this.newApplicationNotifs,
      candidateMessageNotifs:
          candidateMessageNotifs ?? this.candidateMessageNotifs,
      systemUpdates: systemUpdates ?? this.systemUpdates,
      weeklyReport: weeklyReport ?? this.weeklyReport,
      marketing: marketing ?? this.marketing,
    );
  }
}

const Object _sentinel = Object();

@immutable
class CompanyProfile {
  const CompanyProfile({
    required this.name,
    required this.industry,
    required this.employeeRange,
    required this.locations,
    required this.logoLetter,
    this.logoPath,
    required this.description,
    required this.website,
    required this.linkedin,
    required this.twitter,
    required this.foundedYear,
    required this.activeListings,
    required this.totalCandidates,
    required this.employeeCount,
    required this.team,
    required this.billing,
    required this.security,
    required this.settings,
  });

  final String name;
  final String industry;
  final String employeeRange;
  final String locations;
  final String logoLetter;
  final String? logoPath;

  final String description;
  final String website;
  final String linkedin;
  final String twitter;
  final int foundedYear;

  final int activeListings;
  final String totalCandidates;
  final int employeeCount;

  final List<TeamMember> team;
  final BillingInfo billing;
  final SecuritySettings security;
  final CompanyAppSettings settings;

  CompanyProfile copyWith({
    String? name,
    String? industry,
    String? employeeRange,
    String? locations,
    String? logoLetter,
    Object? logoPath = _sentinel,
    String? description,
    String? website,
    String? linkedin,
    String? twitter,
    int? foundedYear,
    int? activeListings,
    String? totalCandidates,
    int? employeeCount,
    List<TeamMember>? team,
    BillingInfo? billing,
    SecuritySettings? security,
    CompanyAppSettings? settings,
  }) {
    return CompanyProfile(
      name: name ?? this.name,
      industry: industry ?? this.industry,
      employeeRange: employeeRange ?? this.employeeRange,
      locations: locations ?? this.locations,
      logoLetter: logoLetter ?? this.logoLetter,
      logoPath: logoPath == _sentinel ? this.logoPath : logoPath as String?,
      description: description ?? this.description,
      website: website ?? this.website,
      linkedin: linkedin ?? this.linkedin,
      twitter: twitter ?? this.twitter,
      foundedYear: foundedYear ?? this.foundedYear,
      activeListings: activeListings ?? this.activeListings,
      totalCandidates: totalCandidates ?? this.totalCandidates,
      employeeCount: employeeCount ?? this.employeeCount,
      team: team ?? this.team,
      billing: billing ?? this.billing,
      security: security ?? this.security,
      settings: settings ?? this.settings,
    );
  }
}
