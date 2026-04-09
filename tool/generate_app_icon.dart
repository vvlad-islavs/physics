import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  final image = img.Image(width: size, height: size);

  // Background gradient: deep navy -> slightly lighter -> deep navy.
  final top = _rgb(0x0B, 0x10, 0x20);
  final mid = _rgb(0x12, 0x1A, 0x33);
  final bottom = _rgb(0x0B, 0x10, 0x20);

  for (var y = 0; y < size; y++) {
    final t = y / (size - 1);
    final c = t < 0.55 ? _lerpColor(top, mid, t / 0.55) : _lerpColor(mid, bottom, (t - 0.55) / 0.45);
    for (var x = 0; x < size; x++) {
      image.setPixelRgba(x, y, c.r, c.g, c.b, 255);
    }
  }

  // Subtle stars.
  final rng = math.Random(42);
  for (var i = 0; i < 120; i++) {
    final x = rng.nextInt(size);
    final y = rng.nextInt(size);
    final r = 1 + rng.nextInt(2);
    final a = 18 + rng.nextInt(25);
    _fillCircle(image, x, y, r, _rgba(255, 255, 255, a));
  }

  // Platforms.
  final platformColor = _rgb(0x3E, 0xE0, 0x8F);
  _fillRoundedRect(
    image: image,
    left: (size * 0.22).round(),
    top: (size * 0.66).round(),
    width: (size * 0.56).round(),
    height: (size * 0.07).round(),
    radius: (size * 0.03).round(),
    color: platformColor,
  );
  _fillRoundedRect(
    image: image,
    left: (size * 0.30).round(),
    top: (size * 0.78).round(),
    width: (size * 0.40).round(),
    height: (size * 0.06).round(),
    radius: (size * 0.03).round(),
    color: platformColor,
  );

  // Ball with simple radial gradient (yellow -> pink).
  final cx = (size * 0.52).round();
  final cy = (size * 0.48).round();
  final radius = (size * 0.17).round();
  final ballA = _rgb(0xFF, 0xD1, 0x66);
  final ballB = _rgb(0xEF, 0x47, 0x6F);
  _fillRadialGradientCircle(
    image: image,
    cx: cx,
    cy: cy,
    radius: radius,
    inner: ballA,
    outer: ballB,
    // Bias highlight up-left.
    highlightDx: -(radius * 0.25),
    highlightDy: -(radius * 0.25),
  );

  // Small highlight.
  _fillCircle(image, (cx - radius * 0.35).round(), (cy - radius * 0.35).round(), (radius * 0.20).round(),
      _rgba(255, 255, 255, 170));

  final outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);
  final outFile = File('assets/icon/app_icon.png');
  outFile.writeAsBytesSync(img.encodePng(image, level: 6));

  stdout.writeln('Wrote ${outFile.path}');
}

({int r, int g, int b}) _rgb(int r, int g, int b) => (r: r, g: g, b: b);
({int r, int g, int b, int a}) _rgba(int r, int g, int b, int a) => (r: r, g: g, b: b, a: a);

({int r, int g, int b}) _lerpColor(({int r, int g, int b}) a, ({int r, int g, int b}) b, double t) {
  final clamped = t.clamp(0.0, 1.0);
  return (
    r: (a.r + (b.r - a.r) * clamped).round(),
    g: (a.g + (b.g - a.g) * clamped).round(),
    b: (a.b + (b.b - a.b) * clamped).round(),
  );
}

void _fillCircle(img.Image im, int cx, int cy, int radius, ({int r, int g, int b, int a}) c) {
  final r2 = radius * radius;
  for (var y = cy - radius; y <= cy + radius; y++) {
    if (y < 0 || y >= im.height) continue;
    for (var x = cx - radius; x <= cx + radius; x++) {
      if (x < 0 || x >= im.width) continue;
      final dx = x - cx;
      final dy = y - cy;
      if (dx * dx + dy * dy <= r2) {
        im.setPixelRgba(x, y, c.r, c.g, c.b, c.a);
      }
    }
  }
}

void _fillRoundedRect({
  required img.Image image,
  required int left,
  required int top,
  required int width,
  required int height,
  required int radius,
  required ({int r, int g, int b}) color,
}) {
  final right = left + width - 1;
  final bottom = top + height - 1;
  final r = radius.clamp(0, math.min(width, height) ~/ 2);
  final r2 = r * r;

  for (var y = top; y <= bottom; y++) {
    if (y < 0 || y >= image.height) continue;
    for (var x = left; x <= right; x++) {
      if (x < 0 || x >= image.width) continue;

      final dxLeft = x - left;
      final dxRight = right - x;
      final dyTop = y - top;
      final dyBottom = bottom - y;

      final inCorner =
          (dxLeft < r && dyTop < r) || (dxRight < r && dyTop < r) || (dxLeft < r && dyBottom < r) || (dxRight < r && dyBottom < r);

      if (!inCorner) {
        image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
        continue;
      }

      // Determine which corner center we are in.
      final cx = dxLeft < r ? left + r : right - r;
      final cy = dyTop < r ? top + r : bottom - r;
      final dx = x - cx;
      final dy = y - cy;
      if (dx * dx + dy * dy <= r2) {
        image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
      }
    }
  }
}

void _fillRadialGradientCircle({
  required img.Image image,
  required int cx,
  required int cy,
  required int radius,
  required ({int r, int g, int b}) inner,
  required ({int r, int g, int b}) outer,
  required double highlightDx,
  required double highlightDy,
}) {
  final r2 = radius * radius;
  for (var y = cy - radius; y <= cy + radius; y++) {
    if (y < 0 || y >= image.height) continue;
    for (var x = cx - radius; x <= cx + radius; x++) {
      if (x < 0 || x >= image.width) continue;
      final dx = x - cx;
      final dy = y - cy;
      final d2 = dx * dx + dy * dy;
      if (d2 > r2) continue;

      // Use distance from highlight point for a nicer look.
      final hx = dx - highlightDx;
      final hy = dy - highlightDy;
      final ht = math.sqrt((hx * hx + hy * hy).toDouble()) / (radius * 1.15);
      final t = ht.clamp(0.0, 1.0);
      final c = _lerpColor(inner, outer, t);
      image.setPixelRgba(x, y, c.r, c.g, c.b, 255);
    }
  }
}

