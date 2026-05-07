import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import '../data/models/user_profile.dart';

/// Uygulama genelinde 6 dilde UI etiketlerini (mock veriler hariç) sağlayan
/// hafif yerelleştirme katmanı.
class AppStrings {
  AppStrings(this.locale);

  final Locale locale;

  static AppStrings of(BuildContext context) {
    final s = Localizations.of<AppStrings>(context, AppStrings);
    return s ?? AppStrings(const Locale('tr'));
  }

  static const supportedLocales = <Locale>[
    Locale('tr'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ru'),
    Locale('ar'),
  ];

  static const Map<String, Map<String, String>> _data = {
    'tr': _tr,
    'en': _en,
    'es': _es,
    'fr': _fr,
    'ru': _ru,
    'ar': _ar,
  };

  String _t(String key) {
    final byLang = _data[locale.languageCode] ?? _tr;
    return byLang[key] ?? _tr[key] ?? key;
  }

  // Nav
  String get navHome => _t('nav.home');
  String get navJobs => _t('nav.jobs');
  String get navApplications => _t('nav.applications');
  String get navCheckIn => _t('nav.checkin');
  String get navProfile => _t('nav.profile');
  String get navPanel => _t('nav.panel');
  String get navPostings => _t('nav.postings');
  String get navCandidates => _t('nav.candidates');
  String get navOperations => _t('nav.operations');
  String get navCompany => _t('nav.company');

  // Common
  String get all => _t('common.all');
  String get cancel => _t('common.cancel');
  String get save => _t('common.save');
  String get apply => _t('common.apply');
  String get close => _t('common.close');
  String get clear => _t('common.clear');
  String get search => _t('common.search');
  String get back => _t('common.back');
  String get retry => _t('common.retry');
  String get yes => _t('common.yes');
  String get no => _t('common.no');

  // Home
  String get welcomePrefix => _t('home.welcome');
  String get homeSearchHint => _t('home.search.hint');
  String get homeCvHelperTitle => _t('home.cv.title');
  String get homeCvHelperCta => _t('home.cv.cta');
  String get homeSectionCategories => _t('home.section.categories');
  String get homeSectionFeatured => _t('home.section.featured');
  String get homeSectionForYou => _t('home.section.for_you');
  String get homeJobsCount => _t('home.jobs.count');

  // Jobs / Search
  String get jobsTitle => _t('jobs.title');
  String get jobsSubtitle => _t('jobs.subtitle');
  String get searchPlaceholder => _t('jobs.search.placeholder');
  String get filtersTitle => _t('filters.title');
  String get filtersSubtitle => _t('filters.subtitle');
  String get filtersWorkType => _t('filters.work_type');
  String get filtersLocation => _t('filters.location');
  String get filtersTags => _t('filters.tags');
  String get filtersFeaturedOnly => _t('filters.featured_only');
  String get filtersClear => _t('filters.clear');
  String get filtersApply => _t('filters.apply');
  String get jobTypeFullTime => _t('job.type.fulltime');
  String get jobTypePartTime => _t('job.type.parttime');
  String get jobTypeRemote => _t('job.type.remote');
  String get jobTypeIntern => _t('job.type.intern');
  String get jobTypeContract => _t('job.type.contract');
  String get noResults => _t('search.empty.title');
  String get noResultsHint => _t('search.empty.hint');
  String resultsCount(int n) => _t('search.results').replaceAll('{n}', '$n');

  // Job detail
  String get jobApplyCta => _t('job.apply');
  String get jobAppliedPending => _t('job.applied.pending');
  String get jobAppliedReviewed => _t('job.applied.reviewed');
  String get jobAppliedInterview => _t('job.applied.interview');
  String get jobAppliedOffer => _t('job.applied.offer');
  String get jobAppliedRejected => _t('job.applied.rejected');
  String get jobApplyToast => _t('job.apply.toast');
  String get jobSalaryRange => _t('job.salary');
  String get jobNotFound => _t('job.not_found');
  String get jobNotFoundCta => _t('job.not_found.cta');
  String get jobTabAbout => _t('job.tab.about');
  String get jobTabCompany => _t('job.tab.company');
  String get jobAbout => _t('job.about');
  String get jobResponsibilities => _t('job.responsibilities');
  String get jobRequirements => _t('job.requirements');
  String get jobSkills => _t('job.skills');
  String get jobApplicantsSuffix => _t('job.applicants.suffix');

  // Applications
  String get applicationsTitle => _t('applications.title');
  String get applicationsSubtitle => _t('applications.subtitle');
  String get applicationsTabActive => _t('applications.tab.active');
  String get applicationsTabSaved => _t('applications.tab.saved');
  String get applicationsTabArchived => _t('applications.tab.archived');
  String get applicationsEmptySaved => _t('applications.empty.saved');
  String get applicationsEmptyArchived => _t('applications.empty.archived');
  String get applicationsEmptyHint => _t('applications.empty.hint');
  String get applicationsShowQr => _t('applications.show_qr');

  // Status labels
  String get statusPending => _t('status.pending');
  String get statusReviewed => _t('status.reviewed');
  String get statusInterview => _t('status.interview');
  String get statusOffer => _t('status.offer');
  String get statusRejected => _t('status.rejected');

  // Notifications
  String get notificationsTitle => _t('notifications.title');
  String get notificationsSubtitle => _t('notifications.subtitle');
  String get notificationsMarkAllRead => _t('notifications.mark_all_read');
  String get notificationsEmpty => _t('notifications.empty');

  // Check-in
  String get checkinTitle => _t('checkin.title');
  String get checkinSubtitle => _t('checkin.subtitle');
  String get checkinScanCta => _t('checkin.scan.cta');
  String get checkinScanHint => _t('checkin.scan.hint');
  String get checkinNoCamera => _t('checkin.no_camera');
  String get checkinUnknownCode => _t('checkin.unknown_code');
  String get checkinHistory => _t('checkin.history');
  String get checkinToday => _t('checkin.today');
  String get checkinNoHistory => _t('checkin.no_history');
  String get checkinIn => _t('checkin.in');
  String get checkinOut => _t('checkin.out');
  String get checkinTorch => _t('checkin.torch');
  String get checkinCloseScanner => _t('checkin.close');
  String checkinSuccess(String name, bool isIn) => (_t(
    isIn ? 'checkin.success.in' : 'checkin.success.out',
  )).replaceAll('{name}', name);

  // Application QR
  String get qrTitle => _t('qr.title');
  String get qrSubtitle => _t('qr.subtitle');
  String get qrFooter => _t('qr.footer');

  // Settings
  String get settingsTitle => _t('settings.title');
  String get settingsSubtitle => _t('settings.subtitle');
  String get settingsAppearance => _t('settings.appearance');
  String get settingsLanguage => _t('settings.language');
  String get settingsNotifications => _t('settings.notifications');
  String get settingsApp => _t('settings.app');
  String get settingsLegal => _t('settings.legal');
  String get themeSystem => _t('theme.system');
  String get themeLight => _t('theme.light');
  String get themeDark => _t('theme.dark');
  String get langTr => 'Türkçe';
  String get langEn => 'English';
  String get langEs => 'Español';
  String get langFr => 'Français';
  String get langRu => 'Русский';
  String get langAr => 'العربية';

  // ----- Corporate -----

  // Dashboard
  String get dashTitle => _t('dash.title');
  String get dashGreeting => _t('dash.greeting');
  String get dashSubtitle => _t('dash.subtitle');
  String get dashKpiApplicants => _t('dash.kpi.applicants');
  String get dashKpiViews => _t('dash.kpi.views');
  String get dashKpiActive => _t('dash.kpi.active');
  String get dashWeeklyTitle => _t('dash.weekly.title');
  String get dashWeeklyRange => _t('dash.weekly.range');
  String get dashDetail => _t('dash.detail');
  String get dashQuick => _t('dash.quick');
  String get dashQuickNew => _t('dash.quick.new');
  String get dashQuickNewDesc => _t('dash.quick.new.desc');
  String get dashQuickCandidates => _t('dash.quick.candidates');
  String get dashQuickCandidatesDesc => _t('dash.quick.candidates.desc');
  String get dashRecentCandidates => _t('dash.recent.candidates');
  String get dashActivePostings => _t('dash.active.postings');
  String get dashViewsSuffix => _t('dash.views.suffix');
  String dashNewSuffix(int n) => _t('dash.new.suffix').replaceAll('{n}', '$n');

  // Postings
  String get postingsTitle => _t('postings.title');
  String get postingsSubtitle => _t('postings.subtitle');
  String get postingsSearchHint => _t('postings.search.placeholder');
  String get postingsTabActive => _t('postings.tab.active');
  String get postingsTabPaused => _t('postings.tab.paused');
  String get postingsTabClosed => _t('postings.tab.closed');
  String get postingsEmptyTitle => _t('postings.empty.title');
  String get postingsEmptyHint => _t('postings.empty.hint');
  String get postingsMiniApplicants => _t('postings.mini.applicants');
  String get postingsMiniViews => _t('postings.mini.views');
  String get postingsMiniToday => _t('postings.mini.today');
  String get postingsViewCandidates => _t('postings.view_candidates');

  // Candidates
  String get candsTitle => _t('cands.title');
  String candsSubtitle(int total, int newCount) => _t(
    'cands.subtitle',
  ).replaceAll('{total}', '$total').replaceAll('{new}', '$newCount');
  String get candsSearchHint => _t('cands.search.placeholder');
  String get candsTabAll => _t('cands.tab.all');
  String get candsTabNew => _t('cands.tab.new');
  String get candsTabShortlist => _t('cands.tab.shortlist');
  String get candsTabAccepted => _t('cands.tab.accepted');
  String get candsTabRejected => _t('cands.tab.rejected');
  String get candsEmptyTitle => _t('cands.empty.title');
  String get candsEmptyHint => _t('cands.empty.hint');

  // Company
  String get companyEditProfile => _t('company.edit_profile');
  String get companyStatsActive => _t('company.stats.active');
  String get companyStatsTotal => _t('company.stats.total');
  String get companyStatsEmployees => _t('company.stats.employees');
  String get companyMenuTeam => _t('company.menu.team');
  String companyMenuTeamDesc(int n) =>
      _t('company.menu.team.desc').replaceAll('{n}', '$n');
  String get companyMenuBilling => _t('company.menu.billing');
  String companyMenuBillingDesc(int n, String period) => _t(
    'company.menu.billing.desc',
  ).replaceAll('{n}', '$n').replaceAll('{period}', period);
  String get companyMenuReports => _t('company.menu.reports');
  String companyMenuReportsDesc(int n, int active) => _t(
    'company.menu.reports.desc',
  ).replaceAll('{n}', '$n').replaceAll('{active}', '$active');

  // Reports
  String get reportsTitle => _t('reports.title');
  String get reportsSubtitle => _t('reports.subtitle');
  String get reportsSummaryTotal => _t('reports.summary.total');
  String get reportsSummaryActive => _t('reports.summary.active');
  String get reportsSummaryToday => _t('reports.summary.today');
  String get reportsTabAll => _t('reports.tab.all');
  String get reportsTabIn => _t('reports.tab.in');
  String get reportsTabOut => _t('reports.tab.out');
  String get reportsTabActive => _t('reports.tab.active');
  String get reportsEmpty => _t('reports.empty');
  String get reportsEmptyHint => _t('reports.empty.hint');
  String get reportsRowIn => _t('reports.row.in');
  String get reportsRowOut => _t('reports.row.out');
  String get reportsRowInActive => _t('reports.row.in_active');
  String get reportsRowUnknownApp => _t('reports.row.unknown_app');
  String get companyPeriodMonthly => _t('company.period.monthly');
  String get companyPeriodDaily => _t('company.period.daily');
  String get companyMenuPage => _t('company.menu.page');
  String get companyMenuPageDesc => _t('company.menu.page.desc');
  String get companyMenuSecurity => _t('company.menu.security');
  String get companyMenuSecurityOn => _t('company.menu.security.on');
  String get companyMenuSecurityOff => _t('company.menu.security.off');
  String get companyMenuSettings => _t('company.menu.settings');
  String get companyMenuSettingsDesc => _t('company.menu.settings.desc');
  String get companyLogout => _t('company.logout');

  // Posting detail
  String postingCandidates(int n) =>
      _t('posting.candidates').replaceAll('{n}', '$n');
  String get postingEmpty => _t('posting.empty');
  String get postingApplicants => _t('posting.applicants');
  String get postingViews => _t('posting.views');
  String get postingToday => _t('posting.today');
  String get postingEdit => _t('posting.edit');
  String get postingManage => _t('posting.manage');

  // Operations
  String get opsTitle => _t('ops.title');
  String get opsSubtitle => _t('ops.subtitle');
  String get opsTabQr => _t('ops.tab.qr');
  String get opsTabCandidates => _t('ops.tab.candidates');
  String get opsPostingLabel => _t('ops.posting.label');
  String get opsPostingEmpty => _t('ops.posting.empty');
  String get opsShiftLabel => _t('ops.shift.label');
  String get opsShiftActive => _t('ops.shift.active');
  String get opsShiftEmpty => _t('ops.shift.empty');
  String get opsQrRefresh => _t('ops.qr.refresh');
  String get opsQrFullscreen => _t('ops.qr.fullscreen');
  String get opsQrFooter => _t('ops.qr.footer');
  String get opsQrSelectFirst => _t('ops.qr.select_first');

  // Kurumsal hızlı aksiyonlar (mock / pano)
  String get corpClipboardSummary => _t('corp.clipboard.summary');
  String get corpInboxTitle => _t('corp.inbox.title');
  String get corpInboxMock1 => _t('corp.inbox.mock1');
  String get corpInboxMock2 => _t('corp.inbox.mock2');
  String get corpSortTitle => _t('corp.sort.title');
  String get corpSortMatch => _t('corp.sort.match');
  String get corpSortName => _t('corp.sort.name');
  String get corpWeeklyDetailTitle => _t('corp.weekly.detail');
  String corpWeeklyLine(String day, int value) =>
      _t('corp.weekly.line').replaceAll('{d}', day).replaceAll('{v}', '$value');
  String get corpContactMail => _t('corp.contact.mail');
  String get corpContactPhone => _t('corp.contact.phone');
  String get corpContactCal => _t('corp.contact.cal');
  String get corpCvDownloaded => _t('corp.cv.downloaded');
  String get corpPostingMenuTitle => _t('corp.posting.menu');
  String get corpPostingMenuEdit => _t('corp.posting.menu.edit');
  String get corpPostingMenuManage => _t('corp.posting.menu.manage');
  String get corpPostingMenuShare => _t('corp.posting.menu.share');
  String get corpPostingMenuCandidates => _t('corp.posting.menu.candidates');
  String get corpPreviewTitle => _t('corp.preview.title');
  String get candNotFound => _t('cand.not_found');

  // Candidate / posting status
  String get statusCandNew => _t('status.cand.new');
  String get statusCandShortlist => _t('status.cand.shortlist');
  String get statusCandInterview => _t('status.cand.interview');
  String get statusCandAccepted => _t('status.cand.accepted');
  String get statusCandRejected => _t('status.cand.rejected');
  String get statusPostingActive => _t('status.posting.active');
  String get statusPostingPaused => _t('status.posting.paused');
  String get statusPostingClosed => _t('status.posting.closed');

  // Errors / generic
  String get errorTitle => _t('error.title');

  // Maps for AppLanguage <-> Locale
  static AppLanguage languageFromLocale(Locale l) {
    switch (l.languageCode) {
      case 'en':
        return AppLanguage.en;
      case 'es':
        return AppLanguage.es;
      case 'fr':
        return AppLanguage.fr;
      case 'ru':
        return AppLanguage.ru;
      case 'ar':
        return AppLanguage.ar;
      case 'tr':
      default:
        return AppLanguage.tr;
    }
  }

  static Locale localeFromLanguage(AppLanguage l) {
    switch (l) {
      case AppLanguage.en:
        return const Locale('en');
      case AppLanguage.es:
        return const Locale('es');
      case AppLanguage.fr:
        return const Locale('fr');
      case AppLanguage.ru:
        return const Locale('ru');
      case AppLanguage.ar:
        return const Locale('ar');
      case AppLanguage.tr:
        return const Locale('tr');
    }
  }
}

class AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => AppStrings.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );

  @override
  Future<AppStrings> load(Locale locale) async => AppStrings(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}

