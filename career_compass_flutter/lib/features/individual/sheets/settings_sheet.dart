import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/providers/locale_provider.dart';
import '../../../data/providers/profile_provider.dart';
import '../../../data/providers/theme_mode_provider.dart';
import '../../../l10n/app_strings.dart';

Future<void> showSettingsSheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _SettingsSheet());

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings.of(context);
    final c = context.c;
    final settings = ref.watch(profileProvider).settings;
    final themeMode = ref.watch(themeModeProvider);
    final notifier = ref.read(profileProvider.notifier);

    void setLang(AppLanguage v) {
      notifier.updateSettings(settings.copyWith(language: v));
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
            _SectionLabel(s.settingsAppearance),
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
            _SectionLabel(s.settingsLanguage),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _LangChip(
                  label: s.langTr,
                  selected: settings.language == AppLanguage.tr,
                  onTap: () => setLang(AppLanguage.tr),
                ),
                _LangChip(
                  label: s.langEn,
                  selected: settings.language == AppLanguage.en,
                  onTap: () => setLang(AppLanguage.en),
                ),
                _LangChip(
                  label: s.langEs,
                  selected: settings.language == AppLanguage.es,
                  onTap: () => setLang(AppLanguage.es),
                ),
                _LangChip(
                  label: s.langFr,
                  selected: settings.language == AppLanguage.fr,
                  onTap: () => setLang(AppLanguage.fr),
                ),
                _LangChip(
                  label: s.langRu,
                  selected: settings.language == AppLanguage.ru,
                  onTap: () => setLang(AppLanguage.ru),
                ),
                _LangChip(
                  label: s.langAr,
                  selected: settings.language == AppLanguage.ar,
                  onTap: () => setLang(AppLanguage.ar),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionLabel(s.settingsNotifications),
            const SizedBox(height: 10),
            _ToggleTile(
              icon: LucideIcons.bell,
              title: 'Tüm bildirimler',
              value: settings.notifications,
              onChanged: (v) =>
                  notifier.updateSettings(settings.copyWith(notifications: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.target,
              title: 'İş ilanı uyarıları',
              description: 'Sana uygun yeni ilanlar için anlık bildirim',
              value: settings.jobAlerts,
              enabled: settings.notifications,
              onChanged: (v) =>
                  notifier.updateSettings(settings.copyWith(jobAlerts: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.fileCheck,
              title: 'Başvuru güncellemeleri',
              description: 'Başvurularının durum değişiklikleri',
              value: settings.applicationUpdates,
              enabled: settings.notifications,
              onChanged: (v) => notifier.updateSettings(
                settings.copyWith(applicationUpdates: v),
              ),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.megaphone,
              title: 'Pazarlama e-postaları',
              description: 'Kampanyalar ve özel teklifler',
              value: settings.marketingEmails,
              onChanged: (v) => notifier.updateSettings(
                settings.copyWith(marketingEmails: v),
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel(s.settingsApp),
            const SizedBox(height: 10),
            _ToggleTile(
              icon: LucideIcons.scanFace,
              title: 'Biyometrik kilit',
              description: 'Uygulamayı parmak izi / yüz tanıma ile aç',
              value: settings.biometricLock,
              onChanged: (v) =>
                  notifier.updateSettings(settings.copyWith(biometricLock: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.volume2,
              title: 'Ses efektleri',
              value: settings.soundEffects,
              onChanged: (v) =>
                  notifier.updateSettings(settings.copyWith(soundEffects: v)),
            ),
            const SizedBox(height: 24),
            _SectionLabel(s.settingsLegal),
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
                    'Ada İş Akademi • v1.0.0',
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(LucideIcons.check, size: 14, color: c.primaryForeground),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? c.primaryForeground : c.foreground,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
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
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged(!value) : null,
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
                onChanged: enabled ? onChanged : null,
              ),
            ],
          ),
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
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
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
