import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Light + Dark ThemeData üreticisi. Material default görünümünü pasif tutar
/// (kendi widget'larımız native premium hissi vermek için custom yazıldı).
class AppTheme {
  AppTheme._();

  static ThemeData _theme(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      splashFactory: NoSplash.splashFactory,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      colorScheme:
          (isDark ? const ColorScheme.dark() : const ColorScheme.light())
              .copyWith(
                primary: c.primary,
                onPrimary: c.primaryForeground,
                secondary: c.accent,
                onSecondary: c.accentForeground,
                surface: c.card,
                onSurface: c.foreground,
                error: c.destructive,
                onError: c.destructiveForeground,
              ),
      textTheme: AppTypography.textTheme(c),
      iconTheme: IconThemeData(color: c.foreground),
      dividerColor: c.border,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      extensions: [c],
    );
  }

  static ThemeData light() => _theme(AppColors.light);
  static ThemeData dark() => _theme(AppColors.dark);

  static SystemUiOverlayStyle overlayFor(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: c.background,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );
  }
}