// ---------------- Translations ----------------

const Map<String, String> _tr = {
  'nav.home': 'Ana Sayfa',
  'nav.jobs': 'İş İlanları',
  'nav.applications': 'Başvurular',
  'nav.checkin': 'Check-in/out',
  'nav.profile': 'Profil',
  'nav.panel': 'Panel',
  'nav.postings': 'İlanlar',
  'nav.candidates': 'Adaylar',
  'nav.operations': 'Operasyon',
  'nav.company': 'Şirket',

  'common.all': 'Tümü',
  'common.cancel': 'Vazgeç',
  'common.save': 'Kaydet',
  'common.apply': 'Uygula',
  'common.close': 'Kapat',
  'common.clear': 'Temizle',
  'common.search': 'Ara',
  'common.back': 'Geri',
  'common.retry': 'Tekrar dene',
  'common.yes': 'Evet',
  'common.no': 'Hayır',

  'home.welcome': 'Hoş geldin,',
  'home.search.hint': 'İş, şirket veya yetenek ara...',
  'home.cv.title': "CV'ni geliştir, %3x daha fazla mülakat al",
  'home.cv.cta': 'CV Doktoru',
  'home.section.categories': 'Kategoriler',
  'home.section.featured': 'Öne Çıkanlar',
  'home.section.for_you': 'Senin için',
  'home.jobs.count': 'ilan',

  'jobs.title': 'İş İlanları',
  'jobs.subtitle': 'Sana uygun pozisyonları keşfet',
  'jobs.search.placeholder': 'Pozisyon, şirket, yetenek...',
  'filters.title': 'Filtreler',
  'filters.subtitle': 'Aramanı daraltmak için filtre seç',
  'filters.work_type': 'ÇALIŞMA TİPİ',
  'filters.location': 'LOKASYON',
  'filters.tags': 'YETENEKLER',
  'filters.featured_only': 'Sadece öne çıkanlar',
  'filters.clear': 'Filtreleri Temizle',
  'filters.apply': 'Filtreleri Uygula',
  'job.type.fulltime': 'Tam Zamanlı',
  'job.type.parttime': 'Yarı Zamanlı',
  'job.type.remote': 'Uzaktan',
  'job.type.intern': 'Stajyer',
  'job.type.contract': 'Sözleşmeli',
  'search.empty.title': 'Sonuç bulunamadı',
  'search.empty.hint': 'Filtreleri değiştirip tekrar dene',
  'search.results': '{n} sonuç bulundu',

  'job.apply': 'Hemen Başvur',
  'job.applied.pending': 'Değerlendiriliyor',
  'job.applied.reviewed': 'İnceleniyor',
  'job.applied.interview': 'Mülakat aşamasında',
  'job.applied.offer': 'Kabul Edildi',
  'job.applied.rejected': 'Reddedildi',
  'job.apply.toast': 'Başvurun alındı! 🎉',
  'job.salary': 'Maaş Aralığı',
  'job.not_found': 'İlan bulunamadı',
  'job.not_found.cta': 'Ana sayfaya dön',
  'job.tab.about': 'İlan',
  'job.tab.company': 'Şirket',
  'job.about': 'Açıklama',
  'job.responsibilities': 'Sorumluluklar',
  'job.requirements': 'Aranan Nitelikler',
  'job.skills': 'Yetenekler',
  'job.applicants.suffix': 'başvuru',

  'applications.title': 'Başvurularım',
  'applications.subtitle': 'Süreçlerini takip et ve güncel kal',
  'applications.tab.active': 'Aktif',
  'applications.tab.saved': 'Kaydedilenler',
  'applications.tab.archived': 'Arşiv',
  'applications.empty.saved': 'Kayıtlı ilan yok',
  'applications.empty.archived': 'Arşiv boş',
  'applications.empty.hint': 'Beğendiğin ilanları kaydederek burada gör',
  'applications.show_qr': 'QR Kod',

  'status.pending': 'Beklemede',
  'status.reviewed': 'İncelendi',
  'status.interview': 'Mülakat',
  'status.offer': 'Teklif',
  'status.rejected': 'Reddedildi',

  'notifications.title': 'Bildirimler',
  'notifications.subtitle': 'Güncellemelerini ve mesajlarını gör',
  'notifications.mark_all_read': 'Tümünü okundu işaretle',
  'notifications.empty': 'Henüz bildirim yok',

  'checkin.title': 'Check-in / Check-out',
  'checkin.subtitle': 'Başvuru QR kodunu tarayarak giriş/çıkış kaydı al',
  'checkin.scan.cta': 'QR Kodu Tara',
  'checkin.scan.hint': 'QR kodunu kameraya yaklaştır',
  'checkin.no_camera': 'Kamera erişimi yok',
  'checkin.unknown_code': 'Bu QR kod tanınmıyor',
  'checkin.history': 'Son Hareketler',
  'checkin.today': 'Bugün',
  'checkin.no_history': 'Henüz hareket yok',
  'checkin.in': 'Giriş',
  'checkin.out': 'Çıkış',
  'checkin.torch': 'Flaş',
  'checkin.close': 'Kapat',
  'checkin.success.in': '{name} giriş yapıldı',
  'checkin.success.out': '{name} çıkış yapıldı',

  'qr.title': 'Başvuru QR Kodu',
  'qr.subtitle': 'Check-in/out için bu kodu işverene göster',
  'qr.footer': 'Kod kişiye özeldir, paylaşma',

  'settings.title': 'Ayarlar',
  'settings.subtitle': 'Tema, dil ve bildirim tercihleri',
  'settings.appearance': 'GÖRÜNÜM',
  'settings.language': 'DİL',
  'settings.notifications': 'BİLDİRİMLER',
  'settings.app': 'UYGULAMA',
  'settings.legal': 'YASAL',
  'theme.system': 'Sistem',
  'theme.light': 'Açık',
  'theme.dark': 'Koyu',

  // Corporate
  'dash.title': 'Kurumsal Panel',
  'dash.greeting': 'İyi günler',
  'dash.subtitle': 'Bugün 28 yeni başvuru var 🎯',
  'dash.kpi.applicants': 'Başvuru',
  'dash.kpi.views': 'Görüntülenme',
  'dash.kpi.active': 'Aktif İlan',
  'dash.weekly.title': 'Haftalık Başvurular',
  'dash.weekly.range': 'Son 7 gün',
  'dash.detail': 'Detay',
  'dash.quick': 'Hızlı İşlemler',
  'dash.quick.new': 'Yeni İlan',
  'dash.quick.new.desc': 'Pozisyon yayınla',
  'dash.quick.candidates': 'Adayları İncele',
  'dash.quick.candidates.desc': '28 yeni başvuru',
  'dash.recent.candidates': 'Son Başvurular',
  'dash.active.postings': 'Aktif İlanlar',
  'dash.views.suffix': 'görüntülenme',
  'dash.new.suffix': '+{n} yeni',

  'postings.title': 'İlanlar',
  'postings.subtitle': 'Yayınladığın pozisyonları yönet',
  'postings.search.placeholder': 'İlan ara...',
  'postings.tab.active': 'Aktif',
  'postings.tab.paused': 'Durdu',
  'postings.tab.closed': 'Kapalı',
  'postings.empty.title': 'İlan bulunamadı',
  'postings.empty.hint': 'Filtreyi değiştir veya yeni ilan oluştur',
  'postings.mini.applicants': 'Başvuru',
  'postings.mini.views': 'Görüntülenme',
  'postings.mini.today': 'Bugün',
  'postings.view_candidates': 'Adayları gör',

  'cands.title': 'Adaylar',
  'cands.subtitle': '{total} aday • {new} yeni',
  'cands.search.placeholder': 'Aday ara...',
  'cands.tab.all': 'Tümü',
  'cands.tab.new': 'Yeni',
  'cands.tab.shortlist': 'Kısa Liste',
  'cands.tab.accepted': 'Kabul',
  'cands.tab.rejected': 'Red',
  'cands.empty.title': 'Aday yok',
  'cands.empty.hint': 'Bu filtreye uygun aday bulunamadı',

  'company.edit_profile': 'Profili Düzenle',
  'company.stats.active': 'Aktif İlan',
  'company.stats.total': 'Toplam Aday',
  'company.stats.employees': 'Çalışan',
  'company.menu.team': 'Ekip Üyeleri',
  'company.menu.team.desc': '{n} üye',
  'company.menu.billing': 'Faturalandırma',
  'company.menu.billing.desc': '{n} kabul · {period}',
  'company.menu.reports': 'Raporlar',
  'company.menu.reports.desc': '{n} kayıt · {active} aktif',
  'reports.title': 'Check-in Raporları',
  'reports.subtitle': 'Operasyon QR taramalarının detaylı kaydı',
  'reports.summary.total': 'Toplam kayıt',
  'reports.summary.active': 'İçeride',
  'reports.summary.today': 'Bugün',
  'reports.tab.all': 'Tümü',
  'reports.tab.in': 'Giriş',
  'reports.tab.out': 'Çıkış',
  'reports.tab.active': 'Şu an içeride',
  'reports.empty': 'Henüz kayıt yok',
  'reports.empty.hint':
      'Adaylar QR ile giriş/çıkış yaptığında kayıtlar burada görünür',
  'reports.row.in': 'Giriş',
  'reports.row.out': 'Çıkış',
  'reports.row.in_active': 'İçeride',
  'reports.row.unknown_app': 'Bilinmeyen başvuru',
  'company.period.monthly': 'bu ay',
  'company.period.daily': 'bugün',
  'company.menu.page': 'Şirket Sayfası',
  'company.menu.page.desc': 'Halka açık profili düzenle',
  'company.menu.security': 'Güvenlik',
  'company.menu.security.on': '2FA aktif',
  'company.menu.security.off': '2FA pasif',
  'company.menu.settings': 'Ayarlar',
  'company.menu.settings.desc': 'Bildirim, dil ve daha fazlası',
  'company.logout': 'Çıkış Yap',

  'posting.candidates': 'Adaylar ({n})',
  'posting.empty': 'Henüz başvuru yok',
  'posting.applicants': 'Başvuru',
  'posting.views': 'Görüntülenme',
  'posting.today': 'Bugün',
  'posting.edit': 'İlanı Düzenle',
  'posting.manage': 'İlanı Yönet',

  'ops.title': 'QR ve Vardiya Operasyonları',
  'ops.subtitle':
      'Mutual QR doğrulama ve anomali süreçlerini buradan takip et.',
  'ops.tab.qr': 'QR & Vardiya',
  'ops.tab.candidates': 'Adaylar',
  'ops.posting.label': 'İlan Seç',
  'ops.posting.empty': 'Aktif ilan yok',
  'ops.shift.label': 'Vardiya Seç',
  'ops.shift.active': 'Aktif',
  'ops.shift.empty': 'Bu ilana tanımlı vardiya yok',
  'ops.qr.refresh': 'Token Yenile',
  'ops.qr.fullscreen': 'Tam Ekran',
  'ops.qr.footer': 'Adaylar bu kodu okutarak vardiyaya giriş/çıkış yapar',
  'ops.qr.select_first': 'Önce ilan ve vardiya seç',

  'status.cand.new': 'Yeni',
  'status.cand.shortlist': 'Kısa Liste',
  'status.cand.interview': 'Mülakat',
  'status.cand.accepted': 'Kabul Edildi',
  'status.cand.rejected': 'Red',
  'status.posting.active': 'Aktif',
  'status.posting.paused': 'Durduruldu',
  'status.posting.closed': 'Kapalı',

  'corp.clipboard.summary': 'İlan özeti panoya kopyalandı',
  'corp.inbox.title': 'Mesajlar',
  'corp.inbox.mock1': 'Ayşe: Haftalık rapor hazır',
  'corp.inbox.mock2': 'Sistem: Yeni aday değerlendirmesi',
  'corp.sort.title': 'Adayları sırala',
  'corp.sort.match': 'Eşleşme (yüksek → düşük)',
  'corp.sort.name': 'İsim (A-Z)',
  'corp.weekly.detail': 'Haftalık başvuru özeti',
  'corp.weekly.line': '{d}: {v} başvuru',
  'corp.contact.mail': 'E-posta taslağı hazırlandı (mock)',
  'corp.contact.phone': 'Arama başlatılıyor (mock)',
  'corp.contact.cal': 'Takvim daveti oluşturuldu (mock)',
  'corp.cv.downloaded': 'CV indirme bağlantısı panoya kopyalandı (mock)',
  'corp.posting.menu': 'İlan işlemleri',
  'corp.posting.menu.edit': 'İlanı düzenle',
  'corp.posting.menu.manage': 'İlanı yönet',
  'corp.posting.menu.share': 'Özeti kopyala',
  'corp.posting.menu.candidates': 'Adayları görüntüle',
  'corp.preview.title': 'Şirket sayfası önizleme',
  'cand.not_found': 'Aday bulunamadı',

  'error.title': 'Bir şeyler yanlış gitti',
};

