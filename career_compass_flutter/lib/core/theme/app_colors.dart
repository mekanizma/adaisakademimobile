import 'package:flutter/material.dart';

/// HSL'den Color üreten yardımcı.
Color _hsl(double h, double s, double l, [double a = 1]) =>
    HSLColor.fromAHSL(a, h, s / 100, l / 100).toColor();

/// WorkLink — Navy Trust palet. Web tasarımındaki tüm token'lar birebir port edildi.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.primary,
    required this.primaryForeground,
    required this.primaryGlow,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.success,
    required this.warning,
    required this.destructive,
    required this.destructiveForeground,
    required this.border,
    required this.input,
    required this.ring,
  });

  final Color background;
  final Color foreground;
  final Color card;
  final Color cardForeground;
  final Color popover;
  final Color popoverForeground;
  final Color primary;
  final Color primaryForeground;
  final Color primaryGlow;
  final Color secondary;
  final Color secondaryForeground;
  final Color muted;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color success;
  final Color warning;
  final Color destructive;
  final Color destructiveForeground;
  final Color border;
  final Color input;
  final Color ring;

  static final AppColors light = AppColors(
    background: _hsl(220, 30, 98),
    foreground: _hsl(222, 47, 11),
    card: _hsl(0, 0, 100),
    cardForeground: _hsl(222, 47, 11),
    popover: _hsl(0, 0, 100),
    popoverForeground: _hsl(222, 47, 11),
    primary: _hsl(222, 60, 15),
    primaryForeground: _hsl(220, 40, 98),
    primaryGlow: _hsl(213, 47, 43),
    secondary: _hsl(217, 35, 96),
    secondaryForeground: _hsl(222, 47, 15),
    muted: _hsl(220, 20, 95),
    mutedForeground: _hsl(220, 10, 46),
    accent: _hsl(213, 80, 55),
    accentForeground: _hsl(0, 0, 100),
    success: _hsl(152, 60, 42),
    warning: _hsl(38, 92, 50),
    destructive: _hsl(0, 75, 55),
    destructiveForeground: _hsl(0, 0, 100),
    border: _hsl(220, 18, 90),
    input: _hsl(220, 18, 92),
    ring: _hsl(213, 80, 55),
  );

  static final AppColors dark = AppColors(
    background: _hsl(222, 47, 6),
    foreground: _hsl(220, 30, 96),
    card: _hsl(222, 40, 9),
    cardForeground: _hsl(220, 30, 96),
    popover: _hsl(222, 40, 9),
    popoverForeground: _hsl(220, 30, 96),
    primary: _hsl(213, 80, 60),
    primaryForeground: _hsl(222, 47, 8),
    primaryGlow: _hsl(213, 90, 70),
    secondary: _hsl(222, 30, 14),
    secondaryForeground: _hsl(220, 30, 96),
    muted: _hsl(222, 30, 12),
    mutedForeground: _hsl(220, 15, 65),
    accent: _hsl(213, 90, 60),
    accentForeground: _hsl(222, 47, 8),
    success: _hsl(152, 60, 50),
    warning: _hsl(38, 92, 60),
    destructive: _hsl(0, 70, 55),
    destructiveForeground: _hsl(0, 0, 100),
    border: _hsl(222, 30, 16),
    input: _hsl(222, 30, 16),
    ring: _hsl(213, 80, 60),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? foreground,
    Color? card,
    Color? cardForeground,
    Color? popover,
    Color? popoverForeground,
    Color? primary,
    Color? primaryForeground,
    Color? primaryGlow,
    Color? secondary,
    Color? secondaryForeground,
    Color? muted,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? success,
    Color? warning,
    Color? destructive,
    Color? destructiveForeground,
    Color? border,
    Color? input,
    Color? ring,
  }) {
    return AppColors(
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      card: card ?? this.card,
      cardForeground: cardForeground ?? this.cardForeground,
      popover: popover ?? this.popover,
      popoverForeground: popoverForeground ?? this.popoverForeground,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      primaryGlow: primaryGlow ?? this.primaryGlow,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      destructive: destructive ?? this.destructive,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      border: border ?? this.border,
      input: input ?? this.input,
      ring: ring ?? this.ring,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardForeground: Color.lerp(cardForeground, other.cardForeground, t)!,
      popover: Color.lerp(popover, other.popover, t)!,
      popoverForeground: Color.lerp(
        popoverForeground,
        other.popoverForeground,
        t,
      )!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryForeground: Color.lerp(
        primaryForeground,
        other.primaryForeground,
        t,
      )!,
      primaryGlow: Color.lerp(primaryGlow, other.primaryGlow, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryForeground: Color.lerp(
        secondaryForeground,
        other.secondaryForeground,
        t,
      )!,
      muted: Color.lerp(muted, other.muted, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground: Color.lerp(
        accentForeground,
        other.accentForeground,
        t,
      )!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveForeground: Color.lerp(
        destructiveForeground,
        other.destructiveForeground,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      input: Color.lerp(input, other.input, t)!,
      ring: Color.lerp(ring, other.ring, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
}
