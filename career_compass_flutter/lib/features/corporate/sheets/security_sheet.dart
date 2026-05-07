import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/floating_input.dart';
import '../../../core/widgets/sheet_scaffold.dart';
import '../../../data/models/company_profile.dart';
import '../../../data/providers/company_profile_provider.dart';
import '../../../l10n/app_strings.dart';

Future<void> showSecuritySheet(BuildContext context) =>
    showProfileSheet<void>(context: context, child: const _SecuritySheet());

class _SecuritySheet extends ConsumerWidget {
  const _SecuritySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = AppStrings.of(context);
    final security = ref.watch(companyProfileProvider).security;
    final notifier = ref.read(companyProfileProvider.notifier);

    final pwAge = security.passwordLastChanged == null
        ? 'Hiç değiştirilmedi'
        : '${DateTime.now().difference(security.passwordLastChanged!).inDays} gün önce';

    return SheetScaffold(
      title: s.companyMenuSecurity,
      subtitle: 'Hesap güvenliğini yönet',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Section('KİMLİK DOĞRULAMA'),
            const SizedBox(height: 10),
            _ToggleTile(
              icon: LucideIcons.shieldCheck,
              title: 'İki Faktörlü Doğrulama',
              description: 'Girişlerde 6 haneli kod iste',
              value: security.twoFactorEnabled,
              onChanged: (v) {
                notifier.updateSecurity(security.copyWith(twoFactorEnabled: v));
                AppToast.success(
                  context,
                  v ? '2FA aktif edildi' : '2FA kapatıldı',
                );
              },
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.building2,
              title: 'SSO ile Giriş',
              description: 'Google Workspace / Microsoft Entra',
              value: security.ssoEnabled,
              onChanged: (v) =>
                  notifier.updateSecurity(security.copyWith(ssoEnabled: v)),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: LucideIcons.bell,
              title: 'Şüpheli giriş bildirimleri',
              description: 'Yeni cihazdan girişlerde e-posta gönder',
              value: security.loginAlerts,
              onChanged: (v) =>
                  notifier.updateSecurity(security.copyWith(loginAlerts: v)),
            ),
            const SizedBox(height: 24),
            _Section('PAROLA'),
            const SizedBox(height: 10),
            _LinkRow(
              icon: LucideIcons.key,
              title: 'Parolayı Değiştir',
              trailing: pwAge,
              onTap: () => _openChangePassword(context, ref),
            ),
            const SizedBox(height: 24),
            _Section('AKTİF OTURUMLAR'),
            const SizedBox(height: 10),
            ...security.sessions.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SessionRow(
                  session: s,
                  onRevoke: s.isCurrent
                      ? null
                      : () {
                          notifier.revokeSession(s.id);
                          AppToast.info(context, 'Oturum kapatıldı');
                        },
                ),
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final keep = security.sessions
                    .where((s) => s.isCurrent)
                    .toList();
                notifier.updateSecurity(security.copyWith(sessions: keep));
                AppToast.info(context, 'Diğer tüm oturumlar kapatıldı');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: c.destructive.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.logOut, size: 14, color: c.destructive),
                    const SizedBox(width: 8),
                    Text(
                      'Diğer tüm oturumları kapat',
                      style: TextStyle(
                        color: c.destructive,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openChangePassword(BuildContext context, WidgetRef ref) {
    showProfileSheet<void>(
      context: context,
      child: _ChangePasswordSheet(
        onSubmit: () {
          ref.read(companyProfileProvider.notifier).markPasswordChanged();
          AppToast.success(context, 'Parolan güncellendi');
        },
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

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, this.onRevoke});
  final ActiveSession session;
  final VoidCallback? onRevoke;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final ago = _ago(session.lastActive);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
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
            child: Icon(
              session.device.toLowerCase().contains('macbook') ||
                      session.device.toLowerCase().contains('windows')
                  ? LucideIcons.monitor
                  : LucideIcons.smartphone,
              size: 16,
              color: c.foreground,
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
                        session.device,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (session.isCurrent) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'BU CİHAZ',
                          style: TextStyle(
                            color: c.success,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${session.location} · $ago',
                  style: TextStyle(color: c.mutedForeground, fontSize: 11),
                ),
              ],
            ),
          ),
          if (onRevoke != null) ...[
            const SizedBox(width: 4),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRevoke,
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                child: Icon(LucideIcons.x, size: 16, color: c.destructive),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _ago(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'şimdi';
    if (diff.inHours < 1) return '${diff.inMinutes} dk önce';
    if (diff.inDays < 1) return '${diff.inHours} sa önce';
    return '${diff.inDays} gün önce';
  }
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet({required this.onSubmit});
  final VoidCallback onSubmit;

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  String _current = '';
  String _next = '';
  String _confirm = '';
  bool _saving = false;
  bool _showCurrent = false;
  bool _showNext = false;

  bool get _valid =>
      _current.isNotEmpty && _next.length >= 8 && _next == _confirm;

  Future<void> _save() async {
    if (!_valid) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.of(context).pop();
    widget.onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SheetScaffold(
      title: 'Parolayı Değiştir',
      subtitle: 'Yeni parolan en az 8 karakter olmalı',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          children: [
            FloatingInput(
              label: 'Mevcut Parola',
              value: _current,
              obscureText: !_showCurrent,
              onChanged: (v) => setState(() => _current = v),
              suffix: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showCurrent = !_showCurrent),
                child: Icon(
                  _showCurrent ? LucideIcons.eyeOff : LucideIcons.eye,
                  size: 16,
                  color: c.mutedForeground,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Yeni Parola',
              value: _next,
              obscureText: !_showNext,
              onChanged: (v) => setState(() => _next = v),
              suffix: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showNext = !_showNext),
                child: Icon(
                  _showNext ? LucideIcons.eyeOff : LucideIcons.eye,
                  size: 16,
                  color: c.mutedForeground,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FloatingInput(
              label: 'Yeni Parola (Tekrar)',
              value: _confirm,
              obscureText: !_showNext,
              onChanged: (v) => setState(() => _confirm = v),
            ),
            if (_next.isNotEmpty && _confirm.isNotEmpty && _next != _confirm)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.circleAlert,
                      size: 14,
                      color: c.destructive,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Parolalar eşleşmiyor',
                      style: TextStyle(color: c.destructive, fontSize: 12),
                    ),
                  ],
                ),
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
              label: _saving ? 'Güncelleniyor…' : 'Güncelle',
              onPressed: _valid && !_saving ? _save : null,
              disabled: !_valid || _saving,
            ),
          ),
        ],
      ),
    );
  }
}
