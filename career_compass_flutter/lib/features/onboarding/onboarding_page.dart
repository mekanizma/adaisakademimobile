import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/animations/app_animations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_shell.dart';
import '../../data/models/user_profile.dart';
import '../../data/providers/locale_provider.dart';
import '../../l10n/app_strings.dart';
import 'widgets/onboarding_premium_visuals.dart';

class _Slide {
  const _Slide({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.visualType,
  });
  final String eyebrow;
  final String title;
  final String description;
  final _SlideVisualType visualType;
}

enum _SlideVisualType { hero, steps, trust }

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  void _goNext(List<_Slide> slides) {
    if (_index < slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: const Cubic(0.4, 0, 0.2, 1),
      );
    } else {
      context.push('/login');
    }
  }

  void _skip() => context.push('/login');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final strings = AppStrings.of(context);
    final locale = ref.watch(localeProvider);
    final l = locale.languageCode;
    final slides = _slidesFor(locale.languageCode);
    final currentLang = AppStrings.languageFromLocale(locale);
    final langItems = [
      _LangItem(
        lang: AppLanguage.tr,
        label: strings.langTr,
        flag: 'TR',
        locale: const Locale('tr'),
      ),
      _LangItem(
        lang: AppLanguage.en,
        label: strings.langEn,
        flag: 'EN',
        locale: const Locale('en'),
      ),
      _LangItem(
        lang: AppLanguage.es,
        label: strings.langEs,
        flag: 'ES',
        locale: const Locale('es'),
      ),
      _LangItem(
        lang: AppLanguage.fr,
        label: strings.langFr,
        flag: 'FR',
        locale: const Locale('fr'),
      ),
      _LangItem(
        lang: AppLanguage.ru,
        label: strings.langRu,
        flag: 'RU',
        locale: const Locale('ru'),
      ),
      _LangItem(
        lang: AppLanguage.ar,
        label: strings.langAr,
        flag: 'AR',
        locale: const Locale('ar'),
      ),
    ];

    return AppShell(
      child: Container(
        decoration: BoxDecoration(gradient: AppGradients.hero(c)),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Row(
                  children: [
                    AppLogoMark(iconSize: 24, fontSize: 18, color: c.primary),
                    const Spacer(),
                    PopupMenuButton<_LangItem>(
                      tooltip: strings.settingsLanguage,
                      onSelected: (item) {
                        ref.read(localeProvider.notifier).set(item.locale);
                      },
                      itemBuilder: (_) => langItems
                          .map(
                            (item) => PopupMenuItem<_LangItem>(
                              value: item,
                              child: Row(
                                children: [
                                  Text(
                                    item.flag,
                                    style: TextStyle(
                                      color: c.foreground,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item.label,
                                      style: TextStyle(
                                        color: c.foreground,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  if (item.lang == currentLang)
                                    Icon(
                                      LucideIcons.check,
                                      size: 14,
                                      color: c.accent,
                                    ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.languages,
                              size: 16,
                              color: c.mutedForeground,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              langItems
                                  .firstWhere((e) => e.lang == currentLang)
                                  .flag,
                              style: TextStyle(
                                color: c.mutedForeground,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: _skip,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Text(
                          _onboardingActionText(
                            l,
                            tr: 'Atla',
                            en: 'Skip',
                            es: 'Saltar',
                            fr: 'Passer',
                            ru: 'Пропустить',
                            ar: 'تخطي',
                          ),
                          style: TextStyle(
                            color: c.mutedForeground,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (_, i) {
                    final slide = slides[i];
                    return _SlideView(slide: slide, key: ValueKey(i));
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(slides.length, (i) {
                    final active = i == _index;
                    return GestureDetector(
                      onTap: () => _controller.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 320),
                        curve: const Cubic(0.4, 0, 0.2, 1),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: active ? 32 : 8,
                        decoration: BoxDecoration(
                          color: active ? c.primary : c.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: AppButton(
                  variant: AppButtonVariant.hero,
                  size: AppButtonSize.xl,
                  label: _index == slides.length - 1
                      ? _onboardingActionText(
                          l,
                          tr: 'Hemen Başla',
                          en: 'Get Started',
                          es: 'Comenzar',
                          fr: 'Commencer',
                          ru: 'Начать',
                          ar: 'ابدأ الآن',
                        )
                      : _onboardingActionText(
                          l,
                          tr: 'Devam Et',
                          en: 'Continue',
                          es: 'Continuar',
                          fr: 'Continuer',
                          ru: 'Далее',
                          ar: 'متابعة',
                        ),
                  trailingIcon: Icon(
                    _index == slides.length - 1
                        ? LucideIcons.arrowRight
                        : LucideIcons.chevronRight,
                  ),
                  onPressed: () => _goNext(slides),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _onboardingActionText(
  String languageCode, {
  required String tr,
  required String en,
  required String es,
  required String fr,
  required String ru,
  required String ar,
}) {
  switch (languageCode) {
    case 'en':
      return en;
    case 'es':
      return es;
    case 'fr':
      return fr;
    case 'ru':
      return ru;
    case 'ar':
      return ar;
    case 'tr':
    default:
      return tr;
  }
}

class _LangItem {
  const _LangItem({
    required this.lang,
    required this.label,
    required this.flag,
    required this.locale,
  });
  final AppLanguage lang;
  final String label;
  final String flag;
  final Locale locale;
}

List<_Slide> _slidesFor(String languageCode) {
  switch (languageCode) {
    case 'en':
      return const [
        _Slide(
          eyebrow: 'Ada Is Akademi',
          title: 'Discover jobs and start working fast',
          description:
              'Students and employers match instantly on one platform. Track daily opportunities from one app.',
          visualType: _SlideVisualType.hero,
        ),
        _Slide(
          eyebrow: 'Three Steps',
          title: 'Complete profile, apply fast, get approved',
          description:
              'Turn hiring from candidate to onboarding into a mobile-first and trackable flow.',
          visualType: _SlideVisualType.steps,
        ),
        _Slide(
          eyebrow: 'Operational Power',
          title: 'Not only beautiful, also secure and measurable',
          description:
              'Manage modern hiring with smart matching, secure flows, and two-sided value.',
          visualType: _SlideVisualType.trust,
        ),
      ];
    case 'es':
      return const [
        _Slide(
          eyebrow: 'Ada Is Akademi',
          title: 'Descubre empleos y empieza a trabajar rapido',
          description:
              'Estudiantes y empleadores se conectan al instante en una sola plataforma.',
          visualType: _SlideVisualType.hero,
        ),
        _Slide(
          eyebrow: 'Tres Pasos',
          title: 'Completa perfil, postula rapido, recibe aprobacion',
          description:
              'Convierte todo el proceso de contratacion en un flujo movil y trazable.',
          visualType: _SlideVisualType.steps,
        ),
        _Slide(
          eyebrow: 'Poder Operativo',
          title: 'No solo bonito, tambien seguro y medible',
          description:
              'Gestiona contrataciones modernas con emparejamiento inteligente y seguridad.',
          visualType: _SlideVisualType.trust,
        ),
      ];
    case 'fr':
      return const [
        _Slide(
          eyebrow: 'Ada Is Akademi',
          title: 'Decouvre des offres et commence vite',
          description:
              'Etudiants et employeurs se rencontrent instantanement sur une seule plateforme.',
          visualType: _SlideVisualType.hero,
        ),
        _Slide(
          eyebrow: 'Trois Etapes',
          title: 'Complete le profil, postule vite, sois valide',
          description:
              'Transforme le recrutement en un parcours mobile, fluide et mesurable.',
          visualType: _SlideVisualType.steps,
        ),
        _Slide(
          eyebrow: 'Puissance Operationnelle',
          title: 'Pas seulement beau, aussi sur et mesurable',
          description:
              'Gere le recrutement moderne avec matching intelligent et securite.',
          visualType: _SlideVisualType.trust,
        ),
      ];
    case 'ru':
      return const [
        _Slide(
          eyebrow: 'Ada Is Akademi',
          title: 'Naidi vakansii i nachni rabotat bystro',
          description:
              'Studenty i rabotodateli mgnovenno sovpadayut na odnoi platforme.',
          visualType: _SlideVisualType.hero,
        ),
        _Slide(
          eyebrow: 'Tri Shaga',
          title: 'Zapolni profil, otkliknis bystro, poluchi odobrenie',
          description:
              'Prevrashchai naim v mobilnyi i prozrachnyi process ot klik do starta.',
          visualType: _SlideVisualType.steps,
        ),
        _Slide(
          eyebrow: 'Operatsionnaya Sila',
          title: 'Ne tolko krasivo, no i bezopasno i izmerimo',
          description:
              'Upravlyai sovremennym naimom s umnym matchingom i bezopasnostyu.',
          visualType: _SlideVisualType.trust,
        ),
      ];
    case 'ar':
      return const [
        _Slide(
          eyebrow: 'Ada Is Akademi',
          title: 'Iktashif alwazayif wabda alamal bisur a',
          description:
              'Yaltaqi altullab wa arbab alamal fawran fi manssa wahida.',
          visualType: _SlideVisualType.hero,
        ),
        _Slide(
          eyebrow: 'Thalath Khatawat',
          title: 'Akmil milafak, qadim bisur a, wa ibda',
          description:
              'Hawwil masar altawzif ila tajriba mahmuliya sahla wa qabila littatabbu.',
          visualType: _SlideVisualType.steps,
        ),
        _Slide(
          eyebrow: 'Quwa Tashghiliya',
          title: 'Laysat jamila faqat, bal amina wa maqasa',
          description:
              'Ader altawzif alhadith bimutabaqa dhakiya wa tadfuq amn.',
          visualType: _SlideVisualType.trust,
        ),
      ];
    case 'tr':
    default:
      return const [
        _Slide(
          eyebrow: 'Ada İş Akademi',
          title: 'İş ilanlarını keşfet, hemen çalışmaya başla',
          description:
              'Öğrenciler ve işverenler aynı platformda anında eşleşsin. Günlük fırsatları tek uygulamada takip et.',
          visualType: _SlideVisualType.hero,
        ),
        _Slide(
          eyebrow: 'Üç Adımda',
          title: 'Profilini tamamla, hızlı başvur, onaylan ve başla',
          description:
              'Adaydan işe alıma tüm süreci mobil odaklı, izlenebilir ve düşük sürtünmeli bir deneyime dönüştür.',
          visualType: _SlideVisualType.steps,
        ),
        _Slide(
          eyebrow: 'Operasyonel Güç',
          title: 'Sadece güzel değil, güvenli ve ölçülebilir',
          description:
              'Akıllı eşleşme, güvenli süreç ve iki taraflı değer ile modern işe alım akışlarını yönet.',
          visualType: _SlideVisualType.trust,
        ),
      ];
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({super.key, required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 420 ? 32.0 : 24.0;
        return Padding(
          padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: OnboardingPremiumVisual(
                      type: switch (slide.visualType) {
                        _SlideVisualType.hero =>
                          OnboardingVisualType.constellation,
                        _SlideVisualType.steps => OnboardingVisualType.pipeline,
                        _SlideVisualType.trust =>
                          OnboardingVisualType.trustCore,
                      },
                    ).appScaleIn(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Column(
                key: ValueKey('text-${slide.title}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slide.eyebrow.toUpperCase(),
                    style: TextStyle(
                      color: c.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    slide.title,
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    slide.description,
                    style: TextStyle(
                      color: c.mutedForeground,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ).appFadeIn(),
            ],
          ),
        );
      },
    );
  }
}
