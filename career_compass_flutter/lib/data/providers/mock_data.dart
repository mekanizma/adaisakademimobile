import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../models/corporate.dart';
import '../models/job.dart';
import '../models/user_profile.dart';
import 'auth_session_provider.dart';
import 'profile_provider.dart';

const _zinc900 = Color(0xFF18181B);
const _indigo600 = Color(0xFF4F46E5);
const _orange500 = Color(0xFFF97316);
const _violet600 = Color(0xFF7C3AED);
const _rose500 = Color(0xFFF43F5E);
const _emerald600 = Color(0xFF059669);
const _amber500 = Color(0xFFF59E0B);
const _sky600 = Color(0xFF0284C7);

final _apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final categoriesProvider = Provider<List<JobCategory>>(
  (ref) => const [
    JobCategory(id: 'design', label: 'Tasarım', icon: '🎨', count: 1240),
    JobCategory(id: 'tech', label: 'Yazılım', icon: '💻', count: 3210),
    JobCategory(id: 'marketing', label: 'Pazarlama', icon: '📣', count: 890),
    JobCategory(id: 'finance', label: 'Finans', icon: '💼', count: 540),
    JobCategory(id: 'sales', label: 'Satış', icon: '📈', count: 1120),
    JobCategory(id: 'hr', label: 'İK', icon: '🤝', count: 320),
  ],
);

class JobsNotifier extends Notifier<List<Job>> {
  @override
  List<Job> build() {
    Future.microtask(_hydrateFromApi);
    return kDebugMode ? _seedJobs : const <Job>[];
  }

  Future<void> _hydrateFromApi() async {
    final token = ref.read(authSessionProvider).accessToken;
    if (token == null || token.isEmpty) return;
    try {
      final api = ref.read(_apiClientProvider);
      final res = await api.post('/JobPostings/ListOpen', bearerToken: token);
      final data = (res['data'] as List?)?.cast<dynamic>() ?? const [];
      if (data.isEmpty) return;
      state = data
          .whereType<Map>()
          .map((e) => _mapJobFromSummary(e.cast<String, dynamic>()))
          .toList();
    } catch (_) {}
  }
}

final jobsProvider = NotifierProvider<JobsNotifier, List<Job>>(
  JobsNotifier.new,
);

final hourlyRefreshProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  while (true) {
    final now = DateTime.now();
    final nextHour = DateTime(now.year, now.month, now.day, now.hour + 1);
    await Future<void>.delayed(nextHour.difference(now));
    if (!ref.mounted) break;
    yield DateTime.now();
  }
});

final analyzedForYouJobsProvider = Provider<List<Job>>((ref) {
  final jobs = ref.watch(jobsProvider);
  final profile = ref.watch(profileProvider);
  final tick = ref.watch(hourlyRefreshProvider).value ?? DateTime.now();
  if (jobs.isEmpty) return const <Job>[];

  final scored = jobs
      .map((j) => _ScoredJob(job: j, score: _jobScore(j, profile.skills)))
      .toList()
    ..sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.job.id.compareTo(b.job.id);
    });

  final targetCount = scored.length < 10 ? scored.length : 10;
  if (targetCount == 0) return const <Job>[];

  final hourKey = tick.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerHour;
  final start = hourKey % scored.length;
  final out = <Job>[];
  for (var i = 0; i < targetCount; i++) {
    out.add(scored[(start + i) % scored.length].job);
  }
  return out;
});