const Map<String, String> _en = {
  'nav.home': 'Home',
  'nav.jobs': 'Jobs',
  'nav.applications': 'Applications',
  'nav.checkin': 'Check-in/out',
  'nav.profile': 'Profile',
  'nav.panel': 'Panel',
  'nav.postings': 'Postings',
  'nav.candidates': 'Candidates',
  'nav.operations': 'Operations',
  'nav.company': 'Company',

  'common.all': 'See all',
  'common.cancel': 'Cancel',
  'common.save': 'Save',
  'common.apply': 'Apply',
  'common.close': 'Close',
  'common.clear': 'Clear',
  'common.search': 'Search',
  'common.back': 'Back',
  'common.retry': 'Retry',
  'common.yes': 'Yes',
  'common.no': 'No',

  'home.welcome': 'Welcome,',
  'home.search.hint': 'Search jobs, companies or skills...',
  'home.cv.title': 'Improve your CV, get 3x more interviews',
  'home.cv.cta': 'CV Doctor',
  'home.section.categories': 'Categories',
  'home.section.featured': 'Featured',
  'home.section.for_you': 'For you',
  'home.jobs.count': 'jobs',

  'jobs.title': 'Jobs',
  'jobs.subtitle': 'Discover roles tailored for you',
  'jobs.search.placeholder': 'Position, company, skill...',
  'filters.title': 'Filters',
  'filters.subtitle': 'Refine your search',
  'filters.work_type': 'WORK TYPE',
  'filters.location': 'LOCATION',
  'filters.tags': 'SKILLS',
  'filters.featured_only': 'Featured only',
  'filters.clear': 'Clear filters',
  'filters.apply': 'Apply filters',
  'job.type.fulltime': 'Full Time',
  'job.type.parttime': 'Part Time',
  'job.type.remote': 'Remote',
  'job.type.intern': 'Internship',
  'job.type.contract': 'Contract',
  'search.empty.title': 'No results',
  'search.empty.hint': 'Adjust your filters and try again',
  'search.results': '{n} results found',

  'job.apply': 'Apply now',
  'job.applied.pending': 'Under review',
  'job.applied.reviewed': 'Being reviewed',
  'job.applied.interview': 'In interview',
  'job.applied.offer': 'Accepted',
  'job.applied.rejected': 'Rejected',
  'job.apply.toast': 'Application sent! 🎉',
  'job.salary': 'Salary range',
  'job.not_found': 'Job not found',
  'job.not_found.cta': 'Back to home',
  'job.tab.about': 'Job',
  'job.tab.company': 'Company',
  'job.about': 'Description',
  'job.responsibilities': 'Responsibilities',
  'job.requirements': 'Requirements',
  'job.skills': 'Skills',
  'job.applicants.suffix': 'applicants',

  'applications.title': 'My applications',
  'applications.subtitle': 'Track your processes and stay updated',
  'applications.tab.active': 'Active',
  'applications.tab.saved': 'Saved',
  'applications.tab.archived': 'Archive',
  'applications.empty.saved': 'No saved jobs',
  'applications.empty.archived': 'Archive empty',
  'applications.empty.hint': 'Save jobs you like to see them here',
  'applications.show_qr': 'QR code',

  'status.pending': 'Pending',
  'status.reviewed': 'Reviewed',
  'status.interview': 'Interview',
  'status.offer': 'Offer',
  'status.rejected': 'Rejected',

  'notifications.title': 'Notifications',
  'notifications.subtitle': 'Updates and messages',
  'notifications.mark_all_read': 'Mark all as read',
  'notifications.empty': 'No notifications yet',

  'checkin.title': 'Check-in / Check-out',
  'checkin.subtitle': 'Scan your application QR to log entry/exit',
  'checkin.scan.cta': 'Scan QR Code',
  'checkin.scan.hint': 'Bring the QR code closer to the camera',
  'checkin.no_camera': 'No camera access',
  'checkin.unknown_code': 'This QR code is unknown',
  'checkin.history': 'Recent activity',
  'checkin.today': 'Today',
  'checkin.no_history': 'No activity yet',
  'checkin.in': 'Check-in',
  'checkin.out': 'Check-out',
  'checkin.torch': 'Torch',
  'checkin.close': 'Close',
  'checkin.success.in': '{name} checked in',
  'checkin.success.out': '{name} checked out',

  'qr.title': 'Application QR Code',
  'qr.subtitle': 'Show this code at check-in/out',
  'qr.footer': 'Personal code, do not share',

  'settings.title': 'Settings',
  'settings.subtitle': 'Theme, language and notification preferences',
  'settings.appearance': 'APPEARANCE',
  'settings.language': 'LANGUAGE',
  'settings.notifications': 'NOTIFICATIONS',
  'settings.app': 'APP',
  'settings.legal': 'LEGAL',
  'theme.system': 'System',
  'theme.light': 'Light',
  'theme.dark': 'Dark',

  // Corporate
  'dash.title': 'Corporate Panel',
  'dash.greeting': 'Hi',
  'dash.subtitle': '28 new applications today 🎯',
  'dash.kpi.applicants': 'Applicants',
  'dash.kpi.views': 'Views',
  'dash.kpi.active': 'Active jobs',
  'dash.weekly.title': 'Weekly applications',
  'dash.weekly.range': 'Last 7 days',
  'dash.detail': 'Details',
  'dash.quick': 'Quick actions',
  'dash.quick.new': 'New job',
  'dash.quick.new.desc': 'Publish a position',
  'dash.quick.candidates': 'Review candidates',
  'dash.quick.candidates.desc': '28 new applications',
  'dash.recent.candidates': 'Recent applications',
  'dash.active.postings': 'Active jobs',
  'dash.views.suffix': 'views',
  'dash.new.suffix': '+{n} new',

  'postings.title': 'Postings',
  'postings.subtitle': 'Manage the positions you publish',
  'postings.search.placeholder': 'Search postings...',
  'postings.tab.active': 'Active',
  'postings.tab.paused': 'Paused',
  'postings.tab.closed': 'Closed',
  'postings.empty.title': 'No postings',
  'postings.empty.hint': 'Adjust filters or create a new posting',
  'postings.mini.applicants': 'Applicants',
  'postings.mini.views': 'Views',
  'postings.mini.today': 'Today',
  'postings.view_candidates': 'View candidates',

  'cands.title': 'Candidates',
  'cands.subtitle': '{total} candidates • {new} new',
  'cands.search.placeholder': 'Search candidates...',
  'cands.tab.all': 'All',
  'cands.tab.new': 'New',
  'cands.tab.shortlist': 'Shortlist',
  'cands.tab.accepted': 'Accepted',
  'cands.tab.rejected': 'Rejected',
  'cands.empty.title': 'No candidates',
  'cands.empty.hint': 'No candidate matches this filter',

  'company.edit_profile': 'Edit profile',
  'company.stats.active': 'Active jobs',
  'company.stats.total': 'Total candidates',
  'company.stats.employees': 'Employees',
  'company.menu.team': 'Team members',
  'company.menu.team.desc': '{n} members',
  'company.menu.billing': 'Billing',
  'company.menu.billing.desc': '{n} accepted · {period}',
  'company.menu.reports': 'Reports',
  'company.menu.reports.desc': '{n} records · {active} on-site',
  'reports.title': 'Check-in Reports',
  'reports.subtitle': 'Detailed log of operation QR scans',
  'reports.summary.total': 'Total records',
  'reports.summary.active': 'On-site',
  'reports.summary.today': 'Today',
  'reports.tab.all': 'All',
  'reports.tab.in': 'Check-in',
  'reports.tab.out': 'Check-out',
  'reports.tab.active': 'On-site now',
  'reports.empty': 'No records yet',
  'reports.empty.hint':
      'Records appear here when candidates scan their QR code',
  'reports.row.in': 'Check-in',
  'reports.row.out': 'Check-out',
  'reports.row.in_active': 'On-site',
  'reports.row.unknown_app': 'Unknown application',
  'company.period.monthly': 'this month',
  'company.period.daily': 'today',
  'company.menu.page': 'Company page',
  'company.menu.page.desc': 'Edit your public profile',
  'company.menu.security': 'Security',
  'company.menu.security.on': '2FA enabled',
  'company.menu.security.off': '2FA disabled',
  'company.menu.settings': 'Settings',
  'company.menu.settings.desc': 'Notifications, language and more',
  'company.logout': 'Log out',

  'posting.candidates': 'Candidates ({n})',
  'posting.empty': 'No applications yet',
  'posting.applicants': 'Applicants',
  'posting.views': 'Views',
  'posting.today': 'Today',
  'posting.edit': 'Edit posting',
  'posting.manage': 'Manage posting',

  'ops.title': 'QR & Shift Operations',
  'ops.subtitle': 'Track mutual QR validation and anomaly flows here.',
  'ops.tab.qr': 'QR & Shifts',
  'ops.tab.candidates': 'Candidates',
  'ops.posting.label': 'Pick a posting',
  'ops.posting.empty': 'No active postings',
  'ops.shift.label': 'Pick a shift',
  'ops.shift.active': 'Active',
  'ops.shift.empty': 'No shifts defined for this posting',
  'ops.qr.refresh': 'Refresh token',
  'ops.qr.fullscreen': 'Fullscreen',
  'ops.qr.footer': 'Candidates scan this code to clock in/out for the shift',
  'ops.qr.select_first': 'Pick a posting and shift first',

  'status.cand.new': 'New',
  'status.cand.shortlist': 'Shortlist',
  'status.cand.interview': 'Interview',
  'status.cand.accepted': 'Accepted',
  'status.cand.rejected': 'Rejected',
  'status.posting.active': 'Active',
  'status.posting.paused': 'Paused',
  'status.posting.closed': 'Closed',

  'corp.clipboard.summary': 'Posting summary copied to clipboard',
  'corp.inbox.title': 'Messages',
  'corp.inbox.mock1': 'Ayşe: Weekly report is ready',
  'corp.inbox.mock2': 'System: New candidate review',
  'corp.sort.title': 'Sort candidates',
  'corp.sort.match': 'Match score (high → low)',
  'corp.sort.name': 'Name (A-Z)',
  'corp.weekly.detail': 'Weekly applications',
  'corp.weekly.line': '{d}: {v} applications',
  'corp.contact.mail': 'Email draft ready (mock)',
  'corp.contact.phone': 'Starting call (mock)',
  'corp.contact.cal': 'Calendar invite created (mock)',
  'corp.cv.downloaded': 'CV download link copied (mock)',
  'corp.posting.menu': 'Posting actions',
  'corp.posting.menu.edit': 'Edit posting',
  'corp.posting.menu.manage': 'Manage posting',
  'corp.posting.menu.share': 'Copy summary',
  'corp.posting.menu.candidates': 'View candidates',
  'corp.preview.title': 'Company page preview',
  'cand.not_found': 'Candidate not found',

  'error.title': 'Something went wrong',
};

