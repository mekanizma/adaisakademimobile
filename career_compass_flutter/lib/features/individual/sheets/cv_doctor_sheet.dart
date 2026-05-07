import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/providers/profile_provider.dart';
import 'cvs_sheet.dart';
import 'experiences_sheet.dart';
import 'skills_sheet.dart';

Future<void> showCvDoctorSheet(BuildContext context) => showProfileSheet<void>(
  context: context,
  child: _CvDoctorSheet(parentContext: context),
);

class _CvDoctorSheet extends ConsumerWidget {
  const _CvDoctorSheet({required this.parentContext});

  final BuildContext parentContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = Localizations.localeOf(context).languageCode;
    final profile = ref.watch(profileProvider);
    final analysis = _analyze(profile, l);

    return SheetScaffold(
      title: _title(l),
      subtitle: _subtitle(l),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.stethoscope, size: 18, color: c.primary),
                    const SizedBox(width: 8),
                    Text(
                      '${_scoreLabel(l)}: ${analysis.score}/100',
                      style: TextStyle(
                        color: c.foreground,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 9,
                    value: analysis.score / 100,
                    backgroundColor: c.secondary,
                    valueColor: AlwaysStoppedAnimation<Color>(_scoreColor(c, analysis.score)),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _scoreDesc(l, analysis.score),
                  style: TextStyle(color: c.mutedForeground, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _MetricRow(
            icon: LucideIcons.fileText,
            title: _cvMetric(l),
            value: '${profile.cvs.length}',
            ok: profile.cvs.isNotEmpty,
          ),
          _MetricRow(
            icon: LucideIcons.award,
            title: _skillsMetric(l),
            value: '${profile.skills.length}',
            ok: profile.skills.length >= 4,
          ),
          _MetricRow(
            icon: LucideIcons.briefcase,
            title: _expMetric(l),
            value: '${profile.experiences.length}',
            ok: profile.experiences.length >= 2,
          ),
          const SizedBox(height: 16),
          Text(
            _suggestions(l),
            style: TextStyle(color: c.foreground, fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...analysis.suggestions.map((s) => _SuggestionTile(text: s)),
          const SizedBox(height: 16),
          _ActionTile(
            icon: LucideIcons.fileUp,
            title: _ctaCv(l),
            onTap: () => _openNext(context, () => showCvsSheet(parentContext)),
          ),
          const SizedBox(height: 8),
          _ActionTile(
            icon: LucideIcons.award,
            title: _ctaSkill(l),
            onTap: () => _openNext(context, () => showSkillsSheet(parentContext)),
          ),
          const SizedBox(height: 8),
          _ActionTile(
            icon: LucideIcons.briefcaseBusiness,
            title: _ctaExp(l),
            onTap: () => _openNext(context, () => showExperiencesSheet(parentContext)),
          ),
        ],
      ),
    );
  }

  Future<void> _openNext(BuildContext context, Future<void> Function() openFn) async {
    Navigator.of(context).pop();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await openFn();
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.ok,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.mutedForeground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: c.foreground, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: TextStyle(color: c.foreground, fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Icon(
            ok ? LucideIcons.check : LucideIcons.circleAlert,
            size: 16,
            color: ok ? c.success : c.destructive,
          ),
        ],
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(LucideIcons.dot, size: 16, color: c.accent),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: c.mutedForeground, fontSize: 12, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: c.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: c.foreground, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 16, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}

class _DoctorAnalysis {
  const _DoctorAnalysis({required this.score, required this.suggestions});

  final int score;
  final List<String> suggestions;
}

_DoctorAnalysis _analyze(UserProfile profile, String l) {
  var score = 0;
  final suggestions = <String>[];

  if (profile.cvs.isNotEmpty) {
    score += 35;
  } else {
    suggestions.add(_sugCv(l));
  }

  final skillsCount = profile.skills.length;
  score += ((skillsCount / 4).clamp(0, 1) * 25).round();
  if (skillsCount < 4) {
    suggestions.add(_sugSkill(l));
  }

  final expCount = profile.experiences.length;
  score += ((expCount / 2).clamp(0, 1) * 25).round();
  if (expCount < 2) {
    suggestions.add(_sugExp(l));
  }

  final hasBasics =
      profile.name.trim().isNotEmpty &&
      profile.title.trim().isNotEmpty &&
      profile.location.trim().isNotEmpty;
  if (hasBasics) {
    score += 15;
  } else {
    suggestions.add(_sugBasics(l));
  }

  if (suggestions.isEmpty) {
    suggestions.add(_sugStrong(l));
  }

  return _DoctorAnalysis(score: score.clamp(0, 100), suggestions: suggestions);
}

Color _scoreColor(AppColors c, int score) {
  if (score >= 80) return c.success;
  if (score >= 60) return c.accent;
  return c.destructive;
}

String _title(String l) {
  switch (l) {
    case 'en':
      return 'CV Doctor';
    case 'es':
      return 'Doctor de CV';
    case 'fr':
      return 'Docteur CV';
    case 'ru':
      return 'CV Доктор';
    case 'ar':
      return 'طبيب السيرة الذاتية';
    default:
      return 'CV Doktoru';
  }
}

String _subtitle(String l) {
  switch (l) {
    case 'en':
      return 'Analyze your profile and improve your score';
    case 'es':
      return 'Analiza tu perfil y mejora tu puntuación';
    case 'fr':
      return 'Analyse ton profil et améliore ton score';
    case 'ru':
      return 'Проверь профиль и повысь свой балл';
    case 'ar':
      return 'حلل ملفك الشخصي وحسن نتيجتك';
    default:
      return 'Profilini analiz et puanını yükselt';
  }
}

String _scoreLabel(String l) {
  switch (l) {
    case 'en':
      return 'Profile Score';
    case 'es':
      return 'Puntuación del perfil';
    case 'fr':
      return 'Score du profil';
    case 'ru':
      return 'Оценка профиля';
    case 'ar':
      return 'درجة الملف الشخصي';
    default:
      return 'Profil Skoru';
  }
}

String _scoreDesc(String l, int score) {
  if (score >= 80) {
    switch (l) {
      case 'en':
        return 'Great! Your profile is highly ready for applications.';
      case 'es':
        return 'Excelente. Tu perfil está muy listo para postulaciones.';
      case 'fr':
        return 'Excellent. Ton profil est prêt pour les candidatures.';
      case 'ru':
        return 'Отлично. Профиль хорошо готов к откликам.';
      case 'ar':
        return 'ممتاز، ملفك جاهز جدًا للتقديم.';
      default:
        return 'Harika! Profilin başvurular için oldukça hazır.';
    }
  }
  if (score >= 60) {
    switch (l) {
      case 'en':
        return 'Good level. A few additions can strengthen your profile.';
      case 'es':
        return 'Buen nivel. Unos pocos ajustes lo harán más fuerte.';
      case 'fr':
        return 'Bon niveau. Quelques ajouts peuvent le renforcer.';
      case 'ru':
        return 'Хорошо. Пара улучшений сделают профиль сильнее.';
      case 'ar':
        return 'جيد، بعض الإضافات ستجعل الملف أقوى.';
      default:
        return 'İyi seviyede. Birkaç ekleme ile profilin daha da güçlenir.';
    }
  }
  switch (l) {
    case 'en':
      return 'Your profile needs improvement. Start with key missing fields.';
    case 'es':
      return 'Tu perfil necesita mejoras. Empieza con los campos faltantes.';
    case 'fr':
      return 'Ton profil a besoin d’amélioration. Commence par les manques.';
    case 'ru':
      return 'Профиль стоит усилить. Начни с ключевых пробелов.';
    case 'ar':
      return 'ملفك يحتاج تحسينًا. ابدأ بالحقول الأساسية الناقصة.';
    default:
      return 'Profilin geliştirilmeli. Önce temel eksik alanları tamamla.';
  }
}

String _cvMetric(String l) {
  switch (l) {
    case 'en':
      return 'CV Count';
    case 'es':
      return 'Cantidad de CV';
    case 'fr':
      return 'Nombre de CV';
    case 'ru':
      return 'Количество CV';
    case 'ar':
      return 'عدد السير الذاتية';
    default:
      return 'CV Sayısı';
  }
}

String _skillsMetric(String l) {
  switch (l) {
    case 'en':
      return 'Skills (target: 4+)';
    case 'es':
      return 'Habilidades (objetivo: 4+)';
    case 'fr':
      return 'Compétences (cible: 4+)';
    case 'ru':
      return 'Навыки (цель: 4+)';
    case 'ar':
      return 'المهارات (الهدف: 4+)';
    default:
      return 'Yetenekler (hedef: 4+)';
  }
}

String _expMetric(String l) {
  switch (l) {
    case 'en':
      return 'Experiences (target: 2+)';
    case 'es':
      return 'Experiencia (objetivo: 2+)';
    case 'fr':
      return 'Expériences (cible: 2+)';
    case 'ru':
      return 'Опыт (цель: 2+)';
    case 'ar':
      return 'الخبرات (الهدف: 2+)';
    default:
      return 'Deneyimler (hedef: 2+)';
  }
}

String _suggestions(String l) {
  switch (l) {
    case 'en':
      return 'Suggestions';
    case 'es':
      return 'Sugerencias';
    case 'fr':
      return 'Suggestions';
    case 'ru':
      return 'Рекомендации';
    case 'ar':
      return 'الاقتراحات';
    default:
      return 'Öneriler';
  }
}

String _ctaCv(String l) {
  switch (l) {
    case 'en':
      return 'Manage CVs';
    case 'es':
      return 'Gestionar CV';
    case 'fr':
      return 'Gérer les CV';
    case 'ru':
      return 'Управление CV';
    case 'ar':
      return 'إدارة السيرة الذاتية';
    default:
      return 'CV Yönetimine Git';
  }
}

String _ctaSkill(String l) {
  switch (l) {
    case 'en':
      return 'Improve Skills';
    case 'es':
      return 'Mejorar habilidades';
    case 'fr':
      return 'Améliorer les compétences';
    case 'ru':
      return 'Прокачать навыки';
    case 'ar':
      return 'تحسين المهارات';
    default:
      return 'Yetenekleri Geliştir';
  }
}

String _ctaExp(String l) {
  switch (l) {
    case 'en':
      return 'Add Experience';
    case 'es':
      return 'Agregar experiencia';
    case 'fr':
      return 'Ajouter une expérience';
    case 'ru':
      return 'Добавить опыт';
    case 'ar':
      return 'إضافة خبرة';
    default:
      return 'Deneyim Ekle';
  }
}

String _sugCv(String l) {
  switch (l) {
    case 'en':
      return 'Upload at least one up-to-date CV (PDF recommended).';
    case 'es':
      return 'Sube al menos un CV actualizado (se recomienda PDF).';
    case 'fr':
      return 'Ajoute au moins un CV à jour (PDF conseillé).';
    case 'ru':
      return 'Загрузи хотя бы одно актуальное CV (лучше PDF).';
    case 'ar':
      return 'ارفع سيرة ذاتية محدثة واحدة على الأقل (يفضل PDF).';
    default:
      return 'En az bir güncel CV yükle (PDF önerilir).';
  }
}

String _sugSkill(String l) {
  switch (l) {
    case 'en':
      return 'Complete your skills to 4+ (e.g. Flutter, Dart, UI/UX).';
    case 'es':
      return 'Completa tus habilidades a 4+ (ej. Flutter, Dart, UI/UX).';
    case 'fr':
      return 'Complète tes compétences à 4+ (ex. Flutter, Dart, UI/UX).';
    case 'ru':
      return 'Добавь навыки до 4+ (например Flutter, Dart, UI/UX).';
    case 'ar':
      return 'أكمل مهاراتك إلى 4+ (مثل Flutter وDart وUI/UX).';
    default:
      return 'Yeteneklerini 4+ olacak şekilde tamamla (ör. Flutter, Dart, UI/UX).';
  }
}

String _sugExp(String l) {
  switch (l) {
    case 'en':
      return 'Add at least 2 experience entries with role/date details.';
    case 'es':
      return 'Agrega al menos 2 experiencias con rol y fechas.';
    case 'fr':
      return 'Ajoute au moins 2 expériences avec rôle et dates.';
    case 'ru':
      return 'Добавь минимум 2 записи опыта с ролью и датами.';
    case 'ar':
      return 'أضف خبرتين على الأقل مع تفاصيل الدور والتواريخ.';
    default:
      return 'En az 2 deneyim girdisi ekle; tarih ve rol detaylarını yaz.';
  }
}

String _sugBasics(String l) {
  switch (l) {
    case 'en':
      return 'Fill in core profile fields completely (name, title, location).';
    case 'es':
      return 'Completa los campos básicos del perfil (nombre, título, ubicación).';
    case 'fr':
      return 'Renseigne les infos de base (nom, titre, localisation).';
    case 'ru':
      return 'Заполни базовые поля профиля (имя, должность, локация).';
    case 'ar':
      return 'أكمل الحقول الأساسية للملف (الاسم، المسمى، الموقع).';
    default:
      return 'Profil temel bilgilerini (ad, unvan, konum) eksiksiz doldur.';
  }
}

String _sugStrong(String l) {
  switch (l) {
    case 'en':
      return 'Your profile looks strong. Keep CV keywords aligned with target roles.';
    case 'es':
      return 'Tu perfil se ve fuerte. Mantén palabras clave alineadas al rol objetivo.';
    case 'fr':
      return 'Ton profil est solide. Garde des mots-clés adaptés au poste visé.';
    case 'ru':
      return 'Профиль выглядит сильным. Держи ключевые слова под целевую роль.';
    case 'ar':
      return 'ملفك قوي. حافظ على كلمات مفتاحية مناسبة للوظيفة المستهدفة.';
    default:
      return 'Profilin güçlü görünüyor. CV içerik dilini role özel anahtar kelimelerle güncel tut.';
  }
}
