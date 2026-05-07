import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';

Color _hsl(double h, double s, double l, [double a = 1]) =>
    HSLColor.fromAHSL(a, h, s / 100, l / 100).toColor();

/// CSS açısından (deg) Flutter Alignment'larına dönüştür.
///
/// CSS gradient açıları: `0deg` aşağıdan yukarıya, `90deg` soldan sağa.
/// Flutter LinearGradient `begin` -> `end` aralığında akar; biz CSS yönünün
/// tam tersini `begin`'e koyup `end`'e açının ucunu yerleştiriyoruz.
({Alignment begin, Alignment end}) angleToAlignment(double deg) {
  // CSS açısını Flutter referansına çevir: 0° yukarıyı işaret etmeli.
  final rad = (deg - 90) * math.pi / 180.0;
  // Birim çember üstündeki uç nokta (Flutter koordinatları: y aşağı pozitif)
  final dx = math.cos(rad);
  final dy = math.sin(rad);
  return (begin: Alignment(-dx, -dy), end: Alignment(dx, dy));
}

class AppGradients {
  AppGradients._();

  static LinearGradient _build(double deg, List<Color> colors) {
    final a = angleToAlignment(deg);
    return LinearGradient(begin: a.begin, end: a.end, colors: colors);
  }

  static LinearGradient primary(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return _build(135, [
      isDark ? _hsl(222, 60, 20) : _hsl(222, 60, 15),
      isDark ? _hsl(213, 80, 45) : _hsl(213, 47, 35),
    ]);
  }

  static LinearGradient hero(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return _build(160, [
      isDark ? _hsl(222, 47, 6) : _hsl(220, 30, 98),
      isDark ? _hsl(222, 50, 10) : _hsl(217, 50, 94),
    ]);
  }

  static LinearGradient accent(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return _build(135, [
      isDark ? _hsl(213, 90, 60) : _hsl(213, 80, 55),
      isDark ? _hsl(222, 60, 30) : _hsl(222, 60, 25),
    ]);
  }

  static LinearGradient glass(AppColors c) {
    final isDark = c.background.computeLuminance() < 0.5;
    return _build(
      135,
      isDark
          ? [_hsl(222, 40, 14, 0.7), _hsl(222, 40, 10, 0.4)]
          : [
              Colors.white.withValues(alpha: 0.7),
              Colors.white.withValues(alpha: 0.3),
            ],
    );
  }
}