const Map<String, String> _es = {
  'nav.home': 'Inicio',
  'nav.jobs': 'Empleos',
  'nav.applications': 'Postulaciones',
  'nav.checkin': 'Check-in/out',
  'nav.profile': 'Perfil',
  'nav.panel': 'Panel',
  'nav.postings': 'Vacantes',
  'nav.candidates': 'Candidatos',
  'nav.operations': 'Operaciones',
  'nav.company': 'Empresa',

  'common.all': 'Ver todo',
  'common.cancel': 'Cancelar',
  'common.save': 'Guardar',
  'common.apply': 'Aplicar',
  'common.close': 'Cerrar',
  'common.clear': 'Limpiar',
  'common.search': 'Buscar',
  'common.back': 'Atrás',
  'common.retry': 'Reintentar',
  'common.yes': 'Sí',
  'common.no': 'No',

  'home.welcome': 'Bienvenido,',
  'home.search.hint': 'Busca empleos, empresas o habilidades...',
  'home.cv.title': 'Mejora tu CV, consigue 3x más entrevistas',
  'home.cv.cta': 'Doctor de CV',
  'home.section.categories': 'Categorías',
  'home.section.featured': 'Destacados',
  'home.section.for_you': 'Para ti',
  'home.jobs.count': 'empleos',

  'jobs.title': 'Empleos',
  'jobs.subtitle': 'Descubre puestos hechos para ti',
  'jobs.search.placeholder': 'Puesto, empresa, habilidad...',
  'filters.title': 'Filtros',
  'filters.subtitle': 'Refina tu búsqueda',
  'filters.work_type': 'TIPO DE TRABAJO',
  'filters.location': 'UBICACIÓN',
  'filters.tags': 'HABILIDADES',
  'filters.featured_only': 'Solo destacados',
  'filters.clear': 'Limpiar filtros',
  'filters.apply': 'Aplicar filtros',
  'job.type.fulltime': 'Tiempo completo',
  'job.type.parttime': 'Medio tiempo',
  'job.type.remote': 'Remoto',
  'job.type.intern': 'Pasantía',
  'job.type.contract': 'Contrato',
  'search.empty.title': 'Sin resultados',
  'search.empty.hint': 'Ajusta tus filtros y vuelve a intentar',
  'search.results': '{n} resultados encontrados',

  'job.apply': 'Postular ahora',
  'job.applied.pending': 'En revisión',
  'job.applied.reviewed': 'Siendo revisado',
  'job.applied.interview': 'En entrevista',
  'job.applied.offer': 'Aceptado',
  'job.applied.rejected': 'Rechazado',
  'job.apply.toast': '¡Postulación enviada! 🎉',
  'job.salary': 'Rango salarial',
  'job.not_found': 'Empleo no encontrado',
  'job.not_found.cta': 'Volver al inicio',
  'job.tab.about': 'Empleo',
  'job.tab.company': 'Empresa',
  'job.about': 'Descripción',
  'job.responsibilities': 'Responsabilidades',
  'job.requirements': 'Requisitos',
  'job.skills': 'Habilidades',
  'job.applicants.suffix': 'postulantes',

  'applications.title': 'Mis postulaciones',
  'applications.subtitle': 'Sigue tus procesos y mantente al día',
  'applications.tab.active': 'Activas',
  'applications.tab.saved': 'Guardadas',
  'applications.tab.archived': 'Archivo',
  'applications.empty.saved': 'Sin empleos guardados',
  'applications.empty.archived': 'Archivo vacío',
  'applications.empty.hint':
      'Guarda los empleos que te gusten para verlos aquí',
  'applications.show_qr': 'Código QR',

  'status.pending': 'Pendiente',
  'status.reviewed': 'Revisado',
  'status.interview': 'Entrevista',
  'status.offer': 'Oferta',
  'status.rejected': 'Rechazado',

  'notifications.title': 'Notificaciones',
  'notifications.subtitle': 'Actualizaciones y mensajes',
  'notifications.mark_all_read': 'Marcar todo como leído',
  'notifications.empty': 'Aún no hay notificaciones',

  'checkin.title': 'Check-in / Check-out',
  'checkin.subtitle':
      'Escanea el QR de tu postulación para registrar entrada/salida',
  'checkin.scan.cta': 'Escanear código QR',
  'checkin.scan.hint': 'Acerca el código QR a la cámara',
  'checkin.no_camera': 'Sin acceso a la cámara',
  'checkin.unknown_code': 'Código QR desconocido',
  'checkin.history': 'Movimientos recientes',
  'checkin.today': 'Hoy',
  'checkin.no_history': 'Sin movimientos aún',
  'checkin.in': 'Entrada',
  'checkin.out': 'Salida',
  'checkin.torch': 'Linterna',
  'checkin.close': 'Cerrar',
  'checkin.success.in': '{name} ha entrado',
  'checkin.success.out': '{name} ha salido',

  'qr.title': 'QR de la postulación',
  'qr.subtitle': 'Muestra este código al hacer check-in/out',
  'qr.footer': 'Código personal, no lo compartas',

  'settings.title': 'Ajustes',
  'settings.subtitle': 'Tema, idioma y preferencias de notificación',
  'settings.appearance': 'APARIENCIA',
  'settings.language': 'IDIOMA',
  'settings.notifications': 'NOTIFICACIONES',
  'settings.app': 'APLICACIÓN',
  'settings.legal': 'LEGAL',
  'theme.system': 'Sistema',
  'theme.light': 'Claro',
  'theme.dark': 'Oscuro',

  // Corporate
  'dash.title': 'Panel corporativo',
  'dash.greeting': 'Hola',
  'dash.subtitle': 'Hoy hay 28 nuevas postulaciones 🎯',
  'dash.kpi.applicants': 'Postulantes',
  'dash.kpi.views': 'Vistas',
  'dash.kpi.active': 'Empleos activos',
  'dash.weekly.title': 'Postulaciones semanales',
  'dash.weekly.range': 'Últimos 7 días',
  'dash.detail': 'Detalle',
  'dash.quick': 'Acciones rápidas',
  'dash.quick.new': 'Nueva vacante',
  'dash.quick.new.desc': 'Publicar un puesto',
  'dash.quick.candidates': 'Revisar candidatos',
  'dash.quick.candidates.desc': '28 nuevas postulaciones',
  'dash.recent.candidates': 'Postulaciones recientes',
  'dash.active.postings': 'Vacantes activas',
  'dash.views.suffix': 'vistas',
  'dash.new.suffix': '+{n} nuevas',

  'postings.title': 'Vacantes',
  'postings.subtitle': 'Gestiona las posiciones que publicas',
  'postings.search.placeholder': 'Buscar vacante...',
  'postings.tab.active': 'Activas',
  'postings.tab.paused': 'En pausa',
  'postings.tab.closed': 'Cerradas',
  'postings.empty.title': 'Sin vacantes',
  'postings.empty.hint': 'Cambia los filtros o crea una vacante',
  'postings.mini.applicants': 'Postulantes',
  'postings.mini.views': 'Vistas',
  'postings.mini.today': 'Hoy',
  'postings.view_candidates': 'Ver candidatos',

  'cands.title': 'Candidatos',
  'cands.subtitle': '{total} candidatos • {new} nuevos',
  'cands.search.placeholder': 'Buscar candidato...',
  'cands.tab.all': 'Todos',
  'cands.tab.new': 'Nuevos',
  'cands.tab.shortlist': 'Lista corta',
  'cands.tab.accepted': 'Aceptados',
  'cands.tab.rejected': 'Rechazados',
  'cands.empty.title': 'Sin candidatos',
  'cands.empty.hint': 'No hay candidatos para este filtro',

  'company.edit_profile': 'Editar perfil',
  'company.stats.active': 'Vacantes activas',
  'company.stats.total': 'Candidatos totales',
  'company.stats.employees': 'Empleados',
  'company.menu.team': 'Equipo',
  'company.menu.team.desc': '{n} miembros',
  'company.menu.billing': 'Facturación',
  'company.menu.billing.desc': '{n} aceptados · {period}',
  'company.menu.reports': 'Informes',
  'company.menu.reports.desc': '{n} registros · {active} dentro',
  'reports.title': 'Informes de check-in',
  'reports.subtitle': 'Registro detallado de los escaneos QR de operación',
  'reports.summary.total': 'Registros totales',
  'reports.summary.active': 'Dentro',
  'reports.summary.today': 'Hoy',
  'reports.tab.all': 'Todos',
  'reports.tab.in': 'Entrada',
  'reports.tab.out': 'Salida',
  'reports.tab.active': 'Dentro ahora',
  'reports.empty': 'Sin registros',
  'reports.empty.hint':
      'Los registros aparecen aquí cuando los candidatos escanean su QR',
  'reports.row.in': 'Entrada',
  'reports.row.out': 'Salida',
  'reports.row.in_active': 'Dentro',
  'reports.row.unknown_app': 'Postulación desconocida',
  'company.period.monthly': 'este mes',
  'company.period.daily': 'hoy',
  'company.menu.page': 'Página de la empresa',
  'company.menu.page.desc': 'Edita tu perfil público',
  'company.menu.security': 'Seguridad',
  'company.menu.security.on': '2FA activado',
  'company.menu.security.off': '2FA desactivado',
  'company.menu.settings': 'Ajustes',
  'company.menu.settings.desc': 'Notificaciones, idioma y más',
  'company.logout': 'Cerrar sesión',

  'posting.candidates': 'Candidatos ({n})',
  'posting.empty': 'Aún sin postulaciones',
  'posting.applicants': 'Postulantes',
  'posting.views': 'Vistas',
  'posting.today': 'Hoy',
  'posting.edit': 'Editar vacante',
  'posting.manage': 'Gestionar vacante',

  'ops.title': 'Operaciones QR y turnos',
  'ops.subtitle': 'Sigue la validación QR y las anomalías desde aquí.',
  'ops.tab.qr': 'QR y turnos',
  'ops.tab.candidates': 'Candidatos',
  'ops.posting.label': 'Elige una vacante',
  'ops.posting.empty': 'Sin vacantes activas',
  'ops.shift.label': 'Elige un turno',
  'ops.shift.active': 'Activo',
  'ops.shift.empty': 'No hay turnos para esta vacante',
  'ops.qr.refresh': 'Renovar token',
  'ops.qr.fullscreen': 'Pantalla completa',
  'ops.qr.footer':
      'Los candidatos escanean este código para entrar/salir del turno',
  'ops.qr.select_first': 'Elige una vacante y un turno primero',

  'status.cand.new': 'Nuevo',
  'status.cand.shortlist': 'Lista corta',
  'status.cand.interview': 'Entrevista',
  'status.cand.accepted': 'Aceptado',
  'status.cand.rejected': 'Rechazado',
  'status.posting.active': 'Activa',
  'status.posting.paused': 'En pausa',
  'status.posting.closed': 'Cerrada',

  'corp.clipboard.summary': 'Resumen del anuncio copiado',
  'corp.inbox.title': 'Mensajes',
  'corp.inbox.mock1': 'Ayşe: El informe semanal está listo',
  'corp.inbox.mock2': 'Sistema: Nueva revisión de candidato',
  'corp.sort.title': 'Ordenar candidatos',
  'corp.sort.match': 'Coincidencia (alta → baja)',
  'corp.sort.name': 'Nombre (A-Z)',
  'corp.weekly.detail': 'Solicitudes semanales',
  'corp.weekly.line': '{d}: {v} solicitudes',
  'corp.contact.mail': 'Borrador de correo listo (simulado)',
  'corp.contact.phone': 'Iniciando llamada (simulado)',
  'corp.contact.cal': 'Invitación de calendario creada (simulado)',
  'corp.cv.downloaded': 'Enlace de CV copiado (simulado)',
  'corp.posting.menu': 'Acciones del anuncio',
  'corp.posting.menu.edit': 'Editar anuncio',
  'corp.posting.menu.manage': 'Gestionar anuncio',
  'corp.posting.menu.share': 'Copiar resumen',
  'corp.posting.menu.candidates': 'Ver candidatos',
  'corp.preview.title': 'Vista previa de la empresa',
  'cand.not_found': 'Candidato no encontrado',

  'error.title': 'Algo salió mal',
};

