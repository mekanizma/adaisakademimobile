import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/animations/app_animations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';

enum OnboardingVisualType { constellation, pipeline, trustCore }

class OnboardingPremiumVisual extends StatelessWidget {
  const OnboardingPremiumVisual({super.key, required this.type});

  final OnboardingVisualType type;

  @override
  Widget build(BuildContext context) {
    return FloatAnimation(
      amplitude: 5,
      duration: const Duration(milliseconds: 3800),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            gradient: AppGradients.accent(context.c),
            boxShadow: [
              BoxShadow(
                color: context.c.accent.withValues(alpha: 0.14),
                blurRadius: 34,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(1.2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: ColoredBox(
                  color: context.c.card.withValues(alpha: 0.86),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: switch (type) {
                      OnboardingVisualType.constellation =>
                        const _ConstellationScene(),
                      OnboardingVisualType.pipeline => const _PipelineScene(),
                      OnboardingVisualType.trustCore => const _TrustCoreScene(),
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConstellationScene extends StatefulWidget {
  const _ConstellationScene();

  @override
  State<_ConstellationScene> createState() => _ConstellationSceneState();
}

class _ConstellationSceneState extends State<_ConstellationScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = Localizations.localeOf(context).languageCode;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final glowShift = (math.sin(t * math.pi * 2) * 0.5) + 0.5;
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    colors: [
                      c.background.withValues(alpha: 0.96),
                      c.secondary.withValues(alpha: 0.84),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: -26,
              top: -20,
              child: _AmbientOrb(
                size: 108,
                color: c.accent.withValues(alpha: 0.22 + glowShift * 0.12),
              ),
            ),
            Positioned(
              right: -18,
              bottom: -22,
              child: _AmbientOrb(
                size: 112,
                color: c.success.withValues(alpha: 0.16 + glowShift * 0.08),
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.02),
              child: Transform.translate(
                offset: Offset(math.sin(t * math.pi * 2) * 4, 0),
                child: _GlassPanel(
                  width: 226,
                  height: 178,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxHeight < 155;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: compact ? 8 : 10,
                                height: compact ? 8 : 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c.success,
                                ),
                              ),
                              SizedBox(width: compact ? 6 : 8),
                              Expanded(
                                child: Text(
                                  _onboardingText(
                                    l,
                                    tr: 'Yetenek Sinyali',
                                    en: 'Talent Signal',
                                    es: 'Senal de Talento',
                                    fr: 'Signal Talent',
                                    ru: 'Сигнал таланта',
                                    ar: 'إشارة المواهب',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.foreground,
                                    fontSize: compact ? 11 : 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Icon(
                                LucideIcons.sparkles,
                                size: compact ? 12 : 14,
                                color: c.accent,
                              ),
                            ],
                          ),
                          SizedBox(height: compact ? 8 : 12),
                          _MetricRail(
                            label: _onboardingText(
                              l,
                              tr: 'Eşleşme Kalitesi',
                              en: 'Match Quality',
                              es: 'Calidad de Coincidencia',
                              fr: 'Qualite de Correspondance',
                              ru: 'Качество совпадения',
                              ar: 'جودة المطابقة',
                            ),
                            value: 0.84 + (math.sin(t * math.pi * 2) * 0.04),
                            accent: c.accent,
                          ),
                          SizedBox(height: compact ? 6 : 8),
                          _MetricRail(
                            label: _onboardingText(
                              l,
                              tr: 'Aktif Başvuru',
                              en: 'Active Applications',
                              es: 'Solicitudes Activas',
                              fr: 'Candidatures Actives',
                              ru: 'Активные заявки',
                              ar: 'طلبات نشطة',
                            ),
                            value: 0.62 + (math.cos(t * math.pi * 2) * 0.05),
                            accent: c.warning,
                          ),
                          SizedBox(height: compact ? 6 : 10),
                          if (compact)
                            const _MiniStatPill(label: '12B+', hint: 'Aday')
                          else
                            const Row(
                              children: [
                                _MiniStatPill(label: '12B+', hint: 'Aday'),
                                SizedBox(width: 8),
                                _MiniStatPill(label: '<2dk', hint: 'Süre'),
                              ],
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.82),
              child: _GlassCaption(
                text: _smartMatchingLabel(l),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PipelineScene extends StatefulWidget {
  const _PipelineScene();

  @override
  State<_PipelineScene> createState() => _PipelineSceneState();
}

class _PipelineSceneState extends State<_PipelineScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = Localizations.localeOf(context).languageCode;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final wave = Curves.easeInOut.transform(_controller.value);
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    colors: [
                      c.background.withValues(alpha: 0.98),
                      c.secondary.withValues(alpha: 0.84),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _PipelineTrackPainter(
                  progress: wave,
                  color: c.accent.withValues(alpha: 0.42),
                  rail: c.border.withValues(alpha: 0.55),
                ),
              ),
            ),
            Align(
              alignment: Alignment(-0.68, -0.42),
              child: _FlowCard(
                icon: LucideIcons.userRoundPen,
                label: 'Profil',
                accent: c.accent,
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.0),
              child: _FlowCard(
                icon: LucideIcons.send,
                label: 'Basvuru',
                accent: c.warning,
              ),
            ),
            Align(
              alignment: const Alignment(0.68, 0.42),
              child: _FlowCard(
                icon: LucideIcons.badgeCheck,
                label: 'Onay',
                accent: c.success,
              ),
            ),
            Align(
              alignment: Alignment(-0.68 + (wave * 1.36), -0.42 + (wave * 0.84)),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accent.withValues(alpha: 0.28),
                  border: Border.all(color: c.accent.withValues(alpha: 0.52)),
                ),
                child: Icon(LucideIcons.sparkles, size: 14, color: c.accent),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.78),
              child: _GlassCaption(
                text: _onboardingText(
                  l,
                  tr: 'Sürtünmesiz başvuru akışı',
                  en: 'Low friction application flow',
                  es: 'Flujo de solicitud fluido',
                  fr: 'Parcours de candidature fluide',
                  ru: 'Плавный процесс отклика',
                  ar: 'تدفق تقديم سلس',
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TrustCoreScene extends StatefulWidget {
  const _TrustCoreScene();

  @override
  State<_TrustCoreScene> createState() => _TrustCoreSceneState();
}

class _TrustCoreSceneState extends State<_TrustCoreScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = Localizations.localeOf(context).languageCode;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final pulse = 0.2 + (0.2 * math.sin(_controller.value * math.pi * 2));
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    colors: [
                      c.secondary.withValues(alpha: 0.96),
                      c.background.withValues(alpha: 0.9),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.72),
              child: Container(
                width: 140,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: c.card.withValues(alpha: 0.78),
                  border: Border.all(color: c.border),
                ),
                alignment: Alignment.center,
                child: Text(
                  _onboardingText(
                    l,
                    tr: 'Güvenlik Katmanı',
                    en: 'Security Layer',
                    es: 'Capa de Seguridad',
                    fr: 'Couche de Securite',
                    ru: 'Слой безопасности',
                    ar: 'طبقة الأمان',
                  ),
                  style: TextStyle(
                    color: c.foreground,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Center(
              child: Container(
                width: 154,
                height: 154,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      c.accent.withValues(alpha: 0.2 + pulse),
                      c.primary.withValues(alpha: 0.12),
                    ],
                  ),
                  border: Border.all(color: c.accent.withValues(alpha: 0.48)),
                  boxShadow: [
                    BoxShadow(
                      color: c.accent.withValues(alpha: 0.24 + pulse),
                      blurRadius: 26,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 106,
                    height: 106,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      color: c.card.withValues(alpha: 0.86),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.shieldCheck, color: c.accent, size: 30),
                        const SizedBox(height: 4),
                        Text(
                          _onboardingText(
                            l,
                            tr: 'Kasa',
                            en: 'Vault',
                            es: 'Boveda',
                            fr: 'Coffre',
                            ru: 'Хранилище',
                            ar: 'خزنة',
                          ),
                          style: TextStyle(
                            color: c.foreground,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.54),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SecurityChip(
                    icon: LucideIcons.scanFace,
                    label: _onboardingText(
                      l,
                      tr: 'Kimlik',
                      en: 'Identity',
                      es: 'Identidad',
                      fr: 'Identite',
                      ru: 'Личность',
                      ar: 'الهوية',
                    ),
                    tint: c.accent,
                  ),
                  const SizedBox(width: 8),
                  _SecurityChip(
                    icon: LucideIcons.lockKeyhole,
                    label: _onboardingText(
                      l,
                      tr: 'Token',
                      en: 'Token',
                      es: 'Token',
                      fr: 'Jeton',
                      ru: 'Токен',
                      ar: 'رمز',
                    ),
                    tint: c.success,
                  ),
                  const SizedBox(width: 8),
                  _SecurityChip(
                    icon: LucideIcons.badgeCheck,
                    label: _onboardingText(
                      l,
                      tr: 'Doğrula',
                      en: 'Verify',
                      es: 'Verificar',
                      fr: 'Verifier',
                      ru: 'Проверить',
                      ar: 'تحقق',
                    ),
                    tint: c.warning,
                  ),
                ],
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.82),
              child: Text(
                _onboardingText(
                  l,
                  tr: 'Kurumsal seviyede güvenli doğrulama',
                  en: 'Enterprise grade secure verification',
                  es: 'Verificacion segura de nivel empresarial',
                  fr: 'Verification securisee niveau entreprise',
                  ru: 'Корпоративная безопасная верификация',
                  ar: 'تحقق آمن بمستوى المؤسسات',
                ),
                style: TextStyle(
                  color: c.mutedForeground,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 34,
              child: Text(
                'AES',
                style: TextStyle(
                  color: c.mutedForeground.withValues(alpha: 0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Positioned(
              right: 16,
              top: 18,
              child: Text(
                'SOC2',
                style: TextStyle(
                  color: c.mutedForeground.withValues(alpha: 0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.width,
    required this.height,
    required this.child,
  });

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: c.card.withValues(alpha: 0.78),
            border: Border.all(color: c.border),
            boxShadow: [
              BoxShadow(
                color: c.background.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _MetricRail extends StatelessWidget {
  const _MetricRail({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final double value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final safeValue = value.clamp(0, 1).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: c.mutedForeground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              '${(safeValue * 100).round()}%',
              style: TextStyle(
                color: c.foreground,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 6,
            color: c.secondary,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: safeValue,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [accent.withValues(alpha: 0.82), accent],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SecurityChip extends StatelessWidget {
  const _SecurityChip({
    required this.icon,
    required this.label,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: c.card.withValues(alpha: 0.8),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: tint),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: c.foreground,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}


class _FlowCard extends StatelessWidget {
  const _FlowCard({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: c.card.withValues(alpha: 0.9),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: c.background.withValues(alpha: 0.14),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: accent),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _GlassCaption extends StatelessWidget {
  const _GlassCaption({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: c.background.withValues(alpha: 0.55),
            border: Border.all(color: c.border),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: c.foreground,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}


class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _MiniStatPill extends StatelessWidget {
  const _MiniStatPill({required this.label, required this.hint});

  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = Localizations.localeOf(context).languageCode;
    final localizedHint = switch (hint) {
      'Aday' => _onboardingText(
        l,
        tr: 'Aday',
        en: 'Candidate',
        es: 'Candidato',
        fr: 'Candidat',
        ru: 'Кандидат',
        ar: 'مرشح',
      ),
      'Süre' => _onboardingText(
        l,
        tr: 'Süre',
        en: 'Duration',
        es: 'Duracion',
        fr: 'Duree',
        ru: 'Длительность',
        ar: 'المدة',
      ),
      _ => hint,
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: c.background.withValues(alpha: 0.5),
            border: Border.all(color: c.border),
            borderRadius: BorderRadius.circular(999),
          ),
          child: RichText(
            text: TextSpan(
              style: TextStyle(color: c.foreground),
              children: [
                TextSpan(
                  text: '$label ',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
                ),
                TextSpan(
                  text: localizedHint,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                    color: c.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _onboardingText(
  String languageCode, {
  required String tr,
  required String en,
  String? es,
  String? fr,
  String? ru,
  String? ar,
}) {
  switch (languageCode) {
    case 'en':
      return en;
    case 'es':
      return es ?? en;
    case 'fr':
      return fr ?? en;
    case 'ru':
      return ru ?? en;
    case 'ar':
      return ar ?? en;
    default:
      return tr;
  }
}

String _smartMatchingLabel(String languageCode) {
  switch (languageCode) {
    case 'en':
      return 'Smart matching';
    case 'es':
      return 'Emparejamiento inteligente';
    case 'fr':
      return 'Correspondance intelligente';
    case 'ru':
      return 'Умное сопоставление';
    case 'ar':
      return 'مطابقة ذكية';
    case 'tr':
    default:
      return 'Akıllı eşleşme';
  }
}

class _PipelineTrackPainter extends CustomPainter {
  const _PipelineTrackPainter({
    required this.progress,
    required this.color,
    required this.rail,
  });

  final double progress;
  final Color color;
  final Color rail;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width * 0.18, size.height * 0.3);
    final mid = Offset(size.width * 0.5, size.height * 0.5);
    final end = Offset(size.width * 0.82, size.height * 0.7);
    final base = Paint()
      ..color = rail
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
    canvas.drawPath(path, base);

    // Smoothly reveal path for "flowing progress" feeling.
    final metric = path.computeMetrics().first;
    final activePath = metric.extractPath(0, metric.length * progress);
    canvas.drawPath(activePath, active);
  }

  @override
  bool shouldRepaint(covariant _PipelineTrackPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.rail != rail;
  }
}
