import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/animations/app_animations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/floating_input.dart';
import '../../data/providers/auth_session_provider.dart';

enum _Role { individual, corporate }

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  _Role _role = _Role.individual;
  String _email = '';
  String _password = '';
  bool _showPwd = false;
  bool _loading = false;
  bool _remember = false;

  Future<void> _openRegisterSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RegisterSheet(
        onRegistered: (email, password) {
          if (!mounted) return;
          setState(() {
            _email = email;
            _password = password;
          });
        },
      ),
    );
  }

  Future<void> _submit() async {
    if (_email.isEmpty || _password.isEmpty) {
      AppToast.error(context, 'Lütfen tüm alanları doldur.');
      return;
    }
    setState(() => _loading = true);
    final result = await ref
        .read(authSessionProvider.notifier)
        .login(
          email: _email,
          password: _password,
          role: _role == _Role.individual ? UserRole.worker : UserRole.employer,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.success) {
      AppToast.error(
        context,
        result.message ?? 'Giris basarisiz. Bilgileri kontrol edin.',
      );
      return;
    }
    AppToast.success(
      context,
      '${_role == _Role.individual ? 'Bireysel' : 'Kurumsal'} giris basarili',
    );
    if (_role == _Role.individual) {
      context.go('/home');
    } else {
      context.go('/corporate');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppShell(
      child: Stack(
        children: [
          Positioned(
            top: -50,
            left: -30,
            child: _AmbientLightOrb(color: c.accent.withValues(alpha: 0.18), size: 180),
          ),
          Positioned(
            right: -36,
            bottom: 120,
            child: _AmbientLightOrb(color: c.primary.withValues(alpha: 0.16), size: 160),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () =>
                            context.canPop() ? context.pop() : context.go('/'),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.secondary,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.border),
                          ),
                          child: Icon(
                            LucideIcons.arrowLeft,
                            color: c.foreground,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      AppLogoMark(iconSize: 24, fontSize: 18, color: c.primary),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: _AuthGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tekrar hoş geldin',
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Devam etmek için hesabına giriş yap.',
                        style: TextStyle(
                          color: c.mutedForeground,
                          fontSize: 16,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ).appFadeIn(),
                  const SizedBox(height: 24),
                  _RoleToggle(
                    value: _role,
                    onChanged: (v) => setState(() => _role = v),
                  ),
                  const SizedBox(height: 24),
                  Column(
                    children: [
                      FloatingInput(
                        label: _role == _Role.corporate
                            ? 'Kurumsal e-posta'
                            : 'E-posta',
                        value: _email,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (v) => setState(() => _email = v),
                      ),
                      const SizedBox(height: 16),
                      FloatingInput(
                        label: 'Şifre',
                        value: _password,
                        obscureText: !_showPwd,
                        onChanged: (v) => setState(() => _password = v),
                        suffix: GestureDetector(
                          onTap: () => setState(() => _showPwd = !_showPwd),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _showPwd ? LucideIcons.eyeOff : LucideIcons.eye,
                              size: 16,
                              color: c.mutedForeground,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _remember = !_remember),
                            child: Row(
                              children: [
                                _Checkbox(
                                  value: _remember,
                                  onChanged: (v) =>
                                      setState(() => _remember = v),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Beni hatırla',
                                  style: TextStyle(
                                    color: c.mutedForeground,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              'Şifremi unuttum',
                              style: TextStyle(
                                color: c.accent,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _Primary3DButton(
                        label: _loading ? 'Giriş yapılıyor…' : 'Giriş Yap',
                        onTap: _loading ? null : _submit,
                        loading: _loading,
                      ),
                    ],
                  ).appFadeIn(),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: Container(height: 1, color: c.border)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'VEYA',
                          style: TextStyle(
                            color: c.mutedForeground,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      Expanded(child: Container(height: 1, color: c.border)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _Social3DButton(
                          icon: const _GoogleLogo(),
                          label: 'Google',
                          onPressed: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Social3DButton(
                          icon: Icon(
                            Icons.apple,
                            color: c.foreground,
                            size: 20,
                          ),
                          label: 'Apple',
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  if (_role == _Role.individual)
                    Center(
                      child: GestureDetector(
                        onTap: _loading ? null : _openRegisterSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: c.secondary.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: c.border),
                          ),
                          child: Text.rich(
                            TextSpan(
                              text: 'Hesabın yok mu? ',
                              style: TextStyle(
                                color: c.mutedForeground,
                                fontSize: 14,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Hemen kaydol',
                                  style: TextStyle(
                                    color: c.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleToggle extends StatelessWidget {
  const _RoleToggle({required this.value, required this.onChanged});
  final _Role value;
  final ValueChanged<_Role> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: c.secondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: _Role.values.map((r) {
          final active = value == r;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: const Cubic(0.4, 0, 0.2, 1),
                height: 44,
                margin: r == _Role.individual
                    ? const EdgeInsets.only(right: 4)
                    : const EdgeInsets.only(left: 4),
                decoration: BoxDecoration(
                  color: active ? c.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      r == _Role.individual
                          ? LucideIcons.user
                          : LucideIcons.briefcase,
                      size: 16,
                      color: active ? c.primary : c.mutedForeground,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      r == _Role.individual ? 'Bireysel' : 'Kurumsal',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: active ? c.primary : c.mutedForeground,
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

class _AuthGlassCard extends StatelessWidget {
  const _AuthGlassCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Transform(
      alignment: Alignment.topCenter,
      transform: Matrix4.identity()..setEntry(3, 2, 0.0012)..rotateX(0.01),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        decoration: BoxDecoration(
          color: c.card.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(
              color: c.background.withValues(alpha: 0.16),
              blurRadius: 30,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _Primary3DButton extends StatelessWidget {
  const _Primary3DButton({
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final disabled = onTap == null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: const Alignment(-1, -1),
            end: const Alignment(1, 1),
            colors: disabled
                ? [c.border, c.border]
                : [c.primary.withValues(alpha: 0.95), c.accent.withValues(alpha: 0.92)],
          ),
          boxShadow: disabled
              ? null
              : [
                  BoxShadow(
                    color: c.accent.withValues(alpha: 0.24),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: disabled ? c.mutedForeground : c.primaryForeground,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: loading ? 0 : 0.2,
          ),
        ),
      ),
    );
  }
}

class _Social3DButton extends StatelessWidget {
  const _Social3DButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Widget icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: c.card.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(
              color: c.background.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: c.foreground,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientLightOrb extends StatelessWidget {
  const _AmbientLightOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: value ? c.accent : Colors.transparent,
        border: Border.all(color: value ? c.accent : c.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: value
          ? Icon(Icons.check, size: 12, color: c.accentForeground)
          : null,
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(painter: _GooglePainter()),
    );
  }
}

class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Sade Google G logosu — 4 renk dilimleri yerine düz yuvarlak G yazısı.
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = const Color(0xFF4285F4);
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2.2,
      paint,
    );
    final tp = TextPainter(
      text: const TextSpan(
        text: 'G',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RegisterSheet extends ConsumerStatefulWidget {
  const _RegisterSheet({required this.onRegistered});

  final void Function(String email, String password) onRegistered;

  @override
  ConsumerState<_RegisterSheet> createState() => _RegisterSheetState();
}

class _RegisterSheetState extends ConsumerState<_RegisterSheet> {
  String _firstName = '';
  String _lastName = '';
  String _email = '';
  String _phone = '';
  String _password = '';
  String _passwordAgain = '';
  bool _showPwd = false;
  bool _showPwdAgain = false;
  bool _loading = false;
  bool _kvkkAccepted = false;

  bool get _hasMinLength => _password.length >= 8;
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_password);
  bool get _hasLowercase => RegExp(r'[a-z]').hasMatch(_password);
  bool get _hasDigit => RegExp(r'\d').hasMatch(_password);
  bool get _hasSymbol =>
      RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-+=/\\[\]~`]').hasMatch(_password);
  bool get _passwordsMatch =>
      _passwordAgain.isNotEmpty && _password == _passwordAgain;
  bool get _isPasswordStrong =>
      _hasMinLength &&
      _hasUppercase &&
      _hasLowercase &&
      _hasDigit &&
      _hasSymbol;
  bool get _canSubmit =>
      _firstName.trim().isNotEmpty &&
      _lastName.trim().isNotEmpty &&
      _email.trim().isNotEmpty &&
      _isPasswordStrong &&
      _passwordsMatch &&
      _kvkkAccepted;

  Future<void> _showKvkkSheet() async {
    final c = context.c;
    final l = Localizations.localeOf(context).languageCode;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -40,
              left: -20,
              child: _AmbientLightOrb(
                color: c.accent.withValues(alpha: 0.15),
                size: 150,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: c.border),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: _AuthGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: c.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _kvkkTitle(l),
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _kvkkBody(l),
                        style: TextStyle(
                          color: c.mutedForeground,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Primary3DButton(
                        label: _kvkkCloseLabel(l),
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_firstName.trim().isEmpty || _lastName.trim().isEmpty) {
      AppToast.error(context, 'Ad ve soyad zorunludur.');
      return;
    }
    if (_email.trim().isEmpty || _password.isEmpty || _passwordAgain.isEmpty) {
      AppToast.error(context, 'Lutfen zorunlu alanlari doldur.');
      return;
    }
    if (!_isPasswordStrong) {
      AppToast.error(context, 'Sifre guclu degil. Kurallari saglayin.');
      return;
    }
    if (!_passwordsMatch) {
      AppToast.error(context, 'Sifreler ayni degil.');
      return;
    }
    if (!_kvkkAccepted) {
      AppToast.error(context, 'Devam etmek icin KVKK onayi vermelisin.');
      return;
    }
    setState(() => _loading = true);
    final result = await ref.read(authSessionProvider.notifier).register(
      role: UserRole.worker,
      email: _email,
      password: _password,
      firstName: _firstName,
      lastName: _lastName,
      phone: _phone,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.success) {
      final msg = (result.message ?? '').toLowerCase();
      final emailExists =
          msg.contains('same email') || msg.contains('already exists');
      if (emailExists) {
        widget.onRegistered(_email.trim(), _password);
        AppToast.info(
          context,
          'Bu e-posta zaten kayıtlı. Giriş yapmayı deneyebilirsin.',
        );
        Navigator.of(context).pop();
        return;
      }
      AppToast.error(context, result.message ?? 'Kayit basarisiz.');
      return;
    }
    widget.onRegistered(_email.trim(), _password);
    AppToast.success(context, 'Kayit basarili. Giris yapabilirsin.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = Localizations.localeOf(context).languageCode;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Stack(
          children: [
            Positioned(
              top: -48,
              right: -26,
              child: _AmbientLightOrb(
                color: c.primary.withValues(alpha: 0.14),
                size: 170,
              ),
            ),
            Positioned(
              left: -20,
              bottom: 80,
              child: _AmbientLightOrb(
                color: c.accent.withValues(alpha: 0.12),
                size: 130,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: c.border),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: _AuthGlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: c.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Bireysel Kayit Ol',
                        style: TextStyle(
                          color: c.foreground,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Bilgilerini doldur, hesabini hemen olusturalim.',
                        style: TextStyle(color: c.mutedForeground, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: FloatingInput(
                              label: 'Ad',
                              value: _firstName,
                              onChanged: (v) => setState(() => _firstName = v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FloatingInput(
                              label: 'Soyad',
                              value: _lastName,
                              onChanged: (v) => setState(() => _lastName = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FloatingInput(
                        label: 'E-posta',
                        value: _email,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (v) => setState(() => _email = v),
                      ),
                      const SizedBox(height: 12),
                      FloatingInput(
                        label: 'Telefon (opsiyonel)',
                        value: _phone,
                        keyboardType: TextInputType.phone,
                        onChanged: (v) => setState(() => _phone = v),
                      ),
                      const SizedBox(height: 12),
                      FloatingInput(
                        label: 'Sifre',
                        value: _password,
                        obscureText: !_showPwd,
                        onChanged: (v) => setState(() => _password = v),
                        suffix: GestureDetector(
                          onTap: () => setState(() => _showPwd = !_showPwd),
                          child: Icon(
                            _showPwd ? LucideIcons.eyeOff : LucideIcons.eye,
                            size: 16,
                            color: c.mutedForeground,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FloatingInput(
                        label: 'Sifre Tekrar',
                        value: _passwordAgain,
                        obscureText: !_showPwdAgain,
                        onChanged: (v) => setState(() => _passwordAgain = v),
                        suffix: GestureDetector(
                          onTap: () => setState(() => _showPwdAgain = !_showPwdAgain),
                          child: Icon(
                            _showPwdAgain ? LucideIcons.eyeOff : LucideIcons.eye,
                            size: 16,
                            color: c.mutedForeground,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PasswordRule(label: 'En az 8 karakter', ok: _hasMinLength),
                      const SizedBox(height: 6),
                      _PasswordRule(
                        label: 'Buyuk ve kucuk harf',
                        ok: _hasUppercase && _hasLowercase,
                      ),
                      const SizedBox(height: 6),
                      _PasswordRule(label: 'En az bir sayi', ok: _hasDigit),
                      const SizedBox(height: 6),
                      _PasswordRule(label: 'En az bir simge', ok: _hasSymbol),
                      const SizedBox(height: 6),
                      _PasswordRule(
                        label: 'Sifreler birbiriyle ayni',
                        ok: _passwordsMatch,
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _kvkkAccepted = !_kvkkAccepted),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Checkbox(
                              value: _kvkkAccepted,
                              onChanged: (v) => setState(() => _kvkkAccepted = v),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                    color: c.mutedForeground,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                  children: [
                                    TextSpan(text: _kvkkPrefix(l)),
                                    TextSpan(
                                      text: _kvkkLink(l),
                                      style: TextStyle(
                                        color: c.accent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = _showKvkkSheet,
                                    ),
                                    TextSpan(text: _kvkkSuffix(l)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _Social3DButton(
                              icon: Icon(
                                LucideIcons.x,
                                color: c.foreground,
                                size: 18,
                              ),
                              label: 'Iptal',
                              onPressed: _loading
                                  ? () {}
                                  : () => Navigator.of(context).pop(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _Primary3DButton(
                              label: _loading
                                  ? 'Kayit olusturuluyor…'
                                  : 'Kayit Ol',
                              loading: _loading,
                              onTap: (_loading || !_canSubmit) ? null : _submit,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _kvkkTitle(String languageCode) {
  switch (languageCode) {
    case 'en':
      return 'Privacy Notice';
    case 'es':
      return 'Aviso de Privacidad';
    case 'fr':
      return 'Avis de Confidentialite';
    case 'ru':
      return 'Политика конфиденциальности';
    case 'ar':
      return 'إشعار الخصوصية';
    case 'tr':
    default:
      return 'KVKK Aydinlatma Metni';
  }
}

String _kvkkBody(String languageCode) {
  switch (languageCode) {
    case 'en':
      return 'Your personal data is processed to create and manage your account, '
          'to provide secure authentication, and to improve service quality. '
          'Data is handled under applicable data protection laws and shared only '
          'with authorized processors when required.';
    case 'es':
      return 'Tus datos personales se procesan para crear y gestionar tu cuenta, '
          'proporcionar autenticacion segura y mejorar la calidad del servicio. '
          'Los datos se tratan conforme a la normativa aplicable y solo se comparten '
          'con procesadores autorizados cuando es necesario.';
    case 'fr':
      return 'Vos donnees personnelles sont traitees pour creer et gerer votre compte, '
          'assurer une authentification securisee et ameliorer la qualite du service. '
          'Les donnees sont traitees conformement a la legislation applicable et '
          'partagees uniquement avec des sous-traitants autorises si necessaire.';
    case 'ru':
      return 'Ваши персональные данные обрабатываются для создания и управления учетной '
          'записью, обеспечения безопасной аутентификации и улучшения качества сервиса. '
          'Данные обрабатываются в соответствии с применимым законодательством и '
          'передаются только уполномоченным обработчикам при необходимости.';
    case 'ar':
      return 'تتم معالجة بياناتك الشخصية لإنشاء حسابك وإدارته، وتوفير مصادقة آمنة، '
          'وتحسين جودة الخدمة. تتم المعالجة وفق القوانين المعمول بها، ولا تتم مشاركة '
          'البيانات إلا مع جهات معالجة مخولة عند الحاجة.';
    case 'tr':
    default:
      return 'Kisisel verileriniz; hesap olusturma ve yonetimi, guvenli kimlik '
          'dogrulama ve hizmet kalitesinin gelistirilmesi amaclariyla islenir. '
          'Verileriniz, ilgili mevzuata uygun sekilde korunur ve gerekli hallerde '
          'yalnizca yetkili hizmet saglayicilarla paylasilir.';
  }
}

String _kvkkCloseLabel(String languageCode) {
  switch (languageCode) {
    case 'en':
      return 'I Understand';
    case 'es':
      return 'Entendi';
    case 'fr':
      return 'J\'ai compris';
    case 'ru':
      return 'Понятно';
    case 'ar':
      return 'فهمت';
    case 'tr':
    default:
      return 'Anladim';
  }
}

String _kvkkPrefix(String languageCode) {
  switch (languageCode) {
    case 'en':
      return 'I have read and accept the ';
    case 'es':
      return 'He leido y acepto el ';
    case 'fr':
      return 'J\'ai lu et j\'accepte le ';
    case 'ru':
      return 'Я прочитал(а) и принимаю ';
    case 'ar':
      return 'لقد قرأت وأوافق على ';
    case 'tr':
    default:
      return 'KVKK metnini okudum ve ';
  }
}

String _kvkkLink(String languageCode) {
  switch (languageCode) {
    case 'en':
      return 'Privacy Notice';
    case 'es':
      return 'Aviso de Privacidad';
    case 'fr':
      return 'Avis de Confidentialite';
    case 'ru':
      return 'Политику конфиденциальности';
    case 'ar':
      return 'إشعار الخصوصية';
    case 'tr':
    default:
      return 'Aydinlatma Metni\'ni';
  }
}

String _kvkkSuffix(String languageCode) {
  switch (languageCode) {
    case 'en':
      return '.';
    case 'es':
      return '.';
    case 'fr':
      return '.';
    case 'ru':
      return '.';
    case 'ar':
      return '.';
    case 'tr':
    default:
      return ' kabul ediyorum.';
  }
}

class _PasswordRule extends StatelessWidget {
  const _PasswordRule({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = ok ? c.success : c.mutedForeground;
    return Row(
      children: [
        Icon(ok ? LucideIcons.badgeCheck : LucideIcons.circle, size: 14, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