const Map<String, String> _fr = {
  'nav.home': 'Accueil',
  'nav.jobs': 'Offres',
  'nav.applications': 'Candidatures',
  'nav.checkin': 'Pointage',
  'nav.profile': 'Profil',
  'nav.panel': 'Panneau',
  'nav.postings': 'Annonces',
  'nav.candidates': 'Candidats',
  'nav.operations': 'Opérations',
  'nav.company': 'Société',

  'common.all': 'Tout voir',
  'common.cancel': 'Annuler',
  'common.save': 'Enregistrer',
  'common.apply': 'Appliquer',
  'common.close': 'Fermer',
  'common.clear': 'Effacer',
  'common.search': 'Rechercher',
  'common.back': 'Retour',
  'common.retry': 'Réessayer',
  'common.yes': 'Oui',
  'common.no': 'Non',

  'home.welcome': 'Bienvenue,',
  'home.search.hint': 'Cherche un emploi, une entreprise ou une compétence...',
  'home.cv.title': 'Améliore ton CV, obtiens 3x plus d’entretiens',
  'home.cv.cta': 'CV Coach',
  'home.section.categories': 'Catégories',
  'home.section.featured': 'En vedette',
  'home.section.for_you': 'Pour toi',
  'home.jobs.count': 'offres',

  'jobs.title': 'Offres d’emploi',
  'jobs.subtitle': 'Découvre des postes faits pour toi',
  'jobs.search.placeholder': 'Poste, entreprise, compétence...',
  'filters.title': 'Filtres',
  'filters.subtitle': 'Affine ta recherche',
  'filters.work_type': 'TYPE DE CONTRAT',
  'filters.location': 'LIEU',
  'filters.tags': 'COMPÉTENCES',
  'filters.featured_only': 'Vedettes uniquement',
  'filters.clear': 'Effacer les filtres',
  'filters.apply': 'Appliquer les filtres',
  'job.type.fulltime': 'Temps plein',
  'job.type.parttime': 'Temps partiel',
  'job.type.remote': 'À distance',
  'job.type.intern': 'Stage',
  'job.type.contract': 'Contrat',
  'search.empty.title': 'Aucun résultat',
  'search.empty.hint': 'Modifie tes filtres et réessaie',
  'search.results': '{n} résultats trouvés',

  'job.apply': 'Postuler',
  'job.applied.pending': 'En cours d’examen',
  'job.applied.reviewed': 'En cours d’évaluation',
  'job.applied.interview': 'En entretien',
  'job.applied.offer': 'Acceptée',
  'job.applied.rejected': 'Refusée',
  'job.apply.toast': 'Candidature envoyée ! 🎉',
  'job.salary': 'Fourchette salariale',
  'job.not_found': 'Offre introuvable',
  'job.not_found.cta': 'Retour à l’accueil',
  'job.tab.about': 'Offre',
  'job.tab.company': 'Société',
  'job.about': 'Description',
  'job.responsibilities': 'Responsabilités',
  'job.requirements': 'Exigences',
  'job.skills': 'Compétences',
  'job.applicants.suffix': 'candidats',

  'applications.title': 'Mes candidatures',
  'applications.subtitle': 'Suis tes processus et reste à jour',
  'applications.tab.active': 'Actives',
  'applications.tab.saved': 'Enregistrées',
  'applications.tab.archived': 'Archives',
  'applications.empty.saved': 'Aucune offre enregistrée',
  'applications.empty.archived': 'Archives vides',
  'applications.empty.hint': 'Enregistre les offres qui te plaisent',
  'applications.show_qr': 'Code QR',

  'status.pending': 'En attente',
  'status.reviewed': 'Examinée',
  'status.interview': 'Entretien',
  'status.offer': 'Offre',
  'status.rejected': 'Refusée',

  'notifications.title': 'Notifications',
  'notifications.subtitle': 'Mises à jour et messages',
  'notifications.mark_all_read': 'Tout marquer comme lu',
  'notifications.empty': 'Aucune notification pour l’instant',

  'checkin.title': 'Pointage entrée / sortie',
  'checkin.subtitle':
      'Scanne le QR de ta candidature pour enregistrer une entrée/sortie',
  'checkin.scan.cta': 'Scanner le QR',
  'checkin.scan.hint': 'Approche le QR de la caméra',
  'checkin.no_camera': 'Pas d’accès à la caméra',
  'checkin.unknown_code': 'Code QR inconnu',
  'checkin.history': 'Activité récente',
  'checkin.today': 'Aujourd’hui',
  'checkin.no_history': 'Aucune activité',
  'checkin.in': 'Entrée',
  'checkin.out': 'Sortie',
  'checkin.torch': 'Lampe',
  'checkin.close': 'Fermer',
  'checkin.success.in': '{name} entré',
  'checkin.success.out': '{name} sorti',

  'qr.title': 'Code QR de candidature',
  'qr.subtitle': 'Présente ce code lors de l’entrée/sortie',
  'qr.footer': 'Code personnel, ne pas partager',

  'settings.title': 'Paramètres',
  'settings.subtitle': 'Thème, langue et préférences de notification',
  'settings.appearance': 'APPARENCE',
  'settings.language': 'LANGUE',
  'settings.notifications': 'NOTIFICATIONS',
  'settings.app': 'APPLICATION',
  'settings.legal': 'MENTIONS LÉGALES',
  'theme.system': 'Système',
  'theme.light': 'Clair',
  'theme.dark': 'Sombre',

  // Corporate
  'dash.title': 'Panneau entreprise',
  'dash.greeting': 'Bonjour',
  'dash.subtitle': '28 nouvelles candidatures aujourd’hui 🎯',
  'dash.kpi.applicants': 'Candidats',
  'dash.kpi.views': 'Vues',
  'dash.kpi.active': 'Offres actives',
  'dash.weekly.title': 'Candidatures de la semaine',
  'dash.weekly.range': '7 derniers jours',
  'dash.detail': 'Détails',
  'dash.quick': 'Actions rapides',
  'dash.quick.new': 'Nouvelle offre',
  'dash.quick.new.desc': 'Publier un poste',
  'dash.quick.candidates': 'Voir les candidats',
  'dash.quick.candidates.desc': '28 nouvelles candidatures',
  'dash.recent.candidates': 'Candidatures récentes',
  'dash.active.postings': 'Offres actives',
  'dash.views.suffix': 'vues',
  'dash.new.suffix': '+{n} nouvelles',

  'postings.title': 'Annonces',
  'postings.subtitle': 'Gère les postes que tu publies',
  'postings.search.placeholder': 'Rechercher une annonce...',
  'postings.tab.active': 'Actives',
  'postings.tab.paused': 'En pause',
  'postings.tab.closed': 'Fermées',
  'postings.empty.title': 'Aucune annonce',
  'postings.empty.hint': 'Modifie les filtres ou crée une annonce',
  'postings.mini.applicants': 'Candidats',
  'postings.mini.views': 'Vues',
  'postings.mini.today': 'Aujourd’hui',
  'postings.view_candidates': 'Voir les candidats',

  'cands.title': 'Candidats',
  'cands.subtitle': '{total} candidats • {new} nouveaux',
  'cands.search.placeholder': 'Rechercher un candidat...',
  'cands.tab.all': 'Tous',
  'cands.tab.new': 'Nouveaux',
  'cands.tab.shortlist': 'Liste courte',
  'cands.tab.accepted': 'Acceptés',
  'cands.tab.rejected': 'Refusés',
  'cands.empty.title': 'Aucun candidat',
  'cands.empty.hint': 'Aucun candidat ne correspond à ce filtre',

  'company.edit_profile': 'Modifier le profil',
  'company.stats.active': 'Offres actives',
  'company.stats.total': 'Candidats au total',
  'company.stats.employees': 'Employés',
  'company.menu.team': 'Membres de l’équipe',
  'company.menu.team.desc': '{n} membres',
  'company.menu.billing': 'Facturation',
  'company.menu.billing.desc': '{n} acceptés · {period}',
  'company.menu.reports': 'Rapports',
  'company.menu.reports.desc': '{n} entrées · {active} sur site',
  'reports.title': 'Rapports de pointage',
  'reports.subtitle': 'Journal détaillé des scans QR d\'opération',
  'reports.summary.total': 'Total des entrées',
  'reports.summary.active': 'Sur site',
  'reports.summary.today': 'Aujourd\'hui',
  'reports.tab.all': 'Tous',
  'reports.tab.in': 'Entrée',
  'reports.tab.out': 'Sortie',
  'reports.tab.active': 'Sur site',
  'reports.empty': 'Aucun enregistrement',
  'reports.empty.hint':
      'Les enregistrements apparaissent ici après le scan QR des candidats',
  'reports.row.in': 'Entrée',
  'reports.row.out': 'Sortie',
  'reports.row.in_active': 'Sur site',
  'reports.row.unknown_app': 'Candidature inconnue',
  'company.period.monthly': 'ce mois-ci',
  'company.period.daily': 'aujourd’hui',
  'company.menu.page': 'Page entreprise',
  'company.menu.page.desc': 'Modifier le profil public',
  'company.menu.security': 'Sécurité',
  'company.menu.security.on': '2FA activée',
  'company.menu.security.off': '2FA désactivée',
  'company.menu.settings': 'Paramètres',
  'company.menu.settings.desc': 'Notifications, langue et plus',
  'company.logout': 'Se déconnecter',

  'posting.candidates': 'Candidats ({n})',
  'posting.empty': 'Aucune candidature pour l’instant',
  'posting.applicants': 'Candidats',
  'posting.views': 'Vues',
  'posting.today': 'Aujourd’hui',
  'posting.edit': 'Modifier l’annonce',
  'posting.manage': 'Gérer l’annonce',

  'ops.title': 'Opérations QR & équipes',
  'ops.subtitle': 'Suivez la validation QR mutuelle et les anomalies ici.',
  'ops.tab.qr': 'QR & équipes',
  'ops.tab.candidates': 'Candidats',
  'ops.posting.label': 'Choisis une annonce',
  'ops.posting.empty': 'Aucune annonce active',
  'ops.shift.label': 'Choisis une équipe',
  'ops.shift.active': 'Active',
  'ops.shift.empty': 'Aucune équipe définie pour cette annonce',
  'ops.qr.refresh': 'Renouveler le jeton',
  'ops.qr.fullscreen': 'Plein écran',
  'ops.qr.footer':
      'Les candidats scannent ce code pour pointer leur entrée/sortie',
  'ops.qr.select_first': 'Choisis d’abord une annonce et une équipe',

  'status.cand.new': 'Nouveau',
  'status.cand.shortlist': 'Liste courte',
  'status.cand.interview': 'Entretien',
  'status.cand.accepted': 'Accepté',
  'status.cand.rejected': 'Refusé',
  'status.posting.active': 'Active',
  'status.posting.paused': 'En pause',
  'status.posting.closed': 'Fermée',

  'corp.clipboard.summary': 'Résumé de l’annonce copié',
  'corp.inbox.title': 'Messages',
  'corp.inbox.mock1': 'Ayşe : le rapport hebdo est prêt',
  'corp.inbox.mock2': 'Système : nouvel examen de candidat',
  'corp.sort.title': 'Trier les candidats',
  'corp.sort.match': 'Score (élevé → faible)',
  'corp.sort.name': 'Nom (A-Z)',
  'corp.weekly.detail': 'Candidatures hebdomadaires',
  'corp.weekly.line': '{d} : {v} candidatures',
  'corp.contact.mail': 'Brouillon e-mail prêt (démo)',
  'corp.contact.phone': 'Appel en cours (démo)',
  'corp.contact.cal': 'Invitation calendrier créée (démo)',
  'corp.cv.downloaded': 'Lien CV copié (démo)',
  'corp.posting.menu': 'Actions sur l’annonce',
  'corp.posting.menu.edit': 'Modifier l’annonce',
  'corp.posting.menu.manage': 'Gérer l’annonce',
  'corp.posting.menu.share': 'Copier le résumé',
  'corp.posting.menu.candidates': 'Voir les candidats',
  'corp.preview.title': 'Aperçu de la page entreprise',
  'cand.not_found': 'Candidat introuvable',

  'error.title': 'Une erreur est survenue',
};