const _seedJobs = [
    Job(
      id: '1',
      title: 'Senior Product Designer',
      company: 'Notion',
      logo: 'N',
      logoBg: _zinc900,
      logoFg: Colors.white,
      location: 'İstanbul, Türkiye',
      type: 'Uzaktan',
      salary: '₺75K – ₺110K',
      tags: ['Figma', 'Design Systems', 'B2B SaaS'],
      postedAt: '2 saat önce',
      featured: true,
      description:
          "Notion'da kullanıcı deneyimini bir üst seviyeye taşıyacak deneyimli bir Product Designer arıyoruz. Ürün ekipleriyle yakın çalışacak, tasarım sistemini büyüteceksiniz.",
      responsibilities: [
        'Yeni ürün özelliklerini uçtan uca tasarlamak',
        'Tasarım sistemine katkı sağlamak',
        'Kullanıcı araştırmalarını yönlendirmek',
      ],
      requirements: [
        '5+ yıl ürün tasarım deneyimi',
        "Figma'da ileri seviye yetkinlik",
        'B2B SaaS ürünlerinde tecrübe',
      ],
      applicants: 124,
    ),
    Job(
      id: '2',
      title: 'Frontend Engineer (React)',
      company: 'Stripe',
      logo: 'S',
      logoBg: _indigo600,
      logoFg: Colors.white,
      location: 'Remote',
      type: 'Tam Zamanlı',
      salary: '\$90K – \$140K',
      tags: ['React', 'TypeScript', 'Next.js'],
      postedAt: '5 saat önce',
      featured: true,
      description:
          'Stripe Dashboard takımına performans ve erişilebilirliğe odaklı bir Frontend Engineer arıyoruz.',
      responsibilities: [
        'Dashboard arayüzlerini geliştirmek',
        'Erişilebilirlik standartlarını uygulamak',
        'Performansı sürekli optimize etmek',
      ],
      requirements: [
        '4+ yıl React deneyimi',
        'TypeScript hakimiyeti',
        'İyi seviye İngilizce',
      ],
      applicants: 312,
    ),
    Job(
      id: '3',
      title: 'Mobil Uygulama Geliştirici',
      company: 'Trendyol',
      logo: 'T',
      logoBg: _orange500,
      logoFg: Colors.white,
      location: 'İstanbul, Maslak',
      type: 'Tam Zamanlı',
      salary: '₺60K – ₺95K',
      tags: ['Flutter', 'Dart', 'Firebase'],
      postedAt: '1 gün önce',
      description:
          'Milyonlarca kullanıcının kullandığı mobil uygulamamızda yer alacak mühendisler arıyoruz.',
      responsibilities: [
        'Yeni özellik geliştirmek',
        'CI/CD süreçlerine katkı',
        'Code review',
      ],
      requirements: ['3+ yıl Flutter', 'App Store / Play Store yayınlama'],
      applicants: 87,
    ),
    Job(
      id: '4',
      title: 'Performance Marketing Lead',
      company: 'Getir',
      logo: 'G',
      logoBg: _violet600,
      logoFg: Colors.white,
      location: 'İstanbul',
      type: 'Tam Zamanlı',
      salary: '₺80K – ₺120K',
      tags: ['Meta Ads', 'Google Ads', 'Analytics'],
      postedAt: '2 gün önce',
      description:
          'Performans pazarlama stratejimizi yönetecek bir lider arıyoruz.',
      responsibilities: [
        'Kampanya stratejisi',
        'Bütçe yönetimi',
        'Ekip yönetimi',
      ],
      requirements: ['5+ yıl deneyim', 'Veri odaklı yaklaşım'],
      applicants: 56,
    ),
    Job(
      id: '5',
      title: 'Data Analyst',
      company: 'Hepsiburada',
      logo: 'H',
      logoBg: _rose500,
      logoFg: Colors.white,
      location: 'Uzaktan',
      type: 'Uzaktan',
      salary: '₺45K – ₺70K',
      tags: ['SQL', 'Python', 'Tableau'],
      postedAt: '3 gün önce',
      description: 'Ürün ekibine içgörü sağlayacak bir analist arıyoruz.',
      responsibilities: [
        "Dashboard'lar geliştirmek",
        'A/B testleri analiz etmek',
      ],
      requirements: ['SQL', 'Python (pandas)'],
      applicants: 201,
    ),
];

class ApplicationsNotifier extends Notifier<List<Application>> {
  @override
  List<Application> build() {
    Future.microtask(_hydrateFromApi);
    return kDebugMode ? _seedApplications : const <Application>[];
  }

  Future<void> _hydrateFromApi() async {
    final token = ref.read(authSessionProvider).accessToken;
    if (token == null || token.isEmpty) return;
    try {
      final api = ref.read(_apiClientProvider);
      final res = await api.post(
        '/JobApplications/MyApplications',
        bearerToken: token,
      );
      final data = (res['data'] as List?)?.cast<dynamic>() ?? const [];
      if (data.isEmpty) return;
      state = data.whereType<Map>().map((e) {
        final m = e.cast<String, dynamic>();
        return Application(
          id: m['applicationId'].toString(),
          jobId: m['jobPostingId'].toString(),
          status: _mapAppStatus(m['status']?.toString()),
          appliedAt: _humanizeDate(m['appliedAt']?.toString()),
          qrCode: 'APP-${m['applicationId']}',
        );
      }).toList();
    } catch (_) {}
  }

