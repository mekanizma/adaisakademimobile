import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../models/user_profile.dart';
import 'auth_session_provider.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  final ApiClient _api = ApiClient();

  @override
  UserProfile build() {
    Future.microtask(_hydrateFromApi);
    if (!kDebugMode) {
      return const UserProfile(
        name: '',
        title: '',
        location: '',
        avatarLetter: '?',
        applications: 0,
        views: 0,
        saved: 0,
        cvs: [],
        skills: [],
        experiences: [],
        privacy: PrivacySettings(),
        settings: AppSettings(),
      );
    }
    final now = DateTime.now();
    return UserProfile(
      name: 'Ahmet Yılmaz',
      title: 'Senior Product Designer',
      location: 'İstanbul, Türkiye',
      avatarLetter: 'A',
      applications: 24,
      views: 312,
      saved: 18,
      cvs: [
        Cv(
          id: 'cv-1',
          name: 'Ahmet_Yilmaz_CV_2026.pdf',
          sizeKb: 412,
          updatedAt: now.subtract(const Duration(days: 6)),
          isPrimary: true,
        ),
        Cv(
          id: 'cv-2',
          name: 'Senior_Designer_Portfolio.pdf',
          sizeKb: 1864,
          updatedAt: now.subtract(const Duration(days: 22)),
        ),
      ],
      skills: const [
        Skill(id: 's-1', name: 'Figma', level: 5),
        Skill(id: 's-2', name: 'Design Systems', level: 5),
        Skill(id: 's-3', name: 'User Research', level: 4),
        Skill(id: 's-4', name: 'Prototyping', level: 4),
        Skill(id: 's-5', name: 'Flutter', level: 3),
        Skill(id: 's-6', name: 'Motion Design', level: 3),
      ],
      experiences: const [
        Experience(
          id: 'e-1',
          company: 'Acme Tech',
          title: 'Senior Product Designer',
          startDate: 'Eyl 2023',
          description:
              'B2B SaaS ürünlerinin tasarım sistemini, mobil onboarding akışını ve admin panel deneyimini liderlik ettim.',
        ),
        Experience(
          id: 'e-2',
          company: 'Pixel Studio',
          title: 'Product Designer',
          startDate: 'Mar 2021',
          endDate: 'Ağu 2023',
          description:
              'Fintech ve e-ticaret ürünleri için kapsamlı kullanıcı araştırması, prototipleme ve UI tasarımı yaptım.',
        ),
        Experience(
          id: 'e-3',
          company: 'Startup Lab',
          title: 'UI/UX Designer',
          startDate: 'Tem 2019',
          endDate: 'Şub 2021',
          description:
              'Erken aşama girişimler için ürün tasarımı, marka kimliği ve mobil arayüz çalışmaları gerçekleştirdim.',
        ),
      ],
      privacy: const PrivacySettings(),
      settings: const AppSettings(),
    );
  }

  Future<void> _hydrateFromApi() async {
    final token = ref.read(authSessionProvider).accessToken;
    if (token == null || token.isEmpty) return;
    try {
      final res = await _api.post('/Workers/GetSelfSummary', bearerToken: token);
      final data = (res['data'] as Map?)?.cast<String, dynamic>();
      if (data == null) return;
      final meRes = await _api.post('/SystemUsers/Me', bearerToken: token);
      final meData = (meRes['data'] as Map?)?.cast<String, dynamic>() ?? const {};
      final firstName = meData['firstName']?.toString().trim() ?? '';
      final lastName = meData['lastName']?.toString().trim() ?? '';
      final name = '$firstName $lastName'.trim();
      final completionRaw = data['profileCompletionPercent'];
      final completion = completionRaw is num
          ? completionRaw.toInt()
          : int.tryParse('$completionRaw');
      final skills = (data['skillTags'] as List?)
          ?.map((e) => Skill(id: 'api-$e', name: '$e', level: 3))
          .toList();
      state = state.copyWith(
        name: name.isEmpty ? state.name : name,
        title: data['bio']?.toString() ?? state.title,
        applications: completion ?? state.applications,
        skills: (skills == null || skills.isEmpty) ? state.skills : skills,
      );
    } catch (_) {}
  }

  // ----- Genel bilgi -----

  void update({
    required String name,
    required String title,
    required String location,
  }) {
    final trimmedName = name.trim();
    final letter = trimmedName.isEmpty
        ? state.avatarLetter
        : trimmedName[0].toUpperCase();
    state = state.copyWith(
      name: trimmedName,
      title: title.trim(),
      location: location.trim(),
      avatarLetter: letter,
    );
  }

  // ----- Avatar -----

  void setAvatarPath(String path) {
    state = state.copyWith(avatarPath: path);
  }

  void clearAvatar() {
    state = state.copyWith(avatarPath: null);
  }

  // ----- CV -----

  void addCv({required String name, int sizeKb = 256}) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;
    final cv = Cv(
      id: 'cv-${DateTime.now().millisecondsSinceEpoch}',
      name: cleaned.endsWith('.pdf') ? cleaned : '$cleaned.pdf',
      sizeKb: sizeKb,
      updatedAt: DateTime.now(),
      isPrimary: state.cvs.isEmpty,
    );
    state = state.copyWith(cvs: [...state.cvs, cv]);
  }

  void removeCv(String id) {
    final list = state.cvs.where((cv) => cv.id != id).toList();
    final hasPrimary = list.any((cv) => cv.isPrimary);
    if (!hasPrimary && list.isNotEmpty) {
      list[0] = list[0].copyWith(isPrimary: true);
    }
    state = state.copyWith(cvs: list);
  }

  void renameCv(String id, String newName) {
    final cleaned = newName.trim();
    if (cleaned.isEmpty) return;
    state = state.copyWith(
      cvs: state.cvs
          .map(
            (cv) => cv.id == id
                ? cv.copyWith(
                    name: cleaned.endsWith('.pdf') ? cleaned : '$cleaned.pdf',
                    updatedAt: DateTime.now(),
                  )
                : cv,
          )
          .toList(),
    );
  }

  void setPrimaryCv(String id) {
    state = state.copyWith(
      cvs: state.cvs.map((cv) => cv.copyWith(isPrimary: cv.id == id)).toList(),
    );
  }

  // ----- Skill -----

  void addSkill({required String name, int level = 3}) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;
    final exists = state.skills.any(
      (s) => s.name.toLowerCase() == cleaned.toLowerCase(),
    );
    if (exists) return;
    state = state.copyWith(
      skills: [
        ...state.skills,
        Skill(
          id: 's-${DateTime.now().millisecondsSinceEpoch}',
          name: cleaned,
          level: level.clamp(1, 5),
        ),
      ],
    );
  }

  void removeSkill(String id) {
    state = state.copyWith(
      skills: state.skills.where((s) => s.id != id).toList(),
    );
  }

  void updateSkillLevel(String id, int level) {
    state = state.copyWith(
      skills: state.skills
          .map((s) => s.id == id ? s.copyWith(level: level.clamp(1, 5)) : s)
          .toList(),
    );
  }

  // ----- Experience -----

  void addExperience(Experience exp) {
    state = state.copyWith(experiences: [exp, ...state.experiences]);
  }

  void updateExperience(Experience exp) {
    state = state.copyWith(
      experiences: state.experiences
          .map((e) => e.id == exp.id ? exp : e)
          .toList(),
    );
  }

  void removeExperience(String id) {
    state = state.copyWith(
      experiences: state.experiences.where((e) => e.id != id).toList(),
    );
  }

  // ----- Privacy -----

  void updatePrivacy(PrivacySettings privacy) {
    state = state.copyWith(privacy: privacy);
  }

  // ----- Settings -----

  void updateSettings(AppSettings settings) {
    state = state.copyWith(settings: settings);
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);