const Map<String, String> _ru = {
  'nav.home': 'Главная',
  'nav.jobs': 'Вакансии',
  'nav.applications': 'Заявки',
  'nav.checkin': 'Чек-ин',
  'nav.profile': 'Профиль',
  'nav.panel': 'Панель',
  'nav.postings': 'Вакансии',
  'nav.candidates': 'Кандидаты',
  'nav.operations': 'Операции',
  'nav.company': 'Компания',

  'common.all': 'Все',
  'common.cancel': 'Отмена',
  'common.save': 'Сохранить',
  'common.apply': 'Применить',
  'common.close': 'Закрыть',
  'common.clear': 'Очистить',
  'common.search': 'Поиск',
  'common.back': 'Назад',
  'common.retry': 'Повторить',
  'common.yes': 'Да',
  'common.no': 'Нет',

  'home.welcome': 'Добро пожаловать,',
  'home.search.hint': 'Поиск вакансий, компаний или навыков...',
  'home.cv.title': 'Улучши резюме — в 3 раза больше собеседований',
  'home.cv.cta': 'CV-доктор',
  'home.section.categories': 'Категории',
  'home.section.featured': 'Избранные',
  'home.section.for_you': 'Для тебя',
  'home.jobs.count': 'вакансий',

  'jobs.title': 'Вакансии',
  'jobs.subtitle': 'Найди подходящие позиции',
  'jobs.search.placeholder': 'Должность, компания, навык...',
  'filters.title': 'Фильтры',
  'filters.subtitle': 'Уточни поиск',
  'filters.work_type': 'ТИП ЗАНЯТОСТИ',
  'filters.location': 'ЛОКАЦИЯ',
  'filters.tags': 'НАВЫКИ',
  'filters.featured_only': 'Только избранные',
  'filters.clear': 'Сбросить фильтры',
  'filters.apply': 'Применить фильтры',
  'job.type.fulltime': 'Полная занятость',
  'job.type.parttime': 'Частичная',
  'job.type.remote': 'Удалённо',
  'job.type.intern': 'Стажировка',
  'job.type.contract': 'Контракт',
  'search.empty.title': 'Ничего не найдено',
  'search.empty.hint': 'Измени фильтры и попробуй снова',
  'search.results': 'Найдено результатов: {n}',

  'job.apply': 'Откликнуться',
  'job.applied.pending': 'На рассмотрении',
  'job.applied.reviewed': 'Рассматривается',
  'job.applied.interview': 'На собеседовании',
  'job.applied.offer': 'Принято',
  'job.applied.rejected': 'Отклонено',
  'job.apply.toast': 'Заявка отправлена! 🎉',
  'job.salary': 'Зарплатная вилка',
  'job.not_found': 'Вакансия не найдена',
  'job.not_found.cta': 'На главную',
  'job.tab.about': 'Вакансия',
  'job.tab.company': 'Компания',
  'job.about': 'Описание',
  'job.responsibilities': 'Обязанности',
  'job.requirements': 'Требования',
  'job.skills': 'Навыки',
  'job.applicants.suffix': 'заявок',

  'applications.title': 'Мои заявки',
  'applications.subtitle': 'Отслеживай процесс и оставайся в курсе',
  'applications.tab.active': 'Активные',
  'applications.tab.saved': 'Сохранённые',
  'applications.tab.archived': 'Архив',
  'applications.empty.saved': 'Нет сохранённых вакансий',
  'applications.empty.archived': 'Архив пуст',
  'applications.empty.hint': 'Сохраняй понравившиеся вакансии',
  'applications.show_qr': 'QR-код',

  'status.pending': 'Ожидание',
  'status.reviewed': 'Рассмотрено',
  'status.interview': 'Собеседование',
  'status.offer': 'Оффер',
  'status.rejected': 'Отклонено',

  'notifications.title': 'Уведомления',
  'notifications.subtitle': 'Обновления и сообщения',
  'notifications.mark_all_read': 'Отметить все как прочитанные',
  'notifications.empty': 'Уведомлений пока нет',

  'checkin.title': 'Чек-ин / Чек-аут',
  'checkin.subtitle': 'Отсканируй QR заявки, чтобы зафиксировать вход/выход',
  'checkin.scan.cta': 'Сканировать QR',
  'checkin.scan.hint': 'Поднеси QR-код к камере',
  'checkin.no_camera': 'Нет доступа к камере',
  'checkin.unknown_code': 'Неизвестный QR-код',
  'checkin.history': 'Последние действия',
  'checkin.today': 'Сегодня',
  'checkin.no_history': 'Активности пока нет',
  'checkin.in': 'Вход',
  'checkin.out': 'Выход',
  'checkin.torch': 'Фонарик',
  'checkin.close': 'Закрыть',
  'checkin.success.in': '{name} вошёл',
  'checkin.success.out': '{name} вышел',

  'qr.title': 'QR заявки',
  'qr.subtitle': 'Покажи этот код при входе/выходе',
  'qr.footer': 'Личный код, не делись им',

  'settings.title': 'Настройки',
  'settings.subtitle': 'Тема, язык и уведомления',
  'settings.appearance': 'ВНЕШНИЙ ВИД',
  'settings.language': 'ЯЗЫК',
  'settings.notifications': 'УВЕДОМЛЕНИЯ',
  'settings.app': 'ПРИЛОЖЕНИЕ',
  'settings.legal': 'ПРАВОВАЯ ИНФОРМАЦИЯ',
  'theme.system': 'Система',
  'theme.light': 'Светлая',
  'theme.dark': 'Тёмная',

  // Corporate
  'dash.title': 'Корпоративная панель',
  'dash.greeting': 'Здравствуйте',
  'dash.subtitle': 'Сегодня 28 новых заявок 🎯',
  'dash.kpi.applicants': 'Заявки',
  'dash.kpi.views': 'Просмотры',
  'dash.kpi.active': 'Активные вакансии',
  'dash.weekly.title': 'Заявки за неделю',
  'dash.weekly.range': 'Последние 7 дней',
  'dash.detail': 'Подробнее',
  'dash.quick': 'Быстрые действия',
  'dash.quick.new': 'Новая вакансия',
  'dash.quick.new.desc': 'Опубликовать позицию',
  'dash.quick.candidates': 'Смотреть кандидатов',
  'dash.quick.candidates.desc': '28 новых заявок',
  'dash.recent.candidates': 'Последние заявки',
  'dash.active.postings': 'Активные вакансии',
  'dash.views.suffix': 'просмотров',
  'dash.new.suffix': '+{n} новых',

  'postings.title': 'Вакансии',
  'postings.subtitle': 'Управляй опубликованными позициями',
  'postings.search.placeholder': 'Поиск вакансии...',
  'postings.tab.active': 'Активные',
  'postings.tab.paused': 'Приостановлены',
  'postings.tab.closed': 'Закрыты',
  'postings.empty.title': 'Вакансий нет',
  'postings.empty.hint': 'Измени фильтры или создай новую вакансию',
  'postings.mini.applicants': 'Заявки',
  'postings.mini.views': 'Просмотры',
  'postings.mini.today': 'Сегодня',
  'postings.view_candidates': 'Смотреть кандидатов',

  'cands.title': 'Кандидаты',
  'cands.subtitle': '{total} кандидатов • {new} новых',
  'cands.search.placeholder': 'Поиск кандидата...',
  'cands.tab.all': 'Все',
  'cands.tab.new': 'Новые',
  'cands.tab.shortlist': 'Шорт-лист',
  'cands.tab.accepted': 'Приняты',
  'cands.tab.rejected': 'Отказано',
  'cands.empty.title': 'Кандидатов нет',
  'cands.empty.hint': 'Под этот фильтр кандидаты не найдены',

  'company.edit_profile': 'Редактировать профиль',
  'company.stats.active': 'Активные вакансии',
  'company.stats.total': 'Всего кандидатов',
  'company.stats.employees': 'Сотрудники',
  'company.menu.team': 'Команда',
  'company.menu.team.desc': '{n} участников',
  'company.menu.billing': 'Биллинг',
  'company.menu.billing.desc': 'Принято {n} · {period}',
  'company.menu.reports': 'Отчёты',
  'company.menu.reports.desc': 'Записей: {n} · на месте: {active}',
  'reports.title': 'Отчёты по входу/выходу',
  'reports.subtitle': 'Подробный журнал QR-сканирований',
  'reports.summary.total': 'Всего записей',
  'reports.summary.active': 'На месте',
  'reports.summary.today': 'Сегодня',
  'reports.tab.all': 'Все',
  'reports.tab.in': 'Вход',
  'reports.tab.out': 'Выход',
  'reports.tab.active': 'Сейчас на месте',
  'reports.empty': 'Записей пока нет',
  'reports.empty.hint':
      'Записи появятся здесь после сканирования QR кандидатами',
  'reports.row.in': 'Вход',
  'reports.row.out': 'Выход',
  'reports.row.in_active': 'На месте',
  'reports.row.unknown_app': 'Неизвестная заявка',
  'company.period.monthly': 'в этом месяце',
  'company.period.daily': 'сегодня',
  'company.menu.page': 'Страница компании',
  'company.menu.page.desc': 'Редактировать публичный профиль',
  'company.menu.security': 'Безопасность',
  'company.menu.security.on': '2FA включена',
  'company.menu.security.off': '2FA выключена',
  'company.menu.settings': 'Настройки',
  'company.menu.settings.desc': 'Уведомления, язык и многое другое',
  'company.logout': 'Выйти',

  'posting.candidates': 'Кандидаты ({n})',
  'posting.empty': 'Заявок пока нет',
  'posting.applicants': 'Заявки',
  'posting.views': 'Просмотры',
  'posting.today': 'Сегодня',
  'posting.edit': 'Редактировать вакансию',
  'posting.manage': 'Управлять вакансией',

  'ops.title': 'Операции QR и смен',
  'ops.subtitle':
      'Здесь отслеживай обоюдную QR-проверку и аномальные сценарии.',
  'ops.tab.qr': 'QR и смены',
  'ops.tab.candidates': 'Кандидаты',
  'ops.posting.label': 'Выбери вакансию',
  'ops.posting.empty': 'Активных вакансий нет',
  'ops.shift.label': 'Выбери смену',
  'ops.shift.active': 'Активная',
  'ops.shift.empty': 'Для этой вакансии нет смен',
  'ops.qr.refresh': 'Обновить токен',
  'ops.qr.fullscreen': 'Во весь экран',
  'ops.qr.footer': 'Кандидаты сканируют этот код для входа/выхода смены',
  'ops.qr.select_first': 'Сначала выбери вакансию и смену',

  'status.cand.new': 'Новый',
  'status.cand.shortlist': 'Шорт-лист',
  'status.cand.interview': 'Собеседование',
  'status.cand.accepted': 'Принят',
  'status.cand.rejected': 'Отклонён',
  'status.posting.active': 'Активная',
  'status.posting.paused': 'Приостановлена',
  'status.posting.closed': 'Закрыта',

  'corp.clipboard.summary': 'Краткое описание вакансии скопировано',
  'corp.inbox.title': 'Сообщения',
  'corp.inbox.mock1': 'Айше: еженедельный отчёт готов',
  'corp.inbox.mock2': 'Система: новая проверка кандидата',
  'corp.sort.title': 'Сортировка кандидатов',
  'corp.sort.match': 'Совпадение (выше → ниже)',
  'corp.sort.name': 'Имя (А-Я)',
  'corp.weekly.detail': 'Заявки за неделю',
  'corp.weekly.line': '{d}: {v} заявок',
  'corp.contact.mail': 'Черновик письма готов (демо)',
  'corp.contact.phone': 'Звонок (демо)',
  'corp.contact.cal': 'Приглашение в календарь создано (демо)',
  'corp.cv.downloaded': 'Ссылка на резюме скопирована (демо)',
  'corp.posting.menu': 'Действия с вакансией',
  'corp.posting.menu.edit': 'Редактировать вакансию',
  'corp.posting.menu.manage': 'Управлять вакансией',
  'corp.posting.menu.share': 'Копировать краткое описание',
  'corp.posting.menu.candidates': 'Смотреть кандидатов',
  'corp.preview.title': 'Предпросмотр страницы компании',
  'cand.not_found': 'Кандидат не найден',

  'error.title': 'Что-то пошло не так',
};