  static const _seedApplications = [
    Application(
      id: 'a1',
      jobId: '1',
      status: AppStatus.interview,
      appliedAt: '2 gün önce',
      qrCode: 'ADA-APP-a1-7Q3',
    ),
    Application(
      id: 'a2',
      jobId: '2',
      status: AppStatus.reviewed,
      appliedAt: '5 gün önce',
      qrCode: 'ADA-APP-a2-K4M',
    ),
    Application(
      id: 'a3',
      jobId: '4',
      status: AppStatus.pending,
      appliedAt: '1 hafta önce',
      qrCode: 'ADA-APP-a3-8FR',
    ),
    Application(
      id: 'a4',
      jobId: '5',
      status: AppStatus.rejected,
      appliedAt: '2 hafta önce',
      qrCode: 'ADA-APP-a4-X2Z',
    ),
  ];

  Application? byJobId(String jobId) {
    for (final a in state) {
      if (a.jobId == jobId) return a;
    }
    return null;
  }

  Application? byQrCode(String code) {
    for (final a in state) {
      if (a.qrCode == code) return a;
    }
    return null;
  }

  void add(String jobId) {
    if (byJobId(jobId) != null) return;
    final id = 'a${DateTime.now().millisecondsSinceEpoch}';
    final shortId = id.substring(id.length - 4);
    state = [
      Application(
        id: id,
        jobId: jobId,
        status: AppStatus.pending,
        appliedAt: 'az önce',
        qrCode: 'ADA-APP-$shortId-${_randSuffix()}',
      ),
      ...state,
    ];
  }

  void setStatus(String id, AppStatus status) {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(status: status) else a,
    ];
  }

  static String _randSuffix() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final ms = DateTime.now().microsecondsSinceEpoch;
    var v = ms;
    final out = StringBuffer();
    for (var i = 0; i < 3; i++) {
      out.write(chars[v % chars.length]);
      v ~/= chars.length;
    }
    return out.toString();
  }
}

final applicationsProvider =
    NotifierProvider<ApplicationsNotifier, List<Application>>(
      ApplicationsNotifier.new,
    );

class PostingsNotifier extends Notifier<List<Posting>> {
  @override
  List<Posting> build() {
    Future.microtask(_hydrateFromApi);
    return const <Posting>[];
  }

  Future<void> _hydrateFromApi() async {
    final session = ref.read(authSessionProvider);
    final token = session.accessToken;
    if (token == null || token.isEmpty || session.role != UserRole.employer) {
      return;
    }
    try {
      final api = ref.read(_apiClientProvider);
      final res = await api.post('/JobPostings/ListByEmployer', bearerToken: token);
      final data = (res['data'] as List?)?.cast<dynamic>() ?? const [];
      if (data.isEmpty) return;
      state = data
          .whereType<Map>()
          .map((e) => _mapPostingFromSummary(e.cast<String, dynamic>()))
          .toList();
    } catch (_) {}
  }

  // ignore: unused_field
  static const _seedPostings = [
    Posting(
      id: 'p1',
      title: 'Senior Product Designer',
      department: 'Design',
      location: 'İstanbul',
      type: 'Tam Zamanlı',
      status: PostingStatus.active,
      applicants: 124,
      views: 2840,
      newToday: 12,
      postedAt: '3 gün önce',
    ),
    Posting(
      id: 'p2',
      title: 'Frontend Engineer (React)',
      department: 'Engineering',
      location: 'Uzaktan',
      type: 'Tam Zamanlı',
      status: PostingStatus.active,
      applicants: 312,
      views: 5120,
      newToday: 28,
      postedAt: '1 hafta önce',
    ),
    Posting(
      id: 'p3',
      title: 'Performance Marketing Lead',
      department: 'Marketing',
      location: 'İstanbul',
      type: 'Tam Zamanlı',
      status: PostingStatus.paused,
      applicants: 56,
      views: 980,
      newToday: 0,
      postedAt: '2 hafta önce',
    ),
    Posting(
      id: 'p4',
      title: 'Mobil Geliştirici',
      department: 'Engineering',
      location: 'Ankara',
      type: 'Tam Zamanlı',
      status: PostingStatus.closed,
      applicants: 87,
      views: 1420,
      newToday: 0,
      postedAt: '1 ay önce',
    ),
  ];

  void setStatus(String id, PostingStatus s) {
    state = [
      for (final p in state)
        if (p.id == id) p.copyWith(status: s) else p,
    ];
  }

  void update(Posting p) {
    state = [
      for (final x in state)
        if (x.id == p.id) p else x,
    ];
  }

  void remove(String id) {
    state = state.where((p) => p.id != id).toList();
  }

