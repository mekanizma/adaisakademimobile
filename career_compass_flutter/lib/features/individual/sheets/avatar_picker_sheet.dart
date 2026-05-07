import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../data/providers/profile_provider.dart';

/// Profil fotoğrafı kaynağı seçimi için alt aksiyon sheet'i.
///
/// Kameradan çek, galeriden seç ve fotoğrafı kaldır seçenekleri sunar.
Future<void> showAvatarPickerSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _AvatarPickerSheet(parentRef: ref),
  );
}

class _AvatarPickerSheet extends ConsumerWidget {
  const _AvatarPickerSheet({required this.parentRef});

  final WidgetRef parentRef;

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    Navigator.of(context).pop();
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;
      ref.read(profileProvider.notifier).setAvatarPath(picked.path);
      if (!context.mounted) return;
      AppToast.success(context, 'Profil fotoğrafın güncellendi');
    } on PlatformException catch (e) {
      if (!context.mounted) return;
      AppToast.error(context, 'Fotoğraf alınamadı: ${e.message ?? e.code}');
    } catch (_) {
      if (!context.mounted) return;
      AppToast.error(context, 'Fotoğraf alınamadı');
    }
  }

  void _remove(BuildContext context, WidgetRef ref) {
    Navigator.of(context).pop();
    ref.read(profileProvider.notifier).clearAvatar();
    AppToast.info(context, 'Fotoğraf kaldırıldı');
  }

  @override
  Widget build(BuildContext context, WidgetRef _) {
    final c = context.c;
    final hasAvatar = parentRef.read(profileProvider).avatarPath != null;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Column(
                      children: [
                        Text(
                          'Profil Fotoğrafı',
                          style: TextStyle(
                            color: c.foreground,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Bir kaynak seç',
                          style: TextStyle(
                            color: c.mutedForeground,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 1, color: c.border),
                  _Action(
                    icon: LucideIcons.camera,
                    label: 'Kameradan Çek',
                    onTap: () => _pick(context, parentRef, ImageSource.camera),
                  ),
                  Container(height: 1, color: c.border),
                  _Action(
                    icon: LucideIcons.image,
                    label: 'Galeriden Seç',
                    onTap: () => _pick(context, parentRef, ImageSource.gallery),
                  ),
                  if (hasAvatar) ...[
                    Container(height: 1, color: c.border),
                    _Action(
                      icon: LucideIcons.trash2,
                      label: 'Fotoğrafı Kaldır',
                      destructive: true,
                      onTap: () => _remove(context, parentRef),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: _Action(
                icon: LucideIcons.x,
                label: 'Vazgeç',
                bold: true,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatefulWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
    this.bold = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
  final bool bold;

  @override
  State<_Action> createState() => _ActionState();
}

class _ActionState extends State<_Action> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = widget.destructive ? c.destructive : c.foreground;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: _pressed ? c.secondary : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(widget.icon, size: 18, color: color),
            const SizedBox(width: 12),
            Text(
              widget.label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: widget.bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