const Map<String, String> _ar = {
  'nav.home': 'الرئيسية',
  'nav.jobs': 'الوظائف',
  'nav.applications': 'الطلبات',
  'nav.checkin': 'تسجيل الدخول/الخروج',
  'nav.profile': 'الملف',
  'nav.panel': 'اللوحة',
  'nav.postings': 'الإعلانات',
  'nav.candidates': 'المرشحون',
  'nav.operations': 'العمليات',
  'nav.company': 'الشركة',

  'common.all': 'عرض الكل',
  'common.cancel': 'إلغاء',
  'common.save': 'حفظ',
  'common.apply': 'تطبيق',
  'common.close': 'إغلاق',
  'common.clear': 'مسح',
  'common.search': 'بحث',
  'common.back': 'رجوع',
  'common.retry': 'إعادة المحاولة',
  'common.yes': 'نعم',
  'common.no': 'لا',

  'home.welcome': 'مرحبًا،',
  'home.search.hint': 'ابحث عن وظائف أو شركات أو مهارات...',
  'home.cv.title': 'حسّن سيرتك الذاتية واحصل على 3 أضعاف المقابلات',
  'home.cv.cta': 'مدرب السيرة الذاتية',
  'home.section.categories': 'الفئات',
  'home.section.featured': 'المميّزة',
  'home.section.for_you': 'مقترح لك',
  'home.jobs.count': 'وظيفة',

  'jobs.title': 'الوظائف',
  'jobs.subtitle': 'اكتشف الوظائف المناسبة لك',
  'jobs.search.placeholder': 'وظيفة، شركة، مهارة...',
  'filters.title': 'عوامل التصفية',
  'filters.subtitle': 'حدّد بحثك',
  'filters.work_type': 'نوع العمل',
  'filters.location': 'الموقع',
  'filters.tags': 'المهارات',
  'filters.featured_only': 'المميّزة فقط',
  'filters.clear': 'مسح عوامل التصفية',
  'filters.apply': 'تطبيق عوامل التصفية',
  'job.type.fulltime': 'دوام كامل',
  'job.type.parttime': 'دوام جزئي',
  'job.type.remote': 'عن بُعد',
  'job.type.intern': 'تدريب',
  'job.type.contract': 'عقد',
  'search.empty.title': 'لا توجد نتائج',
  'search.empty.hint': 'عدّل عوامل التصفية وحاول مرة أخرى',
  'search.results': 'تم العثور على {n} نتيجة',

  'job.apply': 'قدّم الآن',
  'job.applied.pending': 'قيد المراجعة',
  'job.applied.reviewed': 'تتم المراجعة',
  'job.applied.interview': 'مرحلة المقابلة',
  'job.applied.offer': 'مقبول',
  'job.applied.rejected': 'مرفوض',
  'job.apply.toast': 'تم إرسال طلبك! 🎉',
  'job.salary': 'نطاق الراتب',
  'job.not_found': 'الإعلان غير موجود',
  'job.not_found.cta': 'العودة للرئيسية',
  'job.tab.about': 'الإعلان',
  'job.tab.company': 'الشركة',
  'job.about': 'الوصف',
  'job.responsibilities': 'المسؤوليات',
  'job.requirements': 'المتطلبات',
  'job.skills': 'المهارات',
  'job.applicants.suffix': 'متقدم',

  'applications.title': 'طلباتي',
  'applications.subtitle': 'تابع عملياتك وابقَ على اطّلاع',
  'applications.tab.active': 'نشطة',
  'applications.tab.saved': 'محفوظة',
  'applications.tab.archived': 'الأرشيف',
  'applications.empty.saved': 'لا توجد إعلانات محفوظة',
  'applications.empty.archived': 'الأرشيف فارغ',
  'applications.empty.hint': 'احفظ الإعلانات التي تعجبك لتراها هنا',
  'applications.show_qr': 'رمز QR',

  'status.pending': 'قيد الانتظار',
  'status.reviewed': 'تمت المراجعة',
  'status.interview': 'مقابلة',
  'status.offer': 'عرض',
  'status.rejected': 'مرفوض',

  'notifications.title': 'الإشعارات',
  'notifications.subtitle': 'التحديثات والرسائل',
  'notifications.mark_all_read': 'تعليم الكل كمقروء',
  'notifications.empty': 'لا توجد إشعارات بعد',

  'checkin.title': 'تسجيل الدخول/الخروج',
  'checkin.subtitle': 'امسح رمز QR لطلبك لتسجيل دخول/خروج',
  'checkin.scan.cta': 'مسح رمز QR',
  'checkin.scan.hint': 'قرّب رمز QR من الكاميرا',
  'checkin.no_camera': 'لا يوجد وصول للكاميرا',
  'checkin.unknown_code': 'رمز QR غير معروف',
  'checkin.history': 'النشاط الأخير',
  'checkin.today': 'اليوم',
  'checkin.no_history': 'لا يوجد نشاط بعد',
  'checkin.in': 'دخول',
  'checkin.out': 'خروج',
  'checkin.torch': 'الفلاش',
  'checkin.close': 'إغلاق',
  'checkin.success.in': 'تم تسجيل دخول {name}',
  'checkin.success.out': 'تم تسجيل خروج {name}',

  'qr.title': 'رمز QR للطلب',
  'qr.subtitle': 'اعرض هذا الرمز عند الدخول/الخروج',
  'qr.footer': 'رمز شخصي، لا تشاركه',

  'settings.title': 'الإعدادات',
  'settings.subtitle': 'المظهر واللغة وتفضيلات الإشعارات',
  'settings.appearance': 'المظهر',
  'settings.language': 'اللغة',
  'settings.notifications': 'الإشعارات',
  'settings.app': 'التطبيق',
  'settings.legal': 'القانوني',
  'theme.system': 'النظام',
  'theme.light': 'فاتح',
  'theme.dark': 'داكن',

  // Corporate
  'dash.title': 'لوحة الشركة',
  'dash.greeting': 'مرحبًا',
  'dash.subtitle': 'هناك 28 طلبًا جديدًا اليوم 🎯',
  'dash.kpi.applicants': 'المتقدمون',
  'dash.kpi.views': 'المشاهدات',
  'dash.kpi.active': 'الإعلانات النشطة',
  'dash.weekly.title': 'الطلبات الأسبوعية',
  'dash.weekly.range': 'آخر 7 أيام',
  'dash.detail': 'التفاصيل',
  'dash.quick': 'إجراءات سريعة',
  'dash.quick.new': 'إعلان جديد',
  'dash.quick.new.desc': 'انشر وظيفة',
  'dash.quick.candidates': 'استعرض المرشحين',
  'dash.quick.candidates.desc': '28 طلبًا جديدًا',
  'dash.recent.candidates': 'الطلبات الأخيرة',
  'dash.active.postings': 'الإعلانات النشطة',
  'dash.views.suffix': 'مشاهدة',
  'dash.new.suffix': '+{n} جديد',

  'postings.title': 'الإعلانات',
  'postings.subtitle': 'أدر الوظائف التي تنشرها',
  'postings.search.placeholder': 'ابحث عن إعلان...',
  'postings.tab.active': 'نشطة',
  'postings.tab.paused': 'موقوفة',
  'postings.tab.closed': 'مغلقة',
  'postings.empty.title': 'لا توجد إعلانات',
  'postings.empty.hint': 'غيّر الفلاتر أو أنشئ إعلانًا جديدًا',
  'postings.mini.applicants': 'المتقدمون',
  'postings.mini.views': 'المشاهدات',
  'postings.mini.today': 'اليوم',
  'postings.view_candidates': 'عرض المرشحين',

  'cands.title': 'المرشحون',
  'cands.subtitle': '{total} مرشح • {new} جديد',
  'cands.search.placeholder': 'ابحث عن مرشح...',
  'cands.tab.all': 'الكل',
  'cands.tab.new': 'جدد',
  'cands.tab.shortlist': 'القائمة المختصرة',
  'cands.tab.accepted': 'مقبول',
  'cands.tab.rejected': 'مرفوض',
  'cands.empty.title': 'لا يوجد مرشحون',
  'cands.empty.hint': 'لا يوجد مرشحون مطابقون لهذا الفلتر',

  'company.edit_profile': 'تعديل الملف',
  'company.stats.active': 'الإعلانات النشطة',
  'company.stats.total': 'إجمالي المرشحين',
  'company.stats.employees': 'الموظفون',
  'company.menu.team': 'أعضاء الفريق',
  'company.menu.team.desc': '{n} أعضاء',
  'company.menu.billing': 'الفوترة',
  'company.menu.billing.desc': '{n} مقبول · {period}',
  'company.menu.reports': 'التقارير',
  'company.menu.reports.desc': '{n} سجلات · {active} في الموقع',
  'reports.title': 'تقارير الحضور',
  'reports.subtitle': 'سجل مفصل لعمليات مسح QR',
  'reports.summary.total': 'إجمالي السجلات',
  'reports.summary.active': 'في الموقع',
  'reports.summary.today': 'اليوم',
  'reports.tab.all': 'الكل',
  'reports.tab.in': 'دخول',
  'reports.tab.out': 'خروج',
  'reports.tab.active': 'في الموقع الآن',
  'reports.empty': 'لا توجد سجلات بعد',
  'reports.empty.hint': 'تظهر السجلات هنا عندما يقوم المرشحون بمسح رمز QR',
  'reports.row.in': 'دخول',
  'reports.row.out': 'خروج',
  'reports.row.in_active': 'في الموقع',
  'reports.row.unknown_app': 'طلب غير معروف',
  'company.period.monthly': 'هذا الشهر',
  'company.period.daily': 'اليوم',
  'company.menu.page': 'صفحة الشركة',
  'company.menu.page.desc': 'حرّر الملف العام',
  'company.menu.security': 'الأمان',
  'company.menu.security.on': 'المصادقة الثنائية مفعّلة',
  'company.menu.security.off': 'المصادقة الثنائية معطّلة',
  'company.menu.settings': 'الإعدادات',
  'company.menu.settings.desc': 'الإشعارات واللغة والمزيد',
  'company.logout': 'تسجيل الخروج',

  'posting.candidates': 'المرشحون ({n})',
  'posting.empty': 'لا توجد طلبات بعد',
  'posting.applicants': 'المتقدمون',
  'posting.views': 'المشاهدات',
  'posting.today': 'اليوم',
  'posting.edit': 'تعديل الإعلان',
  'posting.manage': 'إدارة الإعلان',

  'ops.title': 'عمليات QR والورديات',
  'ops.subtitle': 'تابع التحقق المتبادل بـ QR وحالات الشذوذ من هنا.',
  'ops.tab.qr': 'QR والورديات',
  'ops.tab.candidates': 'المرشحون',
  'ops.posting.label': 'اختر إعلانًا',
  'ops.posting.empty': 'لا توجد إعلانات نشطة',
  'ops.shift.label': 'اختر وردية',
  'ops.shift.active': 'نشطة',
  'ops.shift.empty': 'لا توجد ورديات معرّفة لهذا الإعلان',
  'ops.qr.refresh': 'تحديث الرمز',
  'ops.qr.fullscreen': 'ملء الشاشة',
  'ops.qr.footer': 'يقوم المرشحون بمسح هذا الرمز لتسجيل دخول/خروج الوردية',
  'ops.qr.select_first': 'اختر إعلانًا ووردية أولًا',

  'status.cand.new': 'جديد',
  'status.cand.shortlist': 'القائمة المختصرة',
  'status.cand.interview': 'مقابلة',
  'status.cand.accepted': 'مقبول',
  'status.cand.rejected': 'مرفوض',
  'status.posting.active': 'نشط',
  'status.posting.paused': 'موقوف',
  'status.posting.closed': 'مغلق',

  'corp.clipboard.summary': 'تم نسخ ملخص الإعلان',
  'corp.inbox.title': 'الرسائل',
  'corp.inbox.mock1': 'عائشة: التقرير الأسبوعي جاهز',
  'corp.inbox.mock2': 'النظام: مراجعة مرشح جديدة',
  'corp.sort.title': 'ترتيب المرشحين',
  'corp.sort.match': 'درجة التطابق (من الأعلى إلى الأدنى)',
  'corp.sort.name': 'الاسم (أ-ي)',
  'corp.weekly.detail': 'طلبات الأسبوع',
  'corp.weekly.line': '{d}: {v} طلبًا',
  'corp.contact.mail': 'مسودة البريد جاهزة (تجريبي)',
  'corp.contact.phone': 'بدء المكالمة (تجريبي)',
  'corp.contact.cal': 'تم إنشاء دعوة التقويم (تجريبي)',
  'corp.cv.downloaded': 'تم نسخ رابط السيرة (تجريبي)',
  'corp.posting.menu': 'إجراءات الإعلان',
  'corp.posting.menu.edit': 'تعديل الإعلان',
  'corp.posting.menu.manage': 'إدارة الإعلان',
  'corp.posting.menu.share': 'نسخ الملخص',
  'corp.posting.menu.candidates': 'عرض المرشحين',
  'corp.preview.title': 'معاينة صفحة الشركة',
  'cand.not_found': 'المرشح غير موجود',

  'error.title': 'حدث خطأ ما',
};
