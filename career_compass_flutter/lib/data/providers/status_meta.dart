import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_strings.dart';
import '../models/corporate.dart';
import '../models/job.dart';

class StatusVisual {
  const StatusVisual({required this.label, required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;
}

/// Tailwind utility renklerinin (amber/sky/violet/emerald/rose) HSL/hex
/// karşılıkları. Açık ve koyu mode için iki farklı tonu var.
class _Pal {
  static Color amber(BuildContext c, bool light) => light
      ? const Color(0xFFFEF3C7)
      : const Color(0xFFFACC15).withValues(alpha: 0.15);
  static Color amberFg(BuildContext c, bool light) =>
      light ? const Color(0xFFB45309) : const Color(0xFFFBBF24);

  static Color sky(BuildContext c, bool light) => light
      ? const Color(0xFFE0F2FE)
      : const Color(0xFF38BDF8).withValues(alpha: 0.15);
  static Color skyFg(BuildContext c, bool light) =>
      light ? const Color(0xFF0369A1) : const Color(0xFF38BDF8);

  static Color violet(BuildContext c, bool light) => light
      ? const Color(0xFFEDE9FE)
      : const Color(0xFFA78BFA).withValues(alpha: 0.15);
  static Color violetFg(BuildContext c, bool light) =>
      light ? const Color(0xFF6D28D9) : const Color(0xFFA78BFA);

  static Color emerald(BuildContext c, bool light) => light
      ? const Color(0xFFD1FAE5)
      : const Color(0xFF34D399).withValues(alpha: 0.15);
  static Color emeraldFg(BuildContext c, bool light) =>
      light ? const Color(0xFF047857) : const Color(0xFF34D399);

  static Color rose(BuildContext c, bool light) => light
      ? const Color(0xFFFFE4E6)
      : const Color(0xFFFB7185).withValues(alpha: 0.15);
  static Color roseFg(BuildContext c, bool light) =>
      light ? const Color(0xFFBE123C) : const Color(0xFFFB7185);
}

StatusVisual appStatusMeta(BuildContext c, AppStatus s) {
  final col = c.c;
  final light = col.background.computeLuminance() > 0.5;
  final t = AppStrings.of(c);
  switch (s) {
    case AppStatus.pending:
      return StatusVisual(
        label: t.statusPending,
        bg: _Pal.amber(c, light),
        fg: _Pal.amberFg(c, light),
      );
    case AppStatus.reviewed:
      return StatusVisual(
        label: t.statusReviewed,
        bg: _Pal.sky(c, light),
        fg: _Pal.skyFg(c, light),
      );
    case AppStatus.interview:
      return StatusVisual(
        label: t.statusInterview,
        bg: _Pal.violet(c, light),
        fg: _Pal.violetFg(c, light),
      );
    case AppStatus.offer:
      return StatusVisual(
        label: t.statusOffer,
        bg: _Pal.emerald(c, light),
        fg: _Pal.emeraldFg(c, light),
      );
    case AppStatus.rejected:
      return StatusVisual(
        label: t.statusRejected,
        bg: _Pal.rose(c, light),
        fg: _Pal.roseFg(c, light),
      );
  }
}

StatusVisual candidateStatusMeta(BuildContext c, CandStatus s) {
  final col = c.c;
  final light = col.background.computeLuminance() > 0.5;
  final t = AppStrings.of(c);
  switch (s) {
    case CandStatus.newC:
      return StatusVisual(
        label: t.statusCandNew,
        bg: _Pal.sky(c, light),
        fg: _Pal.skyFg(c, light),
      );
    case CandStatus.shortlist:
      return StatusVisual(
        label: t.statusCandShortlist,
        bg: _Pal.violet(c, light),
        fg: _Pal.violetFg(c, light),
      );
    case CandStatus.interview:
      return StatusVisual(
        label: t.statusCandInterview,
        bg: _Pal.amber(c, light),
        fg: _Pal.amberFg(c, light),
      );
    case CandStatus.offer:
      return StatusVisual(
        label: t.statusOffer,
        bg: _Pal.emerald(c, light),
        fg: _Pal.emeraldFg(c, light),
      );
    case CandStatus.rejected:
      return StatusVisual(
        label: t.statusCandRejected,
        bg: _Pal.rose(c, light),
        fg: _Pal.roseFg(c, light),
      );
    case CandStatus.accepted:
      return StatusVisual(
        label: t.statusCandAccepted,
        bg: _Pal.emerald(c, light),
        fg: _Pal.emeraldFg(c, light),
      );
  }
}

({String label, Color dot}) postingStatusMeta(BuildContext c, PostingStatus s) {
  final col = c.c;
  final t = AppStrings.of(c);
  switch (s) {
    case PostingStatus.active:
      return (label: t.statusPostingActive, dot: col.success);
    case PostingStatus.paused:
      return (label: t.statusPostingPaused, dot: col.warning);
    case PostingStatus.closed:
      return (label: t.statusPostingClosed, dot: col.mutedForeground);
  }
}
