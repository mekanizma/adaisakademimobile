import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Web'deki keyframes'ler için Flutter karşılığı (flutter_animate üstünden).
///
/// - fadeIn: 0.5s cubic-bezier(0.4,0,0.2,1), opacity 0->1, translateY 12->0
/// - fadeInRight: 0.4s, opacity 0->1, translateX 20->0
/// - scaleIn: 0.3s spring (cubic-bezier(0.34,1.56,0.64,1)), opacity 0->1, scale 0.96->1
/// - float: 4s, translateY 0 -> -8 -> 0 (loop)
/// - pulseGlow: 2s loop (decoration animasyonu için ayrı widget)

const Curve _smooth = Cubic(0.4, 0, 0.2, 1);
const Curve _spring = Cubic(0.34, 1.56, 0.64, 1);

extension AppAnimateExt on Widget {
  /// Tailwind `animate-fade-in` karşılığı.
  Widget appFadeIn({Duration delay = Duration.zero}) {
    return animate(delay: delay)
        .fadeIn(duration: 500.ms, curve: _smooth)
        .moveY(begin: 12, end: 0, duration: 500.ms, curve: _smooth);
  }

  /// Tailwind `animate-fade-in-right`.
  Widget appFadeInRight({Duration delay = Duration.zero}) {
    return animate(delay: delay)
        .fadeIn(duration: 400.ms, curve: _smooth)
        .moveX(begin: 20, end: 0, duration: 400.ms, curve: _smooth);
  }

  /// Tailwind `animate-scale-in`.
  Widget appScaleIn({Duration delay = Duration.zero}) {
    return animate(delay: delay)
        .fadeIn(duration: 300.ms, curve: _smooth)
        .scale(
          begin: const Offset(0.96, 0.96),
          end: const Offset(1, 1),
          duration: 300.ms,
          curve: _spring,
        );
  }
}

/// Tailwind `animate-float` — 4s sonsuz translateY(0,-8,0).
class FloatAnimation extends StatefulWidget {
  const FloatAnimation({
    super.key,
    required this.child,
    this.amplitude = 8,
    this.duration = const Duration(seconds: 4),
  });
  final Widget child;
  final double amplitude;
  final Duration duration;

  @override
  State<FloatAnimation> createState() => _FloatAnimationState();
}

class _FloatAnimationState extends State<FloatAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tween = Tween<double>(
      begin: 0,
      end: -widget.amplitude,
    ).chain(CurveTween(curve: Curves.easeInOut));
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, tween.evaluate(_ctrl)),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Tailwind `animate-pulse-glow` (2s ease-in-out infinite).
/// Halka şeklinde dış-glow için Container shadow'u animasyonlanır.
class PulseGlow extends StatefulWidget {
  const PulseGlow({
    super.key,
    required this.child,
    required this.color,
    this.duration = const Duration(seconds: 2),
    this.maxSpread = 12,
  });
  final Widget child;
  final Color color;
  final Duration duration;
  final double maxSpread;

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final t = _ctrl.value;
        final opacity = (1 - t) * 0.4;
        final spread = t * widget.maxSpread;
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: opacity),
                spreadRadius: spread,
                blurRadius: 0,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
