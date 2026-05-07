import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Sade, premium snackbar — sonner toast karşılığı.
class AppToast {
  AppToast._();

  static void _show(
    BuildContext context,
    String message, {
    Color? bg,
    Color? fg,
    IconData? icon,
  }) {
    final c = context.c;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bg ?? c.foreground,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          duration: const Duration(milliseconds: 2200),
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg ?? c.background),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  message,
                  style: TextStyle(
                    color: fg ?? c.background,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  static void info(BuildContext context, String message) {
    final c = context.c;
    _show(context, message, bg: c.foreground, fg: c.background);
  }

  static void success(BuildContext context, String message) {
    final c = context.c;
    _show(
      context,
      message,
      bg: c.success,
      fg: Colors.white,
      icon: Icons.check_circle_outline,
    );
  }

  static void error(BuildContext context, String message) {
    final c = context.c;
    _show(
      context,
      message,
      bg: c.destructive,
      fg: Colors.white,
      icon: Icons.error_outline,
    );
  }
}
