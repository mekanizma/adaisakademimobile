import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/floating_input.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/providers/company_profile_provider.dart';
import '../../../l10n/app_strings.dart';

Future<void> showEditCompanyProfileSheet(BuildContext context) =>
    showProfileSheet<void>(
      context: context,
      child: const _EditCompanyProfileSheet(),
    );

class _EditCompanyProfileSheet extends ConsumerStatefulWidget {
  const _EditCompanyProfileSheet();

  @override
  ConsumerState<_EditCompanyProfileSheet> createState() =>
      _EditCompanyProfileSheetState();
}

class _EditCompanyProfileSheetState
    extends ConsumerState<_EditCompanyProfileSheet> {
  late String _name;
  late String _industry;
  late String _employeeRange;
  late String _locations;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(companyProfileProvider);
    _name = p.name;
    _industry = p.industry;
    _employeeRange = p.employeeRange;
    _locations = p.locations;
  }

  Future<void> _save() async {
    if (_name.trim().isEmpty) {
      AppToast.error(context, 'Şirket adı boş olamaz');
      return;
    }
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    ref
        .read(companyProfileProvider.notifier)
        .update(
          name: _name,
          industry: _industry,
          employeeRange: _employeeRange,
          locations: _locations,
        );
    setState(() => _saving = false);
    Navigator.of(context).pop();
    AppToast.success(context, 'Şirket profili güncellendi');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = AppStrings.of(context);
    final profile = ref.watch(companyProfileProvider);

    return SheetScaffold(
      title: s.companyEditProfile,
      subtitle: 'Şirket bilgilerini güncelle',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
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
                          color: c.primary.withValues(alpha: 0.10),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppShadows.elegant(c),
                        ),
                        child: ProfileAvatar(
                          size: 88,
                          letter: profile.logoLetter,
                          path: profile.logoPath,
                          borderRadius: BorderRadius.circular(24),
                          fontSize: 32,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _LogoButton(onTap: () => _showLogoPickerSheet(context, ref)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'ŞİRKET BİLGİLERİ',
              style: TextStyle(
                color: c.mutedForeground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Şirket Adı',
              value: _name,
              onChanged: (v) => setState(() => _name = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Sektör',
              value: _industry,
              onChanged: (v) => setState(() => _industry = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Çalışan Aralığı',
              value: _employeeRange,
              onChanged: (v) => setState(() => _employeeRange = v),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Lokasyonlar',
              value: _locations,
              onChanged: (v) => setState(() => _locations = v),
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
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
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
    );
  }
}

class _LogoButton extends StatefulWidget {
  const _LogoButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_LogoButton> createState() => _LogoButtonState();
}

class _LogoButtonState extends State<_LogoButton> {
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
                ? c.primary.withValues(alpha: 0.15)
                : c.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.camera, size: 14, color: c.primary),
              const SizedBox(width: 6),
              Text(
                'Logo değiştir',
                style: TextStyle(
                  color: c.primary,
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

/// Logo seçim alt aksiyonu (kamera / galeri / kaldır).
Future<void> _showLogoPickerSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _LogoPickerSheet(parentRef: ref),
  );
}

class _LogoPickerSheet extends StatelessWidget {
  const _LogoPickerSheet({required this.parentRef});
  final WidgetRef parentRef;

  Future<void> _pick(BuildContext context, ImageSource source) async {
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
      parentRef.read(companyProfileProvider.notifier).setLogoPath(picked.path);
      if (!context.mounted) return;
      AppToast.success(context, 'Şirket logosu güncellendi');
    } on PlatformException catch (e) {
      if (!context.mounted) return;
      AppToast.error(context, 'Logo alınamadı: ${e.message ?? e.code}');
    } catch (_) {
      if (!context.mounted) return;
      AppToast.error(context, 'Logo alınamadı');
    }
  }

  void _remove(BuildContext context) {
    Navigator.of(context).pop();
    parentRef.read(companyProfileProvider.notifier).clearLogo();
    AppToast.info(context, 'Logo kaldırıldı');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final hasLogo = parentRef.read(companyProfileProvider).logoPath != null;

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
                          'Şirket Logosu',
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
                  _ActionRow(
                    icon: LucideIcons.camera,
                    label: 'Kameradan Çek',
                    onTap: () => _pick(context, ImageSource.camera),
                  ),
                  Container(height: 1, color: c.border),
                  _ActionRow(
                    icon: LucideIcons.image,
                    label: 'Galeriden Seç',
                    onTap: () => _pick(context, ImageSource.gallery),
                  ),
                  if (hasLogo) ...[
                    Container(height: 1, color: c.border),
                    _ActionRow(
                      icon: LucideIcons.trash2,
                      label: 'Logoyu Kaldır',
                      destructive: true,
                      onTap: () => _remove(context),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: _ActionRow(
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

class _ActionRow extends StatefulWidget {
  const _ActionRow({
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
  State<_ActionRow> createState() => _ActionRowState();
}

class _ActionRowState extends State<_ActionRow> {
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
