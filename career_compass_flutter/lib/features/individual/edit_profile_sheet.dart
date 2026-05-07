import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/utils/app_toast.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/floating_input.dart';
import '../../core/widgets/profile_avatar.dart';
import '../../data/providers/profile_provider.dart';
import 'sheets/avatar_picker_sheet.dart';

/// "Profili Düzenle" modal bottom sheet — premium, native iOS/Android hissi.
///
/// Riverpod ile global profil state'ini günceller. Avatar harfi otomatik
/// olarak isim baş harfine göre yenilenir.
Future<void> showEditProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    useSafeArea: true,
    builder: (_) => const _EditProfileSheet(),
  );
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet();

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  late String _name;
  late String _title;
  late String _location;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    _name = p.name;
    _title = p.title;
    _location = p.location;
  }

  Future<void> _save() async {
    if (_name.trim().isEmpty) {
      AppToast.error(context, 'Ad Soyad boş olamaz.');
      return;
    }
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    ref
        .read(profileProvider.notifier)
        .update(name: _name, title: _title, location: _location);
    setState(() => _saving = false);
    Navigator.of(context).pop();
    AppToast.success(context, 'Profilin güncellendi 🎉');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final letter = _name.trim().isEmpty ? '?' : _name.trim()[0].toUpperCase();
    final avatarPath = ref.watch(profileProvider).avatarPath;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: const Cubic(0.4, 0, 0.2, 1),
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Container(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: AppShadows.elegant(c),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),

                // Header row: title left, close right
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Profili Düzenle',
                              style: TextStyle(
                                color: c.foreground,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Bilgilerini güncelle',
                              style: TextStyle(
                                color: c.mutedForeground,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _CloseButton(onTap: () => Navigator.of(context).pop()),
                    ],
                  ),
                ),

                // Avatar hero block
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Center(
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 104,
                              height: 104,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c.accent.withValues(alpha: 0.10),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: AppShadows.elegant(c),
                              ),
                              child: ProfileAvatar(
                                size: 88,
                                letter: letter,
                                path: avatarPath,
                                borderRadius: BorderRadius.circular(24),
                                fontSize: 32,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _PhotoButton(
                          onTap: () => showAvatarPickerSheet(context, ref),
                        ),
                      ],
                    ),
                  ),
                ),

                Container(height: 1, color: c.border),

                // Form
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'KİŞİSEL BİLGİLER',
                    style: TextStyle(
                      color: c.mutedForeground,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Column(
                    children: [
                      FloatingInput(
                        label: 'Ad Soyad',
                        value: _name,
                        onChanged: (v) => setState(() => _name = v),
                      ),
                      const SizedBox(height: 14),
                      FloatingInput(
                        label: 'Pozisyon / Unvan',
                        value: _title,
                        onChanged: (v) => setState(() => _title = v),
                      ),
                      const SizedBox(height: 14),
                      FloatingInput(
                        label: 'Konum',
                        value: _location,
                        onChanged: (v) => setState(() => _location = v),
                      ),
                    ],
                  ),
                ),

                // Buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          variant: AppButtonVariant.outline,
                          size: AppButtonSize.lg,
                          label: 'Vazgeç',
                          onPressed: _saving
                              ? null
                              : () => Navigator.of(context).pop(),
                          disabled: _saving,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          variant: AppButtonVariant.hero,
                          size: AppButtonSize.lg,
                          label: _saving ? 'Kaydediliyor…' : 'Kaydet',
                          onPressed: _saving ? null : _save,
                          disabled: _saving,
                        ),
                      ),
                    ],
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

class _CloseButton extends StatefulWidget {
  const _CloseButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_CloseButton> createState() => _CloseButtonState();
}

class _CloseButtonState extends State<_CloseButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        scale: _pressed ? 0.92 : 1,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: c.secondary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(LucideIcons.x, size: 16, color: c.foreground),
        ),
      ),
    );
  }
}

class _PhotoButton extends StatefulWidget {
  const _PhotoButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_PhotoButton> createState() => _PhotoButtonState();
}

class _PhotoButtonState extends State<_PhotoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        scale: _pressed ? 0.96 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _pressed
                ? c.accent.withValues(alpha: 0.15)
                : c.accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.camera, size: 14, color: c.accent),
              const SizedBox(width: 6),
              Text(
                'Fotoğraf değiştir',
                style: TextStyle(
                  color: c.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
