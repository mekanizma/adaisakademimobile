import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/providers/company_profile_provider.dart';
import '../../../data/providers/locale_provider.dart';
import '../../../data/providers/theme_mode_provider.dart';
import '../../../l10n/app_strings.dart';

Future<void> showCorporateSettingsSheet(BuildContext context) =>
    showProfileSheet<void>(
      context: context,
      child: const _CorporateSettingsSheet(),
    );

class _CorporateSettingsSheet extends ConsumerWidget {
  const _CorporateSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = AppStrings.of(context);
    final settings = ref.watch(companyProfileProvider).settings;
    final themeMode = ref.watch(themeModeProvider);
    final notifier = ref.read(companyProfileProvider.notifier);
    final currentLang = AppStrings.languageFromLocale(
      ref.watch(localeProvider),
    );

    void setLang(AppLanguage v) {
      ref.read(localeProvider.notifier).set(AppStrings.localeFromLanguage(v));
    }

    return SheetScaffold(
      title: s.settingsTitle,
      subtitle: s.settingsSubtitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Section(s.settingsAppearance),
            const SizedBox(height: 10),
            _SegmentRow<ThemeMode>(
              value: themeMode,
              items: [
                _Seg(
                  ThemeMode.system,
                  s.themeSystem,
                  LucideIcons.monitorSmartphone,
                ),
                _Seg(ThemeMode.light, s.themeLight, LucideIcons.sun),
                _Seg(ThemeMode.dark, s.themeDark, LucideIcons.moon),
              ],
              onChanged: (v) => ref.read(themeModeProvider.notifier).set(v),
            ),
            const SizedBox(height: 24),
            _Section(s.settingsLanguage),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _LangChip(
                  label: s.langTr,
                  selected: currentLang == AppLanguage.tr,
                  onTap: () => setLang(AppLanguage.tr),
                ),
                _LangChip(
                  label: s.langEn,
                  selected: currentLang == AppLanguage.en,
                  onTap: () => setLang(AppLanguage.en),
                ),
                _LangChip(
                  label: s.langEs,
                  selected: currentLang == AppLanguage.es,
                  onTap: () => setLang(AppLanguage.es),
                ),
                _LangChip(
                  label: s.langFr,
                  selected: currentLang == AppLanguage.fr,
                  onTap: () => setLang(AppLanguage.fr),
                ),
                _LangChip(
                  label: s.langRu,
                  selected: currentLang == AppLanguage.ru,
                  onTap: () => setLang(AppLanguage.ru),
                ),
                _LangChip(
                  label: s.langAr,
                  selected: currentLang == AppLanguage.ar,
                  onTap: () => setLang(AppLanguage.ar),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Section(s.settingsNotifications),
            const SizedBox(height: 10),
            _ToggleTile(
              icon: LucideIcons.users,
              title: 'Yeni başvuru',
              description: 'Aday başvurduğunda anında bildirim',
              value: settings.newApplicationNotifs,
              onChanged: (v) => notifier.updateSettings(
                settings.copyWith(newApplicationNotifs: v),
              ),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.messageSquare,
              title: 'Aday mesajları',
              description: 'Adaylar mesaj gönderdiğinde',
              value: settings.candidateMessageNotifs,
              onChanged: (v) => notifier.updateSettings(
                settings.copyWith(candidateMessageNotifs: v),
              ),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.refreshCcw,
              title: 'Sistem güncellemeleri',
              description: 'Yeni özellikler ve iyileştirmeler',
              value: settings.systemUpdates,
              onChanged: (v) =>
                  notifier.updateSettings(settings.copyWith(systemUpdates: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.chartBar,
              title: 'Haftalık rapor',
              description: 'Pazartesi sabahı performans özeti',
              value: settings.weeklyReport,
              onChanged: (v) =>
                  notifier.updateSettings(settings.copyWith(weeklyReport: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.megaphone,
              title: 'Pazarlama e-postaları',
              value: settings.marketing,
              onChanged: (v) =>
                  notifier.updateSettings(settings.copyWith(marketing: v)),
            ),
            const SizedBox(height: 24),
            _Section(s.settingsLegal),
            const SizedBox(height: 10),
            _LinkRow(
              icon: LucideIcons.fileText,
              title: 'Kullanım Şartları',
              onTap: () => AppToast.info(context, 'Kullanım şartları yakında'),
            ),
            const SizedBox(height: 8),
            _LinkRow(
              icon: LucideIcons.shieldCheck,
              title: 'Gizlilik Politikası',
              onTap: () =>
                  AppToast.info(context, 'Gizlilik politikası yakında'),
            ),
            const SizedBox(height: 8),
            _LinkRow(
              icon: LucideIcons.info,
              title: 'Hakkında',
              trailing: 'v1.0.0',
              onTap: () => AppToast.info(context, 'Ada İş Akademi • v1.0.0'),
            ),
            const SizedBox(height: 24),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppLogo(size: 14, color: c.mutedForeground),
                  const SizedBox(width: 6),
                  Text(
                    'Ada İş Akademi Business · v1.0.0',
                    style: TextStyle(color: c.mutedForeground, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.secondary,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? c.primary : c.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? c.primaryForeground : c.foreground,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Text(
      text,
      style: TextStyle(
        color: c.mutedForeground,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _Seg<T> {
  const _Seg(this.value, this.label, this.icon);
  final T value;
  final String label;
  final IconData icon;
}

class _SegmentRow<T> extends StatelessWidget {
  const _SegmentRow({
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final T value;
  final List<_Seg<T>> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.secondary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: items.map((it) {
          final selected = it.value == value;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(it.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? c.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  children: [
                    Icon(
                      it.icon,
                      size: 16,
                      color: selected ? c.primary : c.mutedForeground,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      it.label,
                      style: TextStyle(
                        color: selected ? c.foreground : c.mutedForeground,
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    this.description,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: c.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      description!,
                      style: TextStyle(
                        color: c.mutedForeground,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Switch.adaptive(
              value: value,
              activeThumbColor: Colors.white,
              activeTrackColor: c.primary,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });
  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: c.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailing != null) ...[
              Text(
                trailing!,
                style: TextStyle(color: c.mutedForeground, fontSize: 12),
              ),
              const SizedBox(width: 8),
            ],
            Icon(LucideIcons.chevronRight, size: 16, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}
