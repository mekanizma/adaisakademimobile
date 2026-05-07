// Standalone Dart script: Generates the master 1024x1024 PNG launcher icon
// (and a transparent foreground PNG for Android adaptive icons) by drawing the
// brand mark from `assets/images/app_logo.svg` with the `image` package.
//
// Run from the Flutter project root:
//   dart run tool/generate_app_icon.dart
//
// Outputs:
//   assets/icons/app_icon.png            (1024x1024, brand bg + glyph)
//   assets/icons/app_icon_foreground.png (1024x1024 transparent, glyph only)
//   assets/icons/app_icon_legacy.png     (1024x1024, square for legacy launcher)

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main() {
  final outDir = Directory('assets/icons');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  // Brand colors derived from `lib/core/theme/app_colors.dart` light palette.
  // primary       = HSL(222, 60, 15)  -> deep navy
  // primaryGlow   = HSL(213, 47, 43)
  // accent        = HSL(213, 80, 55)
  final navy = _hslColor(222, 60, 15);
  final accent = _hslColor(213, 80, 55);
  final glow = _hslColor(213, 47, 43);

  // 1) Master launcher icon (square, brand background)
  final master = _drawIcon(
    size: 1024,
    background: _RadialGradientBg(navy, glow),
    glyphColor: _Rgba(255, 255, 255, 255),
    innerColor: _Rgba(255, 255, 255, 235),
    swooshColor: _Rgba(accent.r, accent.g, accent.b, 230),
    safeAreaPadding: 192,
  );
  File('assets/icons/app_icon.png').writeAsBytesSync(img.encodePng(master));

  // 2) iOS / Android legacy alias (no rounded corners, fully filled).
  File(
    'assets/icons/app_icon_legacy.png',
  ).writeAsBytesSync(img.encodePng(master));

  // 3) Android adaptive foreground (transparent bg, glyph only).
  // Adaptive foreground must keep glyph inside ~66% safe zone (Material Guide).
  final foreground = _drawIcon(
    size: 1024,
    background: null,
    glyphColor: _Rgba(navy.r, navy.g, navy.b, 255),
    innerColor: _Rgba(255, 255, 255, 235),
    swooshColor: _Rgba(accent.r, accent.g, accent.b, 230),
    safeAreaPadding: 256,
  );
  File(
    'assets/icons/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('✓ Generated assets/icons/app_icon.png');
  stdout.writeln('✓ Generated assets/icons/app_icon_legacy.png');
  stdout.writeln('✓ Generated assets/icons/app_icon_foreground.png');
}

// ---------------------------------------------------------------------------
// Drawing
// ---------------------------------------------------------------------------

img.Image _drawIcon({
  required int size,
  required _BackgroundFill? background,
  required _Rgba glyphColor,
  required _Rgba innerColor,
  required _Rgba swooshColor,
  required int safeAreaPadding,
}) {
  final image = img.Image(width: size, height: size, numChannels: 4);

  if (background != null) {
    background.fill(image);
  }

  // Glyph viewBox is 64x64 (matches the SVG asset).
  // Render the glyph into the central safe area.
  final available = size - safeAreaPadding * 2;
  final scale = available / 64.0;
  final originX = safeAreaPadding.toDouble();
  final originY = safeAreaPadding.toDouble();

  // Outer "A" polygon
  final outer = <_P>[
    const _P(32, 6),
    const _P(54, 58),
    const _P(43.5, 58),
    const _P(32, 30.2),
    const _P(20.5, 58),
    const _P(10, 58),
  ].map((p) => p.transform(originX, originY, scale)).toList();
  _fillPolygon(image, outer, glyphColor);

  // Inner highlight polygon
  final inner = <_P>[
    const _P(32, 17.8),
    const _P(41.8, 40.8),
    const _P(37, 40.8),
    const _P(32, 29.3),
    const _P(27, 40.8),
    const _P(22.2, 40.8),
  ].map((p) => p.transform(originX, originY, scale)).toList();
  _fillPolygon(image, inner, innerColor);

  // Swoosh: cubic bezier sampled into a polyline, drawn as thick stroke.
  const p0 = _P(6.8, 47.2);
  const p1 = _P(17.8, 35.3);
  const p2 = _P(31.5, 29.8);
  const p3 = _P(56.5, 29.6);
  const samples = 200;
  final pts = <_P>[];
  for (var i = 0; i <= samples; i++) {
    final t = i / samples;
    pts.add(_cubic(p0, p1, p2, p3, t).transform(originX, originY, scale));
  }
  final stroke = (4.0 * scale).round();
  _drawPolyline(image, pts, swooshColor, stroke);

  return image;
}

void _fillPolygon(img.Image image, List<_P> poly, _Rgba color) {
  if (poly.length < 3) return;
  var minY = poly.first.y;
  var maxY = poly.first.y;
  for (final p in poly) {
    if (p.y < minY) minY = p.y;
    if (p.y > maxY) maxY = p.y;
  }
  final yStart = math.max(0, minY.floor());
  final yEnd = math.min(image.height - 1, maxY.ceil());
  for (var y = yStart; y <= yEnd; y++) {
    final yy = y + 0.5;
    final xs = <double>[];
    for (var i = 0; i < poly.length; i++) {
      final a = poly[i];
      final b = poly[(i + 1) % poly.length];
      final ay = a.y;
      final by = b.y;
      if ((ay <= yy && by > yy) || (by <= yy && ay > yy)) {
        final t = (yy - ay) / (by - ay);
        xs.add(a.x + t * (b.x - a.x));
      }
    }
    xs.sort();
    for (var i = 0; i + 1 < xs.length; i += 2) {
      final xStart = math.max(0, xs[i].round());
      final xEnd = math.min(image.width - 1, xs[i + 1].round());
      for (var x = xStart; x <= xEnd; x++) {
        _blendPixel(image, x, y, color);
      }
    }
  }
}

void _drawPolyline(
  img.Image image,
  List<_P> points,
  _Rgba color,
  int thickness,
) {
  if (points.length < 2) return;
  final r = thickness / 2.0;
  for (var i = 0; i < points.length - 1; i++) {
    _drawThickSegment(image, points[i], points[i + 1], r, color);
  }
  // Round caps
  _fillDisk(image, points.first, r, color);
  _fillDisk(image, points.last, r, color);
}

void _drawThickSegment(
  img.Image image,
  _P a,
  _P b,
  double radius,
  _Rgba color,
) {
  final minX = math.max(0, (math.min(a.x, b.x) - radius).floor());
  final maxX = math.min(image.width - 1, (math.max(a.x, b.x) + radius).ceil());
  final minY = math.max(0, (math.min(a.y, b.y) - radius).floor());
  final maxY = math.min(image.height - 1, (math.max(a.y, b.y) + radius).ceil());
  final dx = b.x - a.x;
  final dy = b.y - a.y;
  final len2 = dx * dx + dy * dy;
  if (len2 == 0) {
    _fillDisk(image, a, radius, color);
    return;
  }
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final px = x + 0.5;
      final py = y + 0.5;
      final t = (((px - a.x) * dx + (py - a.y) * dy) / len2).clamp(0.0, 1.0);
      final cx = a.x + t * dx;
      final cy = a.y + t * dy;
      final ddx = px - cx;
      final ddy = py - cy;
      final dist = math.sqrt(ddx * ddx + ddy * ddy);
      if (dist <= radius) {
        // Soft 1-pixel edge (anti-alias)
        final feather = (radius - dist).clamp(0.0, 1.0);
        final alpha = (color.a * feather).round();
        if (alpha > 0) {
          _blendPixel(image, x, y, _Rgba(color.r, color.g, color.b, alpha));
        }
      }
    }
  }
}