  void duplicate(String id) {
    final source = state.where((p) => p.id == id).firstOrNull;
    if (source == null) return;
    final newId = 'p${DateTime.now().millisecondsSinceEpoch}';
    state = [
      source.copyWith(
        id: newId,
        title: '${source.title} (Kopya)',
        status: PostingStatus.paused,
        applicants: 0,
        views: 0,
        newToday: 0,
        postedAt: 'az önce',
      ),
      ...state,
    ];
  }
}

final postingsProvider = NotifierProvider<PostingsNotifier, List<Posting>>(
  PostingsNotifier.new,
);

class CandidatesNotifier extends Notifier<List<Candidate>> {
  @override
  List<Candidate> build() {
    Future.microtask(_hydrateFromApi);
    return const <Candidate>[];
  }

  Future<void> _hydrateFromApi() async {
    final session = ref.read(authSessionProvider);
    final token = session.accessToken;
    if (token == null || token.isEmpty || session.role != UserRole.employer) {
      return;
    }
    final postings = ref.read(postingsProvider);
    if (postings.isEmpty) return;

    final api = ref.read(_apiClientProvider);
    final list = <Candidate>[];
    for (final posting in postings) {
      try {
        final res = await api.post(
          '/JobApplications/List',
          bearerToken: token,
          body: {'jobPostingId': int.tryParse(posting.id) ?? posting.id},
        );
        final data = (res['data'] as List?)?.cast<dynamic>() ?? const [];
        for (final item in data.whereType<Map>()) {
          final m = item.cast<String, dynamic>();
          final appId = m['applicationId'].toString();
          final workerId = m['workerId']?.toString() ?? '?';
          list.add(
            Candidate(
              id: appId,
              name: 'Worker #$workerId',
              title: posting.title,
              avatar: 'W$workerId',
              bg: _indigo600,
              fg: Colors.white,
              postingId: posting.id,
              matchScore: 70,
              status: _mapCandStatus(m['status']?.toString()),
              appliedAt: _humanizeDate(m['appliedAt']?.toString()),
              location: 'N/A',
            ),
          );
        }
      } catch (_) {}
    }
    if (list.isNotEmpty) state = list;
  }

  // ignore: unused_field
  static const _seedCandidates = [
    Candidate(
      id: 'c1',
      name: 'Elif Demir',
      title: 'Senior Product Designer',
      avatar: 'ED',
      bg: _rose500,
      fg: Colors.white,
      postingId: 'p1',
      matchScore: 96,
      status: CandStatus.interview,
      appliedAt: '2s',
      location: 'İstanbul',
    ),
    Candidate(
      id: 'c2',
      name: 'Mert Aksoy',
      title: 'Product Designer',
      avatar: 'MA',
      bg: _indigo600,
      fg: Colors.white,
      postingId: 'p1',
      matchScore: 89,
      status: CandStatus.shortlist,
      appliedAt: '5s',
      location: 'Remote',
    ),
    Candidate(
      id: 'c3',
      name: 'Zeynep Kaya',
      title: 'Senior FE Engineer',
      avatar: 'ZK',
      bg: _emerald600,
      fg: Colors.white,
      postingId: 'p2',
      matchScore: 94,
      status: CandStatus.newC,
      appliedAt: '1g',
      location: 'İzmir',
    ),
    Candidate(
      id: 'c4',
      name: 'Burak Çetin',
      title: 'Frontend Developer',
      avatar: 'BÇ',
      bg: _amber500,
      fg: Colors.white,
      postingId: 'p2',
      matchScore: 78,
      status: CandStatus.newC,
      appliedAt: '1g',
      location: 'Ankara',
    ),
    Candidate(
      id: 'c5',
      name: 'Ayşe Şahin',
      title: 'UX Researcher',
      avatar: 'AŞ',
      bg: _violet600,
      fg: Colors.white,
      postingId: 'p1',
      matchScore: 71,
      status: CandStatus.rejected,
      appliedAt: '3g',
      location: 'İstanbul',
    ),
    Candidate(
      id: 'c6',
      name: 'Can Yıldız',
      title: 'Growth Marketer',
      avatar: 'CY',
      bg: _sky600,
      fg: Colors.white,
      postingId: 'p3',
      matchScore: 85,
      status: CandStatus.offer,
      appliedAt: '1h',
      location: 'İstanbul',
    ),
  ];

  void setStatus(String id, CandStatus s) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(status: s) else c,
    ];
  }

  void accept(String id) => setStatus(id, CandStatus.accepted);
  void reject(String id) => setStatus(id, CandStatus.rejected);
}

final candidatesProvider =
    NotifierProvider<CandidatesNotifier, List<Candidate>>(
      CandidatesNotifier.new,
    );

