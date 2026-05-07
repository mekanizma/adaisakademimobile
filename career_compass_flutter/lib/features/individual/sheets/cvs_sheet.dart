import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/floating_input.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/providers/profile_provider.dart';

Future<void> showCvsSheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _CvsSheet());

class _CvsSheet extends ConsumerWidget {
  const _CvsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cvs = ref.watch(profileProvider).cvs;

    return SheetScaffold(
      title: "CV'lerim",
      subtitle: '${cvs.length} CV kayıtlı',
      body: cvs.isEmpty
          ? const _Empty()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              itemCount: cvs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _CvCard(
                cv: cvs[i],
                onPrimary: () =>
                    ref.read(profileProvider.notifier).setPrimaryCv(cvs[i].id),
                onRename: () => _openRenameSheet(context, ref, cvs[i]),
                onDelete: () => _confirmDelete(context, ref, cvs[i]),
              ),
            ),
      actions: AppButton(
        variant: AppButtonVariant.hero,
        size: AppButtonSize.lg,
        label: 'Yeni CV Yükle',
        icon: const Icon(LucideIcons.upload, size: 18, color: Colors.white),
        onPressed: () => _pickAndAddCv(context, ref),
      ),
    );
  }

  /// Cihazdan PDF / Word dosyası seçtirip profile ekler.
  Future<void> _pickAndAddCv(BuildContext context, WidgetRef ref) async {
    try {
      final canContinue = await _ensureFilePermission();
      if (!canContinue) {
        if (context.mounted) {
          AppToast.error(
            context,
            'Dosya erisim izni gerekli. Lutfen izin verip tekrar deneyin.',
          );
        }
        return;
      }

      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx'],
        withData: false,
        dialogTitle: 'CV dosyası seç (PDF / Word)',
      );
      if (!context.mounted) return;
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      const maxBytes = 10 * 1024 * 1024;
      if (file.size > maxBytes) {
        AppToast.error(context, 'Dosya 10MB sınırını aşıyor');
        return;
      }
      ref
          .read(profileProvider.notifier)
          .addCv(name: file.name, sizeKb: (file.size / 1024).round());
      AppToast.success(context, '${file.name} eklendi');
    } on PlatformException catch (e) {
      if (!context.mounted) return;
      AppToast.error(context, 'Dosya seçilemedi: ${e.message ?? e.code}');
    } catch (_) {
      if (!context.mounted) return;
      AppToast.error(context, 'Dosya seçilemedi');
    }
  }

  Future<bool> _ensureFilePermission() async {
    if (defaultTargetPlatform != TargetPlatform.android) return true;

    final storageStatus = await Permission.storage.status;
    if (storageStatus.isGranted || storageStatus.isLimited) return true;

    final requested = await Permission.storage.request();
    if (requested.isGranted || requested.isLimited) return true;

    if (requested.isPermanentlyDenied) {
      await openAppSettings();
    }
    return false;
  }

  void _openRenameSheet(BuildContext context, WidgetRef ref, Cv cv) {
    showProfileSheet<void>(
      context: context,
      child: _CvFormSheet(
        title: 'CV Adını Düzenle',
        subtitle: 'Kolay tanıyabileceğin bir ad ver',
        initialValue: cv.name.replaceAll('.pdf', ''),
        onSubmit: (name) {
          ref.read(profileProvider.notifier).renameCv(cv.id, name);
          AppToast.success(context, 'Adı güncellendi');
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Cv cv,
  ) async {
    final confirmed = await _showConfirmDialog(
      context,
      title: 'CV silinsin mi?',
      message: '"${cv.name}" kalıcı olarak kaldırılacak.',
    );
    if (confirmed == true) {
      ref.read(profileProvider.notifier).removeCv(cv.id);
      if (context.mounted) AppToast.info(context, 'CV silindi');
    }
  }
}

class _CvCard extends StatelessWidget {
  const _CvCard({
    required this.cv,
    required this.onPrimary,
    required this.onRename,
    required this.onDelete,
  });

  final Cv cv;
  final VoidCallback onPrimary;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final size = cv.sizeKb < 1024
        ? '${cv.sizeKb} KB'
        : '${(cv.sizeKb / 1024).toStringAsFixed(1)} MB';
    final ago = _ago(cv.updatedAt);

    return Container(
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cv.isPrimary ? c.primary.withValues(alpha: 0.4) : c.border,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppGradients.accent(c),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    LucideIcons.fileText,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              cv.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.foreground,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (cv.isPrimary) ...[
                            const SizedBox(width: 8),
                            _PrimaryBadge(),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$size · $ago',
                        style: TextStyle(
                          color: c.mutedForeground,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: c.border),
          Row(
            children: [
              Expanded(
                child: _RowAction(
                  icon: LucideIcons.star,
                  label: cv.isPrimary ? 'Birincil' : 'Birincil Yap',
                  active: cv.isPrimary,
                  onTap: cv.isPrimary ? null : onPrimary,
                ),
              ),
              Container(width: 1, height: 36, color: c.border),
              Expanded(
                child: _RowAction(
                  icon: LucideIcons.pen,
                  label: 'Yeniden Adlandır',
                  onTap: onRename,
                ),
              ),
              Container(width: 1, height: 36, color: c.border),
              Expanded(
                child: _RowAction(
                  icon: LucideIcons.trash2,
                  label: 'Sil',
                  destructive: true,
                  onTap: onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrimaryBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'BİRİNCİL',
        style: TextStyle(
          color: c.primary,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _RowAction extends StatefulWidget {
  const _RowAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.active = false,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;
  final bool destructive;

  @override
  State<_RowAction> createState() => _RowActionState();
}

class _RowActionState extends State<_RowAction> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final disabled = widget.onTap == null;
    final color = widget.destructive
        ? c.destructive
        : widget.active
        ? c.primary
        : c.foreground;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(vertical: 10),
        color: _pressed ? c.secondary : Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.icon,
              size: 16,
              color: color.withValues(alpha: disabled ? 0.45 : 1),
            ),
            const SizedBox(height: 4),
            Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color.withValues(alpha: disabled ? 0.45 : 1),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: c.secondary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              LucideIcons.fileText,
              size: 32,
              color: c.mutedForeground,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz CV eklemedin',
            style: TextStyle(
              color: c.foreground,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "İlk CV'ni yükleyerek başvurularını hızlandır",
            textAlign: TextAlign.center,
            style: TextStyle(color: c.mutedForeground, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _CvFormSheet extends StatefulWidget {
  const _CvFormSheet({
    required this.title,
    required this.subtitle,
    required this.onSubmit,
    this.initialValue = '',
  });

  final String title;
  final String subtitle;
  final String initialValue;
  final ValueChanged<String> onSubmit;

  @override
  State<_CvFormSheet> createState() => _CvFormSheetState();
}

class _CvFormSheetState extends State<_CvFormSheet> {
  late String _name = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: widget.title,
      subtitle: widget.subtitle,
      heightFactor: 0.6,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: FloatingInput(
          label: 'CV Adı',
          value: _name,
          autofocus: true,
          onChanged: (v) => setState(() => _name = v),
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
              onPressed: _name.trim().isEmpty
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      widget.onSubmit(_name.trim());
                    },
              disabled: _name.trim().isEmpty,
            ),
          ),
        ],
      ),
    );
  }
}

String _ago(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inDays >= 30) return '${(diff.inDays / 30).floor()} ay önce';
  if (diff.inDays >= 1) return '${diff.inDays} gün önce';
  if (diff.inHours >= 1) return '${diff.inHours} saat önce';
  return 'az önce';
}

Future<bool?> _showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Sil',
}) {
  final c = context.c;
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => Dialog(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                color: c.foreground,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: TextStyle(color: c.mutedForeground, fontSize: 13),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.defaultV,
                    label: 'Vazgeç',
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    variant: AppButtonVariant.destructive,
                    size: AppButtonSize.defaultV,
                    label: confirmLabel,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
