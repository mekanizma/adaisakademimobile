import 'package:flutter/material.dart';

import 'app_colors.dart';

Color _hsl(double h, double s, double l, [double a = 1]) =>
    HSLColor.fromAHSL(a, h, s / 100, l / 100).toColor();

/// Web'deki shadow token'ların Flutter karşılıkları.
///
/// CSS `box-shadow: 0 4px 20px -4px hsl(...)` benzeri için spreadRadius
/// CSS'in `-spread` değerine karşılık gelir (negatif spread).
class AppShadows {
  AppShadows._();

  static List<BoxShadow> sm(AppColors c) => [
    BoxShadow(
      offset: const Offset(0, 1),
      blurRadius: 2,
      color: _hsl(222, 47, 11, 0.05),
    ),
  ];

  /// `shadow-soft`: 0 4px 20px -4px hsl(222 47% 11% / 0.08)
  static List<BoxShadow> soft(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return [
      BoxShadow(
        offset: const Offset(0, 4),
        blurRadius: 20,
        spreadRadius: -4,
        color: isDark
            ? Colors.black.withValues(alpha: 0.4)
            : _hsl(222, 47, 11, 0.08),
      ),
    ];
  }

  /// `shadow-elegant`: 0 20px 50px -20px hsl(222 60% 15% / 0.25)
  static List<BoxShadow> elegant(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return [
      BoxShadow(
        offset: const Offset(0, 20),
        blurRadius: 50,
        spreadRadius: -20,
        color: isDark
            ? Colors.black.withValues(alpha: 0.6)
            : _hsl(222, 60, 15, 0.25),
      ),
    ];
  }

  /// `shadow-glow`: 0 0 40px hsl(213 80% 55% / 0.35)
  static List<BoxShadow> glow(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return [
      BoxShadow(
        blurRadius: 40,
        color: isDark ? _hsl(213, 90, 60, 0.4) : _hsl(213, 80, 55, 0.35),
      ),
    ];
  }
}
