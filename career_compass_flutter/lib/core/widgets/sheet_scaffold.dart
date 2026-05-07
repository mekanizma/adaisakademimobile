import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';

/// Tüm profil alt sayfaları (CV, Yetenek, Deneyim, Gizlilik, Ayarlar) için
/// premium, native hisli paylaşımlı modal kabuğu.
///
/// Drag handle, başlık + alt metin + sağ üstte yumuşak kapat butonu içerir.
/// İçerik scrollable kılıf içine sarılır; klavye açıldığında alttan otomatik
/// padding uygulanır.
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.heightFactor = 0.86,
    this.actions,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final double heightFactor;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final size = MediaQuery.sizeOf(context);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: const Cubic(0.4, 0, 0.2, 1),
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Container(
        constraints: BoxConstraints(maxHeight: size.height * heightFactor),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: AppShadows.elegant(c),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: c.foreground,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: c.mutedForeground,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SheetCloseButton(onTap: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
              Container(height: 1, color: c.border),
              Flexible(child: body),
              if (actions != null) ...[
                Container(height: 1, color: c.border),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: actions!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SheetCloseButton extends StatefulWidget {
  const SheetCloseButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  State<SheetCloseButton> createState() => _SheetCloseButtonState();
}

class _SheetCloseButtonState extends State<SheetCloseButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        scale: _pressed ? 0.92 : 1,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: c.secondary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(LucideIcons.x, size: 16, color: c.foreground),
        ),
      ),
    );
  }
}

/// Profil sheet'lerinin standart açılış davranışı.
Future<T?> showProfileSheet<T>({
  required BuildContext context,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    useSafeArea: true,
    builder: (_) => child,
  );
}
