import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../models/company_profile.dart';
import 'auth_session_provider.dart';

class CompanyProfileNotifier extends Notifier<CompanyProfile> {
  final ApiClient _api = ApiClient();

  @override
  CompanyProfile build() {
    ref.listen<AuthSession>(authSessionProvider, (prev, next) {
      final prevToken = prev?.accessToken ?? '';
      final nextToken = next.accessToken ?? '';
      final changed = prevToken != nextToken || prev?.role != next.role;
      if (!changed) return;
      state = _emptyCompanyProfile();
      Future.microtask(_hydrateFromApi);
    });
    Future.microtask(_hydrateFromApi);
    return _emptyCompanyProfile();
  }

  Future<void> _hydrateFromApi() async {
    final session = ref.read(authSessionProvider);
    final token = session.accessToken;
    if (token == null || token.isEmpty || session.role != UserRole.employer) {
      return;
    }
    try {
      final meRes = await _api.post('/SystemUsers/Me', bearerToken: token);
      final meData = (meRes['data'] as Map?)?.cast<String, dynamic>() ?? const {};
      final meFirstName = meData['firstName']?.toString().trim() ?? '';
      final meLastName = meData['lastName']?.toString().trim() ?? '';
      final meFullName = '$meFirstName $meLastName'.trim();
      final employerIdRaw = meData['employerId'];
      if (employerIdRaw == null) return;

      final employerId = int.tryParse('$employerIdRaw') ?? employerIdRaw;
      final detailRes = await _api.post(
        '/Employers/GetDetail',
        bearerToken: token,
        body: {'employerId': employerId},
      );
      final data = (detailRes['data'] as Map?)?.cast<String, dynamic>();
      if (data == null || data.isEmpty) return;

      final name = data['name']?.toString().trim();
      final resolvedName = meFullName.isNotEmpty
          ? meFullName
          : ((name == null || name.isEmpty) ? state.name : name);
      final contact = (data['contact'] as Map?)?.cast<String, dynamic>() ?? const {};
      final socialLinks = (data['socialLinks'] as List?) ?? const [];
      final locations = _mapLocations(data['locations']);
      final supervisors = _mapSupervisors(data['supervisors']);
      final website = data['website']?.toString().trim() ??
          contact['website']?.toString().trim() ??
          _socialUrl(socialLinks, 'website');
      final linkedin = data['linkedinUrl']?.toString().trim() ??
          data['linkedin']?.toString().trim() ??
          _socialUrl(socialLinks, 'linkedin');
      final twitter = data['twitter']?.toString().trim() ??
          _socialUrl(socialLinks, 'twitter') ??
          _socialUrl(socialLinks, 'x');
      final foundedYear = int.tryParse('${data['foundedYear'] ?? ''}');
      final industry = data['industry']?.toString().trim();
      final description = data['description']?.toString().trim();
      final employeeCount = int.tryParse('${data['employeeCount'] ?? data['headCount'] ?? ''}');

      state = state.copyWith(
        locations: locations.isEmpty ? state.locations : locations,
        team: supervisors.isEmpty ? state.team : supervisors,
        employeeRange: _employeeRangeFromCount(employeeCount ?? state.employeeCount),
        website: (website == null || website.isEmpty) ? state.website : website,
        linkedin: (linkedin == null || linkedin.isEmpty) ? state.linkedin : linkedin,
        twitter: (twitter == null || twitter.isEmpty) ? state.twitter : twitter,
        foundedYear: foundedYear ?? state.foundedYear,
        industry: (industry == null || industry.isEmpty) ? state.industry : industry,
        description:
            (description == null || description.isEmpty) ? state.description : description,
        employeeCount: employeeCount ?? state.employeeCount,
        name: resolvedName.isEmpty ? state.name : resolvedName,
        logoLetter: resolvedName.isEmpty ? state.logoLetter : resolvedName[0].toUpperCase(),
      );
    } catch (_) {
      // API fail olursa mevcut state korunur.
    }
  }

  // ----- Profil -----

  void update({
    required String name,
    required String industry,
    required String employeeRange,
    required String locations,
  }) {
    final trimmedName = name.trim();
    state = state.copyWith(
      name: trimmedName,
      industry: industry.trim(),
      employeeRange: employeeRange.trim(),
      locations: locations.trim(),
      logoLetter: trimmedName.isEmpty
          ? state.logoLetter
          : trimmedName[0].toUpperCase(),
    );
  }

  void setLogoPath(String path) => state = state.copyWith(logoPath: path);
  void clearLogo() => state = state.copyWith(logoPath: null);

  void updatePublicPage({
    required String description,
    required String website,
    required String linkedin,
    required String twitter,
  }) {
    state = state.copyWith(
      description: description.trim(),
      website: website.trim(),
      linkedin: linkedin.trim(),
      twitter: twitter.trim(),
    );
  }

  // ----- Ekip -----