void _fillDisk(img.Image image, _P c, double radius, _Rgba color) {
  final minX = math.max(0, (c.x - radius).floor());
  final maxX = math.min(image.width - 1, (c.x + radius).ceil());
  final minY = math.max(0, (c.y - radius).floor());
  final maxY = math.min(image.height - 1, (c.y + radius).ceil());
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = (x + 0.5) - c.x;
      final dy = (y + 0.5) - c.y;
      final dist = math.sqrt(dx * dx + dy * dy);
      if (dist <= radius) {
        final feather = (radius - dist).clamp(0.0, 1.0);
        final alpha = (color.a * feather).round();
        if (alpha > 0) {
          _blendPixel(image, x, y, _Rgba(color.r, color.g, color.b, alpha));
        }
      }
    }
  }
}

void _blendPixel(img.Image image, int x, int y, _Rgba src) {
  if (x < 0 || y < 0 || x >= image.width || y >= image.height) return;
  if (src.a == 0) return;
  if (src.a == 255) {
    image.setPixelRgba(x, y, src.r, src.g, src.b, src.a);
    return;
  }
  final dst = image.getPixel(x, y);
  final dr = dst.r.toInt();
  final dg = dst.g.toInt();
  final db = dst.b.toInt();
  final da = dst.a.toInt();
  final sa = src.a / 255.0;
  final ia = 1.0 - sa;
  final outA = (src.a + da * ia).round().clamp(0, 255);
  final outR = (src.r * sa + dr * ia).round().clamp(0, 255);
  final outG = (src.g * sa + dg * ia).round().clamp(0, 255);
  final outB = (src.b * sa + db * ia).round().clamp(0, 255);
  image.setPixelRgba(x, y, outR, outG, outB, outA);
}

