import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Uygulama içerisinde her yerde aynı marka kimliğini sunan tek noktalı logo
/// bileşeni. `CustomPainter` ile çizildiği için tüm dp/sp boyutlarında keskin
/// kalır ve dinamik renk değişimine duyarlıdır.
///
/// `color` verilmezse [AppColors.primary] kullanılır. `innerColor` verilmezse
/// koyu zemin için beyaz, açık zemin için saydam beyaz tonu kullanılır.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 32,
    this.color,
    this.innerColor,
    this.semanticsLabel = 'Ada İş Akademi',
  });

  final double size;
  final Color? color;
  final Color? innerColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tint = color ?? c.primary;
    final inner = innerColor ?? Colors.white.withValues(alpha: 0.92);
    return Semantics(
      label: semanticsLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: AppLogoPainter(tint, inner)),
      ),
    );
  }
}

/// Marka logosunu 64x64 viewbox'ı içinde çizer; verilen `Size`'a göre
/// otomatik ölçeklenir.
class AppLogoPainter extends CustomPainter {
  AppLogoPainter(this.color, this.innerColor);

  final Color color;
  final Color innerColor;

  static const double _viewBox = 64;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _viewBox;
    canvas.save();
    canvas.scale(scale);

    final fill = Paint()
      ..color = color
      ..isAntiAlias = true
      ..style = PaintingStyle.fill;

    final outer = Path()
      ..moveTo(32, 6)
      ..lineTo(54, 58)
      ..lineTo(43.5, 58)
      ..lineTo(32, 30.2)
      ..lineTo(20.5, 58)
      ..lineTo(10, 58)
      ..close();
    canvas.drawPath(outer, fill);

    final innerFill = Paint()
      ..color = innerColor
      ..isAntiAlias = true
      ..style = PaintingStyle.fill;

    final inner = Path()
      ..moveTo(32, 17.8)
      ..lineTo(41.8, 40.8)
      ..lineTo(37, 40.8)
      ..lineTo(32, 29.3)
      ..lineTo(27, 40.8)
      ..lineTo(22.2, 40.8)
      ..close();
    canvas.drawPath(inner, innerFill);

    final stroke = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final swoosh = Path()
      ..moveTo(6.8, 47.2)
      ..cubicTo(17.8, 35.3, 31.5, 29.8, 56.5, 29.6);
    canvas.drawPath(swoosh, stroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant AppLogoPainter old) =>
      old.color != color || old.innerColor != innerColor;
}

/// Logo + marka adı; başlık alanlarında kullanılan kompakt yatay versiyon.
class AppLogoMark extends StatelessWidget {
  const AppLogoMark({
    super.key,
    this.iconSize = 28,
    this.fontSize = 18,
    this.color,
    this.label = 'Ada İş Akademi',
    this.spacing = 8,
  });

  final double iconSize;
  final double fontSize;
  final Color? color;
  final String label;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tint = color ?? c.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogo(size: iconSize, color: tint),
        SizedBox(width: spacing),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: tint,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
        ),
      ],
    );
  }
}
