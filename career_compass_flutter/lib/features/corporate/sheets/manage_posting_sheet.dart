import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/corporate.dart';
import '../../../data/providers/mock_data.dart';
import '../../../l10n/app_strings.dart';
import 'edit_posting_sheet.dart';

/// Verilen ilanı yönetmek için açılan modal sheet.
/// Sonuç: kullanıcı "Sil" işlemini onayladıysa `true` döner; bu durumda
/// detay sayfası geri navigasyonunu tetiklemelidir.
Future<bool> showManagePostingSheet(
  BuildContext context, {
  required String postingId,
}) async {
  final res = await showProfileSheet<bool>(
    context: context,
    child: _ManagePostingSheet(postingId: postingId),
  );
  return res == true;
}

class _ManagePostingSheet extends ConsumerWidget {
  const _ManagePostingSheet({required this.postingId});
  final String postingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = AppStrings.of(context);
    final p = ref
        .watch(postingsProvider)
        .where((x) => x.id == postingId)
        .firstOrNull;
    if (p == null) {
      return SheetScaffold(
        title: s.postingManage,
        subtitle: s.postingsEmptyTitle,
        heightFactor: 0.4,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              s.postingsEmptyTitle,
              style: TextStyle(color: c.mutedForeground, fontSize: 14),
            ),
          ),
        ),
      );
    }

    return SheetScaffold(
      title: s.postingManage,
      subtitle: p.title,
      heightFactor: 0.7,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Section('DURUM'),
            const SizedBox(height: 10),
            _StatusOption(
              label: 'Aktif',
              desc: 'İlan herkese açık ve başvurulara açık',
              icon: LucideIcons.circleCheck,
              color: c.success,
              selected: p.status == PostingStatus.active,
              onTap: () => _setStatus(context, ref, PostingStatus.active),
            ),
            const SizedBox(height: 8),
            _StatusOption(
              label: 'Durduruldu',
              desc: 'Geçici olarak gizli, başvurular alınmıyor',
              icon: LucideIcons.circlePause,
              color: c.warning,
              selected: p.status == PostingStatus.paused,
              onTap: () => _setStatus(context, ref, PostingStatus.paused),
            ),
            const SizedBox(height: 8),
            _StatusOption(
              label: 'Kapalı',
              desc: 'İlan kapatıldı, arşivlenmiş gibi görünür',
              icon: LucideIcons.circleX,
              color: c.mutedForeground,
              selected: p.status == PostingStatus.closed,
              onTap: () => _setStatus(context, ref, PostingStatus.closed),
            ),
            const SizedBox(height: 22),
            _Section('İŞLEMLER'),
            const SizedBox(height: 10),
            _ActionRow(
              icon: LucideIcons.pen,
              label: 'İlanı Düzenle',
              desc: 'Başlık, lokasyon, tip ve daha fazlasını güncelle',
              onTap: () async {
                Navigator.of(context).pop(false);
                await Future<void>.delayed(const Duration(milliseconds: 80));
                if (context.mounted) {
                  await showEditPostingSheet(context, postingId: p.id);
                }
              },
            ),
            const SizedBox(height: 8),
            _ActionRow(
              icon: LucideIcons.copy,
              label: 'İlanı Yinele',
              desc: 'Bu ilanı kopyala ve yeni taslak olarak ekle',
              onTap: () {
                ref.read(postingsProvider.notifier).duplicate(p.id);
                Navigator.of(context).pop(false);
                AppToast.success(context, 'İlan kopyalandı');
              },
            ),
            const SizedBox(height: 8),
            _ActionRow(
              icon: LucideIcons.trash2,
              label: 'İlanı Sil',
              desc: 'Bu ilan kalıcı olarak silinir',
              danger: true,
              onTap: () => _confirmDelete(context, ref, p),
            ),
          ],
        ),
      ),
    );
  }

  void _setStatus(BuildContext context, WidgetRef ref, PostingStatus s) {
    ref.read(postingsProvider.notifier).setStatus(postingId, s);
    AppToast.success(context, 'Durum güncellendi');
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Posting p,
  ) async {
    final c = context.c;
    final ok = await showDialog<bool>(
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
                'İlanı sil?',
                style: TextStyle(
                  color: c.foreground,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${p.title} ilanı kalıcı olarak silinecek. Bu işlem geri alınamaz.',
                style: TextStyle(
                  color: c.mutedForeground,
                  fontSize: 13,
                  height: 1.45,
                ),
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
                      label: 'Sil',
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
    if (ok == true) {
      ref.read(postingsProvider.notifier).remove(p.id);
      if (context.mounted) {
        Navigator.of(context).pop(true);
        AppToast.success(context, 'İlan silindi');
      }
    }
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

class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.label,
    required this.desc,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String desc;
  final IconData icon;
  final Color color;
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
          color: selected ? color.withValues(alpha: 0.08) : c.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: c.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(
                      color: c.mutedForeground,
                      fontSize: 11.5,
                      height: 1.35,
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
                color: selected ? color : Colors.transparent,
                border: Border.all(
                  color: selected ? color : c.border,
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

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.desc,
    required this.onTap,
    this.danger = false,
  });
  final IconData icon;
  final String label;
  final String desc;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = danger ? c.destructive : c.foreground;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: danger
                    ? c.destructive.withValues(alpha: 0.12)
                    : c.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 17, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: fg,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(
                      color: c.mutedForeground,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 16, color: c.mutedForeground),
          ],
        ),
      ),
    );
  }
}
