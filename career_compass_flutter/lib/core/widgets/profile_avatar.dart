import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

/// Profil avatarının paylaşılan görseli — dosya yolu varsa fotoğrafı,
/// yoksa baş harfi gradient zemin üzerinde gösterir.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.size,
    required this.letter,
    this.path,
    this.borderRadius,
    this.fontSize,
    this.borderColor,
    this.borderWidth = 0,
  });

  final double size;
  final String letter;
  final String? path;
  final BorderRadius? borderRadius;
  final double? fontSize;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final radius = borderRadius ?? BorderRadius.circular(size * 0.25);
    final border = borderWidth > 0
        ? Border.all(color: borderColor ?? c.card, width: borderWidth)
        : null;

    if (path != null && path!.isNotEmpty) {
      final file = File(path!);
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(borderRadius: radius, border: border),
        child: ClipRRect(
          borderRadius: radius.subtract(BorderRadius.circular(borderWidth)),
          child: Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                _LetterFallback(letter: letter, fontSize: fontSize),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppGradients.accent(c),
        borderRadius: radius,
        border: border,
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: fontSize ?? size * 0.4,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class _LetterFallback extends StatelessWidget {
  const _LetterFallback({required this.letter, this.fontSize});
  final String letter;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(gradient: AppGradients.accent(c)),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: fontSize ?? 24,
        ),
      ),
    );
  }
}