// ---------------------------------------------------------------------------
// Backgrounds
// ---------------------------------------------------------------------------

abstract class _BackgroundFill {
  void fill(img.Image image);
}

class _RadialGradientBg implements _BackgroundFill {
  _RadialGradientBg(this.center, this.edge);
  final _Rgba center;
  final _Rgba edge;

  @override
  void fill(img.Image image) {
    final cx = image.width / 2.0;
    final cy = image.height / 2.0;
    final maxR = math.sqrt(cx * cx + cy * cy);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final dx = x + 0.5 - cx;
        final dy = y + 0.5 - cy;
        final t = (math.sqrt(dx * dx + dy * dy) / maxR).clamp(0.0, 1.0);
        final r = _lerp(center.r, edge.r, t);
        final g = _lerp(center.g, edge.g, t);
        final b = _lerp(center.b, edge.b, t);
        image.setPixelRgba(x, y, r, g, b, 255);
      }
    }
  }
}

int _lerp(int a, int b, double t) =>
    (a + (b - a) * t).round().clamp(0, 255).toInt();

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

class _P {
  const _P(this.x, this.y);
  final double x;
  final double y;
  _P transform(double tx, double ty, double s) => _P(tx + x * s, ty + y * s);
}

_P _cubic(_P a, _P b, _P c, _P d, double t) {
  final u = 1 - t;
  final x =
      u * u * u * a.x +
      3 * u * u * t * b.x +
      3 * u * t * t * c.x +
      t * t * t * d.x;
  final y =
      u * u * u * a.y +
      3 * u * u * t * b.y +
      3 * u * t * t * c.y +
      t * t * t * d.y;
  return _P(x, y);
}

class _Rgba {
  const _Rgba(this.r, this.g, this.b, this.a);
  final int r;
  final int g;
  final int b;
  final int a;
}

_Rgba _hslColor(double h, double s, double l) {
  final ss = s / 100.0;
  final ll = l / 100.0;
  final c = (1 - (2 * ll - 1).abs()) * ss;
  final hp = h / 60.0;
  final x = c * (1 - (hp % 2 - 1).abs());
  double r1 = 0, g1 = 0, b1 = 0;
  if (0 <= hp && hp < 1) {
    r1 = c;
    g1 = x;
  } else if (hp < 2) {
    r1 = x;
    g1 = c;
  } else if (hp < 3) {
    g1 = c;
    b1 = x;
  } else if (hp < 4) {
    g1 = x;
    b1 = c;
  } else if (hp < 5) {
    r1 = x;
    b1 = c;
  } else if (hp < 6) {
    r1 = c;
    b1 = x;
  }
  final m = ll - c / 2;
  return _Rgba(
    ((r1 + m) * 255).round().clamp(0, 255),
    ((g1 + m) * 255).round().clamp(0, 255),
    ((b1 + m) * 255).round().clamp(0, 255),
    255,
  );
}