  void addTeamMember(TeamMember m) {
    state = state.copyWith(team: [...state.team, m]);
  }

  void updateTeamMember(TeamMember m) {
    state = state.copyWith(
      team: state.team.map((t) => t.id == m.id ? m : t).toList(),
    );
  }

  void removeTeamMember(String id) {
    state = state.copyWith(team: state.team.where((t) => t.id != id).toList());
  }

  // ----- Faturalandırma -----

  void setBillingPeriod(BillingPeriod p) {
    state = state.copyWith(billing: state.billing.copyWith(period: p));
  }

  void setFeePerCandidate(int fee) {
    if (fee < 0) return;
    state = state.copyWith(
      billing: state.billing.copyWith(feePerCandidate: fee),
    );
  }

  void addAcceptedCandidate(AcceptedCandidate c) {
    state = state.copyWith(
      billing: state.billing.copyWith(
        acceptedCandidates: [c, ...state.billing.acceptedCandidates],
      ),
    );
  }

  void removeAcceptedCandidate(String id) {
    state = state.copyWith(
      billing: state.billing.copyWith(
        acceptedCandidates: state.billing.acceptedCandidates
            .where((c) => c.id != id)
            .toList(),
      ),
    );
  }

  // ----- Güvenlik -----

  void updateSecurity(SecuritySettings s) {
    state = state.copyWith(security: s);
  }

  void revokeSession(String id) {
    final list = state.security.sessions.where((s) => s.id != id).toList();
    state = state.copyWith(security: state.security.copyWith(sessions: list));
  }

  void markPasswordChanged() {
    state = state.copyWith(
      security: state.security.copyWith(passwordLastChanged: DateTime.now()),
    );
  }

  // ----- Ayarlar -----

  void updateSettings(CompanyAppSettings s) {
    state = state.copyWith(settings: s);
  }
}

String _mapLocations(Object? raw) {
  if (raw is! List) return '';
  final list = raw
      .whereType<Map>()
      .map((e) => e.cast<String, dynamic>())
      .map((m) {
        final city = m['city']?.toString().trim();
        final line = m['addressLine1']?.toString().trim();
        if (city != null && city.isNotEmpty) return city;
        if (line != null && line.isNotEmpty) return line;
        return '';
      })
      .where((x) => x.isNotEmpty)
      .toList();
  return list.join(' · ');
}

List<TeamMember> _mapSupervisors(Object? raw) {
  if (raw is! List) return const <TeamMember>[];
  return raw
      .whereType<Map>()
      .map((e) => e.cast<String, dynamic>())
      .map((m) {
        final id = (m['id'] ?? m['systemUserId'] ?? '').toString();
        final user = (m['systemUser'] as Map?)?.cast<String, dynamic>() ?? const {};
        final firstName = m['firstName']?.toString().trim() ??
            user['firstName']?.toString().trim() ??
            '';
        final lastName = m['lastName']?.toString().trim() ??
            user['lastName']?.toString().trim() ??
            '';
        final fullName = '$firstName $lastName'.trim();
        final name = fullName.isEmpty ? 'Supervisor' : fullName;
        return TeamMember(
          id: id.isEmpty ? 'sup-${name.hashCode}' : id,
          name: name,
          role: m['role']?.toString().trim().isNotEmpty == true
              ? m['role']!.toString().trim()
              : 'Supervisor',
          email: m['email']?.toString().trim() ??
              user['email']?.toString().trim() ??
              '-',
          isOwner: m['isOwner'] == true,
        );
      })
      .toList();
}

String? _socialUrl(List raw, String platform) {
  for (final item in raw.whereType<Map>()) {
    final map = item.cast<String, dynamic>();
    final p = map['platform']?.toString().toLowerCase().trim();
    if (p == platform) {
      final url = map['url']?.toString().trim();
      if (url != null && url.isNotEmpty) return url;
    }
  }
  return null;
}

String _employeeRangeFromCount(int count) {
  if (count <= 0) return '';
  if (count <= 10) return '1-10';
  if (count <= 50) return '11-50';
  if (count <= 250) return '51-250';
  if (count <= 1000) return '251-1000';
  return '1000+';
}

CompanyProfile _emptyCompanyProfile() {
  final now = DateTime.now();
  return CompanyProfile(
    name: '',
    industry: '',
    employeeRange: '',
    locations: '',
    logoLetter: '?',
    description: '',
    website: '',
    linkedin: '',
    twitter: '',
    foundedYear: now.year,
    activeListings: 0,
    totalCandidates: '0',
    employeeCount: 0,
    team: const [],
    billing: const BillingInfo(
      period: BillingPeriod.monthly,
      feePerCandidate: 0,
      acceptedCandidates: [],
    ),
    security: const SecuritySettings(),
    settings: const CompanyAppSettings(),
  );
}

final companyProfileProvider =
    NotifierProvider<CompanyProfileNotifier, CompanyProfile>(
      CompanyProfileNotifier.new,
    );