final weeklyStatsProvider = Provider<List<WeeklyStat>>(
  (ref) => const [
    WeeklyStat(day: 'Pzt', value: 12),
    WeeklyStat(day: 'Sal', value: 19),
    WeeklyStat(day: 'Çar', value: 14),
    WeeklyStat(day: 'Per', value: 28),
    WeeklyStat(day: 'Cum', value: 22),
    WeeklyStat(day: 'Cmt', value: 8),
    WeeklyStat(day: 'Paz', value: 5),
  ],
);

class _ScoredJob {
  const _ScoredJob({required this.job, required this.score});

  final Job job;
  final int score;
}

int _jobScore(Job job, List<Skill> skills) {
  if (skills.isEmpty) return 50;
  final skillNames = skills
      .map((s) => s.name.toLowerCase())
      .where((s) => s.isNotEmpty)
      .toList();
  if (skillNames.isEmpty) return 50;

  final title = job.title.toLowerCase();
  final tags = job.tags.map((t) => t.toLowerCase()).join(' ');
  final reqs = job.requirements.join(' ').toLowerCase();

  var score = 0;
  for (final sk in skillNames) {
    if (title.contains(sk)) score += 12;
    if (tags.contains(sk)) score += 10;
    if (reqs.contains(sk)) score += 8;
  }
  if (job.featured) score += 6;
  return score.clamp(0, 100);
}

Job _mapJobFromSummary(Map<String, dynamic> m) {
  final id = m['id'].toString();
  final wage = m['wageAmount']?.toString() ?? '-';
  final currency = m['wageCurrency']?.toString() ?? 'TRY';
  final start = m['shiftStartTime']?.toString() ?? '';
  final end = m['shiftEndTime']?.toString() ?? '';
  return Job(
    id: id,
    title: m['title']?.toString() ?? 'Pozisyon',
    company: 'Isveren #${m['employerId'] ?? '-'}',
    logo: 'I',
    logoBg: _zinc900,
    logoFg: Colors.white,
    location: 'Turkiye',
    type: '${_hhmm(start)}-${_hhmm(end)}',
    salary: '$currency $wage',
    tags: const ['Saha', 'Vardiya'],
    postedAt: _humanizeDate(m['shiftDate']?.toString()),
    featured: true,
    description: 'API uzerinden gelen ilan ozeti.',
    responsibilities: const ['Detay API alanina bagli'],
    requirements: const ['Detay API alanina bagli'],
    applicants: _toInt(m['headCount']),
  );
}

Posting _mapPostingFromSummary(Map<String, dynamic> m) {
  final statusRaw = (m['status']?.toString() ?? '').toLowerCase();
  final status = statusRaw == 'open' ? PostingStatus.active : PostingStatus.paused;
  return Posting(
    id: m['id'].toString(),
    title: m['title']?.toString() ?? 'Ilan',
    department: 'Genel',
    location: 'Turkiye',
    type:
        '${_hhmm(m['shiftStartTime']?.toString() ?? '')}-${_hhmm(m['shiftEndTime']?.toString() ?? '')}',
    status: status,
    applicants: _toInt(m['headCount']),
    views: 0,
    newToday: 0,
    postedAt: _humanizeDate(m['shiftDate']?.toString()),
  );
}

AppStatus _mapAppStatus(String? raw) {
  switch (raw) {
    case 'Accepted':
      return AppStatus.offer;
    case 'Rejected':
      return AppStatus.rejected;
    case 'Expired':
      return AppStatus.rejected;
    case 'Withdrawn':
      return AppStatus.reviewed;
    default:
      return AppStatus.pending;
  }
}

CandStatus _mapCandStatus(String? raw) {
  switch (raw) {
    case 'Accepted':
      return CandStatus.accepted;
    case 'Rejected':
      return CandStatus.rejected;
    default:
      return CandStatus.newC;
  }
}

int _toInt(Object? v) => int.tryParse(v?.toString() ?? '') ?? 0;

String _humanizeDate(String? raw) {
  if (raw == null || raw.isEmpty) return '-';
  final dt = DateTime.tryParse(raw);
  if (dt == null) return raw;
  final diff = DateTime.now().difference(dt);
  if (diff.inDays > 0) return '${diff.inDays} gun once';
  if (diff.inHours > 0) return '${diff.inHours} saat once';
  if (diff.inMinutes > 0) return '${diff.inMinutes} dk once';
  return 'az once';
}

String _hhmm(String value) {
  if (value.isEmpty) return value;
  final parts = value.split(':');
  if (parts.length < 2) return value;
  final h = parts[0].padLeft(2, '0');
  final m = parts[1].padLeft(2, '0');
  return '$h:$m';
}
