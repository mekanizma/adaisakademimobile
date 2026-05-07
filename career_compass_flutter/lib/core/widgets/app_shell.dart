import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Mobil ekran çerçevesi. Tüm sayfalar bunun içinde renderlanır.
///
/// Web'deki `MobileShell` karşılığı — burada sadece güvenli
/// alanları yönetir, çünkü Flutter app zaten native bir telefon görünümü.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.child,
    this.bottom,
    this.background,
    this.useGradientHero = false,
    this.extendBodyBehindBottom = false,
    this.fab,
    this.bottomFloating,
  });

  final Widget child;

  /// Sticky bottom widget — BottomNav, action bar vs.
  final Widget? bottom;

  /// Gradient olarak değil düz arkaplan istiyorsan.
  final Color? background;

  /// `bg-gradient-hero` kullan.
  final bool useGradientHero;

  /// FAB konumu için child ile bottom arasına widget koy.
  final Widget? fab;

  /// Bottom üzerine ek floating widget (action bar gibi).
  final Widget? bottomFloating;

  /// Body'nin alt sticky'nin altına uzanması.
  final bool extendBodyBehindBottom;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayFor(c),
      child: Scaffold(
        backgroundColor: useGradientHero
            ? Colors.transparent
            : (background ?? c.background),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: useGradientHero
              ? BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-0.7, -1),
                    end: const Alignment(0.7, 1),
                    colors: c.background.computeLuminance() < 0.5
                        ? [c.background, c.background]
                        : [c.background, c.secondary.withValues(alpha: 0.6)],
                  ),
                )
              : null,
          child: SafeArea(
            top: true,
            bottom: bottom == null,
            child: Stack(
              children: [
                if (bottom != null && !extendBodyBehindBottom)
                  Column(
                    children: [
                      Expanded(child: child),
                      bottom!,
                    ],
                  )
                else
                  child,
                if (bottomFloating != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: bottomFloating!,
                  ),
                if (fab != null) Positioned(right: 20, bottom: 96, child: fab!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
