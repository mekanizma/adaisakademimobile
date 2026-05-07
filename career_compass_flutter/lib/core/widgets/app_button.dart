import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_shadows.dart';

/// Web'deki shadcn `Button` variant'larının Flutter karşılığı.
enum AppButtonVariant {
  /// `bg-primary` — düz primary.
  defaultV,

  /// `hero`: gradient primary + elegant shadow + hover up.
  hero,

  /// `accent`: düz accent + shadow soft -> glow.
  accent,

  /// `glass`: cam efekti.
  glass,

  /// `destructive`: kırmızı.
  destructive,

  /// `outline`: ince çerçeve, transparan.
  outline,

  /// `secondary`: ikincil arka plan.
  secondary,

  /// `ghost`: hover'da arka plan, normalde transparan.
  ghost,

  /// `link`: alt çizgili text.
  link,
}

enum AppButtonSize {
  /// h-11 px-5 (44 / 20)
  defaultV,

  /// h-9 rounded-xl px-4 text-xs (36 / 16)
  sm,

  /// h-14 rounded-2xl px-8 text-base (56 / 32)
  lg,

  /// h-16 rounded-2xl px-10 text-base (64 / 40)
  xl,

  /// h-11 w-11 — kare ikon.
  icon,
}

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon,
    this.onPressed,
    this.variant = AppButtonVariant.defaultV,
    this.size = AppButtonSize.defaultV,
    this.disabled = false,
    this.expand = true,
    this.child,
  });

  final String? label;
  final Widget? icon;
  final Widget? trailingIcon;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool disabled;
  final bool expand;
  final Widget? child;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  ({double height, double padX, double radius, double fontSize}) _sizeData() {
    switch (widget.size) {
      case AppButtonSize.sm:
        return (height: 36, padX: 16, radius: 12, fontSize: 12);
      case AppButtonSize.lg:
        return (height: 56, padX: 32, radius: 16, fontSize: 16);
      case AppButtonSize.xl:
        return (height: 64, padX: 40, radius: 16, fontSize: 16);
      case AppButtonSize.icon:
        return (height: 44, padX: 0, radius: 16, fontSize: 14);
      case AppButtonSize.defaultV:
        return (height: 44, padX: 20, radius: 16, fontSize: 14);
    }
  }

  ({
    Color bg,
    Color fg,
    Gradient? gradient,
    BoxBorder? border,
    List<BoxShadow>? shadow,
  })
  _styleFor(AppColors c) {
    switch (widget.variant) {
      case AppButtonVariant.defaultV:
        return (
          bg: c.primary,
          fg: c.primaryForeground,
          gradient: null,
          border: null,
          shadow: AppShadows.soft(c),
        );
      case AppButtonVariant.hero:
        return (
          bg: Colors.transparent,
          fg: c.primaryForeground,
          gradient: AppGradients.primary(c),
          border: null,
          shadow: _pressed ? AppShadows.glow(c) : AppShadows.elegant(c),
        );
      case AppButtonVariant.accent:
        return (
          bg: c.accent,
          fg: c.accentForeground,
          gradient: null,
          border: null,
          shadow: _pressed ? AppShadows.glow(c) : AppShadows.soft(c),
        );
      case AppButtonVariant.glass:
        return (
          bg: Colors.transparent,
          fg: c.foreground,
          gradient: AppGradients.glass(c),
          border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
          shadow: AppShadows.soft(c),
        );
      case AppButtonVariant.destructive:
        return (
          bg: c.destructive,
          fg: c.destructiveForeground,
          gradient: null,
          border: null,
          shadow: null,
        );
      case AppButtonVariant.outline:
        return (
          bg: c.background,
          fg: c.foreground,
          gradient: null,
          border: Border.all(color: c.border),
          shadow: null,
        );
      case AppButtonVariant.secondary:
        return (
          bg: c.secondary,
          fg: c.secondaryForeground,
          gradient: null,
          border: null,
          shadow: null,
        );
      case AppButtonVariant.ghost:
        return (
          bg: Colors.transparent,
          fg: c.foreground,
          gradient: null,
          border: null,
          shadow: null,
        );
      case AppButtonVariant.link:
        return (
          bg: Colors.transparent,
          fg: c.primary,
          gradient: null,
          border: null,
          shadow: null,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final size = _sizeData();
    final style = _styleFor(c);
    final disabled = widget.disabled || widget.onPressed == null;

    final children = <Widget>[
      if (widget.icon != null) ...[
        IconTheme(
          data: IconThemeData(color: style.fg, size: 16),
          child: widget.icon!,
        ),
        if (widget.label != null || widget.child != null)
          const SizedBox(width: 8),
      ],
      if (widget.child != null)
        widget.child!
      else if (widget.label != null)
        Text(
          widget.label!,
          style: TextStyle(
            color: style.fg,
            fontSize: size.fontSize,
            fontWeight: FontWeight.w600,
            decoration: widget.variant == AppButtonVariant.link
                ? TextDecoration.underline
                : null,
            decorationColor: style.fg,
          ),
        ),
      if (widget.trailingIcon != null) ...[
        const SizedBox(width: 8),
        IconTheme(
          data: IconThemeData(color: style.fg, size: 16),
          child: widget.trailingIcon!,
        ),
      ],
    ];

    final body = AnimatedScale(
      duration: const Duration(milliseconds: 110),
      scale: _pressed ? 0.97 : 1,
      curve: const Cubic(0.4, 0, 0.2, 1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: const Cubic(0.4, 0, 0.2, 1),
        height: widget.size == AppButtonSize.icon ? size.height : size.height,
        width: widget.size == AppButtonSize.icon ? size.height : null,
        padding: widget.size == AppButtonSize.icon
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(horizontal: size.padX),
        decoration: BoxDecoration(
          color: style.gradient == null ? style.bg : null,
          gradient: style.gradient,
          borderRadius: BorderRadius.circular(size.radius),
          border: style.border,
          boxShadow: style.shadow,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: widget.expand && widget.size != AppButtonSize.icon
              ? MainAxisSize.max
              : MainAxisSize.min,
          children: children,
        ),
      ),
    );

    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: disabled ? null : widget.onPressed,
        child: widget.expand && widget.size != AppButtonSize.icon
            ? SizedBox(width: double.infinity, child: body)
            : body,
      ),
    );
  }
}
