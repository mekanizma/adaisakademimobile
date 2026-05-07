import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/providers/profile_provider.dart';

Future<void> showPrivacySheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _PrivacySheet());

class _PrivacySheet extends ConsumerStatefulWidget {
  const _PrivacySheet();

  @override
  ConsumerState<_PrivacySheet> createState() => _PrivacySheetState();
}

class _PrivacySheetState extends ConsumerState<_PrivacySheet> {
  late PrivacySettings _draft;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(profileProvider).privacy;
  }

  bool get _dirty => _draft != ref.read(profileProvider).privacy;

  void _save() {
    ref.read(profileProvider.notifier).updatePrivacy(_draft);
    Navigator.of(context).pop();
    AppToast.success(context, 'Gizlilik tercihlerin kaydedildi');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SheetScaffold(
      title: 'Gizlilik',
      subtitle: 'Profilini ve verilerini kim görsün?',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'PROFİL GÖRÜNÜRLÜĞÜ',
              style: TextStyle(
                color: c.mutedForeground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            _VisibilityCard(
              icon: LucideIcons.globe,
              title: 'Herkese Açık',
              description: 'Profilin arama motorlarında görünür',
              selected: _draft.visibility == ProfileVisibility.public,
              onTap: () => setState(
                () => _draft = _draft.copyWith(
                  visibility: ProfileVisibility.public,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _VisibilityCard(
              icon: LucideIcons.briefcase,
              title: 'Sadece İşverenler',
              description: 'Yalnızca işveren hesapları görüntüleyebilir',
              selected: _draft.visibility == ProfileVisibility.recruitersOnly,
              onTap: () => setState(
                () => _draft = _draft.copyWith(
                  visibility: ProfileVisibility.recruitersOnly,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _VisibilityCard(
              icon: LucideIcons.lock,
              title: 'Gizli',
              description: 'Profilin kimseye görünmez, başvurularda paylaşılır',
              selected: _draft.visibility == ProfileVisibility.private,
              onTap: () => setState(
                () => _draft = _draft.copyWith(
                  visibility: ProfileVisibility.private,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'İLETİŞİM & PAYLAŞIM',
              style: TextStyle(
                color: c.mutedForeground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            _ToggleTile(
              icon: LucideIcons.messageSquare,
              title: 'Mesaj almaya izin ver',
              description: 'İşverenler sana doğrudan mesaj gönderebilir',
              value: _draft.allowMessages,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(allowMessages: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.mail,
              title: 'E-posta adresimi göster',
              value: _draft.showEmail,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(showEmail: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.phone,
              title: 'Telefon numaramı göster',
              value: _draft.showPhone,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(showPhone: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.activity,
              title: 'Aktivitelerimi göster',
              description: 'Başvuru ve etkileşim geçmişin profilde yer alır',
              value: _draft.showActivity,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(showActivity: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.search,
              title: 'Aramada görün',
              description: 'Yetenek ve pozisyona göre filtrelenebilirim',
              value: _draft.appearInSearch,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(appearInSearch: v)),
            ),
          ],
        ),
      ),
      actions: Row(
        children: [
          Expanded(
            child: AppButton(
              variant: AppButtonVariant.outline,
              size: AppButtonSize.lg,
              label: 'Vazgeç',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              variant: AppButtonVariant.hero,
              size: AppButtonSize.lg,
              label: 'Kaydet',
              onPressed: _dirty ? _save : null,
              disabled: !_dirty,
            ),
          ),
        ],
      ),
    );
  }
}

class _VisibilityCard extends StatelessWidget {
  const _VisibilityCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: 0.06) : c.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? c.primary : c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected
                    ? c.primary.withValues(alpha: 0.12)
                    : c.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 18,
                color: selected ? c.primary : c.foreground,
              ),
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
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      color: c.mutedForeground,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? c.primary : Colors.transparent,
                border: Border.all(
                  color: selected ? c.primary : c.border,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(LucideIcons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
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
