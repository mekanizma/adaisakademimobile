import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_shell.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppShell(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '404',
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w800,
                  color: c.primary,
                  height: 1,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Sayfa bulunamadı',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: c.foreground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Aradığın sayfa taşınmış ya da hiç var olmamış olabilir.',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.mutedForeground, fontSize: 14),
              ),
              const SizedBox(height: 24),
              AppButton(
                variant: AppButtonVariant.hero,
                size: AppButtonSize.lg,
                label: 'Ana Sayfaya Dön',
                expand: false,
                onPressed: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
