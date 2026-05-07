import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Web'deki Tailwind text class'larına birebir karşılık.
///
/// Tailwind ölçek (rem -> px @16px base):
/// text-[10px] = 10, text-[11px] = 11, text-xs = 12,
/// text-sm = 14, text-base = 16, text-lg = 18,
/// text-xl = 20, text-2xl = 24, text-3xl = 30
class AppTypography {
  AppTypography._();

  static TextStyle display(AppColors c) =>
      GoogleFonts.plusJakartaSans(color: c.foreground, letterSpacing: -0.4);

  static TextStyle body(AppColors c) => GoogleFonts.inter(
    color: c.foreground,
    fontFeatures: const [
      FontFeature.enable('cv02'),
      FontFeature.enable('cv03'),
      FontFeature.enable('cv04'),
      FontFeature.enable('cv11'),
    ],
  );

  static TextTheme textTheme(AppColors c) {
    final base = body(c);
    final h = display(c);
    return TextTheme(
      displayLarge: h.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
      displayMedium: h.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      displaySmall: h.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      headlineLarge: h.copyWith(fontSize: 24, fontWeight: FontWeight.w700),
      headlineMedium: h.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
      headlineSmall: h.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      titleLarge: h.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      titleMedium: base.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      titleSmall: base.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      bodyLarge: base.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: base.copyWith(fontSize: 14, height: 1.5),
      bodySmall: base.copyWith(
        fontSize: 12,
        color: c.mutedForeground,
        height: 1.45,
      ),
      labelLarge: base.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      labelMedium: base.copyWith(fontSize: 12, fontWeight: FontWeight.w500),
      labelSmall: base.copyWith(fontSize: 11, fontWeight: FontWeight.w500),
    );
  }
}

/// Tailwind text class boyutları (px) — kart başlıkları, etiketler vb. için.
class TS {
  TS._();
  static const xxs = 10.0;
  static const xxs11 = 11.0;
  static const xs = 12.0;
  static const sm = 14.0;
  static const base = 16.0;
  static const lg = 18.0;
  static const xl = 20.0;
  static const xl2 = 24.0;
  static const xl3 = 30.0;
}
