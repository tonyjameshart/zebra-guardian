import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// The Zebra Guardian mascot: an original zebra of our own, drawn in
/// code. Front-facing and storybook-simple in the Cute and Soft theme
/// (big head carried high on a long striped neck, cream body, thin
/// dark-brown outline, standing in a small sage meadow), blocky in
/// Retro Fantasy, and a clean line drawing in Clinical Clean. All
/// three variants share the same front-facing pose.
///
/// It is an original character for this app and the zebra community.
/// It is not copied from any book or show character.
class ZebraMascot extends StatelessWidget {
  const ZebraMascot({super.key, this.size = 96, this.style, this.tokens});

  final double size;
  final MascotStyle? style;
  final AppThemeTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final activeTokens = tokens ?? context.tokens;
    return CustomPaint(
      size: Size(size, size * 1.12),
      painter: _ZebraPainter(
        style: style ?? activeTokens.mascotStyle,
        ink: activeTokens.ink,
        outline: activeTokens.outline,
        paper: activeTokens.paper,
      ),
    );
  }
}

class _ZebraPainter extends CustomPainter {
  _ZebraPainter({
    required this.style,
    required this.ink,
    required this.outline,
    required this.paper,
  });

  final MascotStyle style;
  final Color ink;
  final Color outline;
  final Color paper;

  static const Color _bodyCream = Color(0xFFFFFDF6);
  static const Color _clinicalBlue = Color(0xFF1565C0);
  static const Color _meadow = Color(0xFFA9BE97);
  static const Color _bush = Color(0xFF8CA87B);
  static const Color _terracotta = Color(0xFFC96F4A);
  static const Color _mustard = Color(0xFFE3B505);

  // The drawing is composed in a 100 x 112 design space and scaled
  // to the paint area, so proportions hold at any widget size.
  double _sx = 1;
  double _sy = 1;

  Offset _p(double x, double y) => Offset(x * _sx, y * _sy);

  void _move(Path path, double x, double y) {
    final o = _p(x, y);
    path.moveTo(o.dx, o.dy);
  }

  void _quad(Path path, double cx, double cy, double x, double y) {
    final c = _p(cx, cy);
    final o = _p(x, y);
    path.quadraticBezierTo(c.dx, c.dy, o.dx, o.dy);
  }

  void _lineTo(Path path, double x, double y) {
    final o = _p(x, y);
    path.lineTo(o.dx, o.dy);
  }

  Paint _fill(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.fill;

  Paint _stroke(double width, {Color? color}) => Paint()
    ..color = color ?? ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = width * _sx
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _oval(
      Canvas canvas, double cx, double cy, double w, double h, Paint paint) {
    canvas.drawOval(
      Rect.fromCenter(center: _p(cx, cy), width: w * _sx, height: h * _sy),
      paint,
    );
  }

  /// A filled stripe that tapers from width [w0] to [w1] as it runs
  /// from (x0, y0) to (x1, y1), bowing sideways by [bend] units.
  void _tapered(Canvas canvas, double x0, double y0, double x1, double y1,
      double w0, double w1, double bend, Paint paint) {
    final dx = x1 - x0;
    final dy = y1 - y0;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) return;
    final nx = -dy / len;
    final ny = dx / len;
    final mx = (x0 + x1) / 2 + nx * bend;
    final my = (y0 + y1) / 2 + ny * bend;
    final wm = (w0 + w1) / 2;
    final path = Path();
    _move(path, x0 + nx * w0 / 2, y0 + ny * w0 / 2);
    _quad(path, mx + nx * wm / 2, my + ny * wm / 2, x1 + nx * w1 / 2,
        y1 + ny * w1 / 2);
    _lineTo(path, x1 - nx * w1 / 2, y1 - ny * w1 / 2);
    _quad(path, mx - nx * wm / 2, my - ny * wm / 2, x0 - nx * w0 / 2,
        y0 - ny * w0 / 2);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    _sx = size.width / 100;
    _sy = size.height / 112;
    switch (style) {
      case MascotStyle.pixel:
        _paintPixel(canvas, size);
      case MascotStyle.line:
        _paintLine(canvas, size);
      case MascotStyle.soft:
        _paintSoft(canvas, size);
    }
  }

  /// Soft storybook zebra, front-facing: big head high on a long
  /// neck, tapered stripes everywhere, standing in a sage meadow.
  void _paintSoft(Canvas canvas, Size size) {
    final inkFill = _fill(ink);

    // --- Meadow (behind everything) ---
    _oval(canvas, 50, 105, 98, 13, _fill(_meadow));
    _oval(canvas, 28, 103.5, 56, 10, _fill(_meadow));
    _oval(canvas, 10, 99.5, 11, 8, _fill(_bush));
    _oval(canvas, 16.5, 101, 10, 7, _fill(_bush));
    _oval(canvas, 88, 100, 10, 7.5, _fill(_bush));
    _oval(canvas, 93.5, 101.5, 9, 6, _fill(_bush));
    // Grass tufts.
    for (final t in [
      [22.0, 104.0],
      [36.0, 107.0],
      [64.0, 105.0],
      [76.0, 107.5],
    ]) {
      canvas.drawLine(
          _p(t[0], t[1]), _p(t[0] - 1.2, t[1] - 3), _stroke(1.1, color: _bush));
      canvas.drawLine(_p(t[0] + 0.8, t[1]), _p(t[0] + 1.9, t[1] - 2.8),
          _stroke(1.1, color: _bush));
    }

    // --- Legs (back pair first, then front pair) ---
    void leg(double cx) {
      final rect = Rect.fromLTRB(
          (cx - 4.3) * _sx, 79 * _sy, (cx + 4.3) * _sx, 103.5 * _sy);
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(3.2 * _sx));
      canvas.drawRRect(rrect, _fill(_bodyCream));
      canvas.save();
      canvas.clipPath(Path()..addRRect(rrect));
      _tapered(canvas, cx - 4.3, 90.5, cx + 4.3, 91.3, 3.0, 2.6, 0, inkFill);
      _tapered(canvas, cx - 4.3, 96.5, cx + 4.3, 97.3, 3.0, 2.6, 0, inkFill);
      canvas.drawLine(_p(cx - 4.3, 100.3), _p(cx + 4.3, 100.3), _stroke(1.2));
      canvas.restore();
      canvas.drawRRect(rrect, _stroke(1.6));
    }

    leg(64);
    leg(78);
    leg(34);
    leg(46);

    // --- Body ---
    final bodyRect =
        Rect.fromCenter(center: _p(61, 70), width: 65 * _sx, height: 41 * _sy);
    canvas.drawOval(bodyRect, _fill(_bodyCream));
    canvas.save();
    canvas.clipPath(Path()..addOval(bodyRect));
    // Sweeping stripes flowing in from the neck.
    _tapered(canvas, 52, 49, 40, 79, 2.6, 0.7, -2.5, inkFill);
    _tapered(canvas, 59, 47, 47, 82, 2.8, 0.8, -2.5, inkFill);
    // Stripes hanging from the back.
    _tapered(canvas, 48, 51, 45, 83, 2.7, 0.7, -1.5, inkFill);
    _tapered(canvas, 55, 50, 52, 85, 2.7, 0.7, -1.5, inkFill);
    _tapered(canvas, 65, 50, 63, 85, 2.7, 0.7, -1, inkFill);
    _tapered(canvas, 75, 51.5, 73, 83, 2.7, 0.7, -1, inkFill);
    _tapered(canvas, 84, 55, 82, 79, 2.5, 0.7, -0.5, inkFill);
    _tapered(canvas, 89, 62, 87, 72, 2.2, 0.6, -0.5, inkFill);
    canvas.restore();
    canvas.drawOval(bodyRect, _stroke(1.7));

    // --- Neck ---
    final neck = Path();
    _move(neck, 29, 30);
    _quad(neck, 26, 46, 29, 63);
    _quad(neck, 40, 67, 53, 61);
    _quad(neck, 51, 45, 50, 31);
    neck.close();
    canvas.drawPath(neck, _fill(_bodyCream));
    canvas.save();
    canvas.clipPath(neck);
    _tapered(canvas, 44, 33, 30, 47, 2.2, 0.6, -1.5, inkFill);
    _tapered(canvas, 49, 35, 34, 55, 2.4, 0.7, -2, inkFill);
    _tapered(canvas, 51, 43, 39, 61, 2.4, 0.7, -2, inkFill);
    canvas.restore();
    // Neck side outlines (top and bottom tuck under head and body).
    final leftEdge = Path();
    _move(leftEdge, 29, 32);
    _quad(leftEdge, 26, 46, 29, 62);
    canvas.drawPath(leftEdge, _stroke(1.7));
    final rightEdge = Path();
    _move(rightEdge, 50, 33);
    _quad(rightEdge, 51, 46, 53, 59);
    canvas.drawPath(rightEdge, _stroke(1.7));

    // --- Mane: dark dashes down the right side of the neck ---
    _tapered(canvas, 51.0, 32, 57.5, 33, 2.6, 1.2, 0, inkFill);
    _tapered(canvas, 51.3, 37, 57.8, 38, 2.6, 1.2, 0, inkFill);
    _tapered(canvas, 51.8, 42, 58.3, 43, 2.6, 1.2, 0, inkFill);
    _tapered(canvas, 52.2, 47, 58.7, 48, 2.6, 1.2, 0, inkFill);
    _tapered(canvas, 52.8, 52, 59.0, 53, 2.6, 1.2, 0, inkFill);

    // --- Ears (bases tuck behind the head) ---
    void ear(double cx, double cy, double w, double h, double rot) {
      canvas.save();
      canvas.translate(_p(cx, cy).dx, _p(cx, cy).dy);
      canvas.rotate(rot);
      final r =
          Rect.fromCenter(center: Offset.zero, width: w * _sx, height: h * _sy);
      canvas.drawOval(r, _fill(_bodyCream));
      canvas.drawOval(r, _stroke(1.6));
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset.zero,
              width: w * 0.48 * _sx,
              height: h * 0.55 * _sy),
          _stroke(1.05));
      canvas.restore();
    }

    ear(19.5, 9, 9.5, 15, -0.30);
    ear(55.5, 8, 10, 14.5, 0.55);

    // --- Head ---
    final headRect =
        Rect.fromCenter(center: _p(38, 20), width: 46 * _sx, height: 35 * _sy);
    canvas.drawOval(headRect, _fill(_bodyCream));
    canvas.save();
    canvas.clipPath(Path()..addOval(headRect));
    // Forehead stripes sweeping down between the eyes.
    _tapered(canvas, 30, 4.5, 28.5, 17, 2.9, 0.6, -0.8, inkFill);
    _tapered(canvas, 36, 3.8, 35, 19, 3.0, 0.6, -0.4, inkFill);
    _tapered(canvas, 42, 3.8, 41.5, 19, 3.0, 0.6, 0.3, inkFill);
    _tapered(canvas, 47.5, 4.8, 47, 16.5, 2.7, 0.6, 0.8, inkFill);
    canvas.restore();
    canvas.drawOval(headRect, _stroke(1.7));
    // Cheek stripes.
    _tapered(canvas, 16.5, 15, 23, 16.3, 1.9, 0.5, 0, inkFill);
    _tapered(canvas, 16, 21.5, 22.5, 22.5, 1.9, 0.5, 0, inkFill);
    _tapered(canvas, 17, 27.5, 23, 28, 1.7, 0.5, 0, inkFill);
    _tapered(canvas, 59.5, 16, 53, 17.3, 1.9, 0.5, 0, inkFill);
    _tapered(canvas, 59, 22.5, 53.5, 23.5, 1.9, 0.5, 0, inkFill);

    // Muzzle: broad, cream like the body, two nostrils and a smile.
    _oval(canvas, 38, 31.5, 27, 13.5, _fill(_bodyCream));
    _oval(canvas, 38, 31.5, 27, 13.5, _stroke(1.6));
    _oval(canvas, 32.5, 30.3, 2.7, 3.5, inkFill);
    _oval(canvas, 43.5, 30.3, 2.7, 3.5, inkFill);
    final smile = Path();
    _move(smile, 34.6, 34.3);
    _quad(smile, 38, 36.6, 41.6, 34.3);
    canvas.drawPath(smile, _stroke(1.25));

    // Eyes, dark with a tiny highlight.
    _oval(canvas, 30, 22.5, 3.8, 4.8, inkFill);
    _oval(canvas, 46, 22.5, 3.8, 4.8, inkFill);
    _oval(canvas, 30.9, 21.4, 1.3, 1.3, _fill(Colors.white));
    _oval(canvas, 46.9, 21.4, 1.3, 1.3, _fill(Colors.white));

    // Tuft: a dark scribble on top of the head, between the ears.
    _oval(canvas, 40.5, 5.2, 9, 3.6, inkFill);
    _tapered(canvas, 37, 5.5, 33, 0.8, 2.0, 0.6, -0.6, inkFill);
    _tapered(canvas, 40.5, 5, 39.5, 0.4, 2.2, 0.6, -0.2, inkFill);
    _tapered(canvas, 44, 5.5, 46, 0.8, 2.0, 0.6, 0.5, inkFill);
    _tapered(canvas, 35, 6, 30.5, 2.8, 1.8, 0.5, -0.5, inkFill);
    _tapered(canvas, 46.5, 6.2, 50.5, 3, 1.8, 0.5, 0.5, inkFill);

    // --- Flowers scattered on the meadow, in front ---
    void flower(double cx, double cy) {
      for (final o in [
        [1.15, 0.0],
        [-1.15, 0.0],
        [0.0, 1.15],
        [0.0, -1.15],
      ]) {
        _oval(canvas, cx + o[0], cy + o[1], 2.1, 2.1, _fill(_terracotta));
      }
      _oval(canvas, cx, cy, 1.1, 1.1, _fill(_mustard));
    }

    flower(20, 107);
    flower(45, 108.5);
    flower(79, 105.8);
    for (final d in [
      [29.0, 105.0],
      [57.0, 107.0],
      [87.0, 108.0],
      [68.0, 109.5],
    ]) {
      _oval(canvas, d[0], d[1], 1.7, 1.7, _fill(_mustard));
    }
  }

  /// Blocky pixel zebra: the same front-facing pose built from
  /// chunky squares, quest-menu style. Grid: 24 columns x 27 rows.
  void _paintPixel(Canvas canvas, Size size) {
    final cell = size.width / 24;
    final body = Paint()..color = const Color(0xFFF2E3B3);
    final light = Paint()..color = const Color(0xFFFBF3D9);
    final dark = Paint()
      ..color = ink == const Color(0xFFF2E3B3)
          ? const Color(0xFF2A2118)
          : ink;
    final accent = Paint()..color = outline;
    final sage = Paint()..color = const Color(0xFF7A8B5A);
    final terra = Paint()..color = const Color(0xFFC2512C);

    void rect(double x, double y, double wCells, double hCells, Paint p) {
      canvas.drawRect(
        Rect.fromLTWH(x * cell, y * cell, wCells * cell, hCells * cell),
        p,
      );
    }

    // Meadow.
    rect(1, 25, 22, 1, sage);
    rect(1, 26, 22, 1, sage);
    rect(6, 25, 1, 1, terra);
    rect(17, 25, 1, 1, terra);
    rect(10, 26, 1, 1, accent);
    rect(14, 26, 1, 1, accent);
    // Legs: light pillars with a stripe band, a hoof row, and dark
    // top corners for definition.
    for (final c in [4.0, 9.0, 14.0, 18.0]) {
      rect(c, 20, 3, 5, body);
      rect(c, 22, 3, 1, dark);
      rect(c, 24, 3, 1, dark);
      rect(c, 20, 1, 1, dark);
      rect(c + 2, 20, 1, 1, dark);
    }
    // Body with tapered vertical stripes and a dark outline on the
    // sides and bottom, so the silhouette reads on parchment.
    rect(3, 13, 19, 7, body);
    rect(3, 13, 1, 7, dark);
    rect(21, 13, 1, 7, dark);
    rect(3, 19, 19, 1, dark);
    for (final c in [5.0, 8.0, 11.0, 14.0, 17.0, 19.0]) {
      rect(c, 13, 1, 5, dark);
    }
    rect(8, 18, 1, 1, dark);
    rect(14, 18, 1, 1, dark);
    // Neck with one diagonal stripe flow.
    rect(8, 9, 6, 4, body);
    rect(12, 10, 1, 1, dark);
    rect(11, 11, 1, 1, dark);
    rect(10, 12, 1, 1, dark);
    // Mane dashes beside the neck.
    rect(14, 5, 1, 1, dark);
    rect(14, 7, 1, 1, dark);
    rect(14, 9, 1, 1, dark);
    rect(14, 11, 1, 1, dark);
    // Head with a dark outline (features are drawn over it below).
    rect(5, 2, 12, 8, body);
    rect(5, 2, 12, 1, dark);
    rect(5, 2, 1, 8, dark);
    rect(16, 2, 1, 8, dark);
    // Ears with dark inners.
    rect(3, 0, 2, 3, body);
    rect(4, 1, 1, 1, dark);
    rect(17, 0, 2, 3, body);
    rect(17, 1, 1, 1, dark);
    // Tuft.
    rect(10, 0, 2, 1, dark);
    rect(10, 1, 3, 1, dark);
    // Forehead stripes (starting a row below the top outline, so
    // they read as stripes rather than part of the frame).
    for (final c in [8.0, 10.0, 12.0, 14.0]) {
      rect(c, 4, 1, 3, dark);
    }
    // Eyes.
    rect(7, 6, 1, 1, dark);
    rect(15, 6, 1, 1, dark);
    // Muzzle: lighter block inside the head, two nostrils, a smile.
    rect(8, 7, 6, 3, light);
    rect(9, 8, 1, 1, dark);
    rect(12, 8, 1, 1, dark);
    rect(10, 9, 2, 1, dark);
  }

  /// Clean line zebra: the same front-facing pose as a minimal
  /// medical-blue outline. Stripes are suggested with a few lines.
  void _paintLine(Canvas canvas, Size size) {
    final blue = _stroke(1.3, color: _clinicalBlue);
    final thin = _stroke(1.0, color: _clinicalBlue);
    final dot = _fill(_clinicalBlue);

    // Ground line with two grass hints.
    canvas.drawLine(_p(16, 103), _p(84, 103), thin);
    canvas.drawLine(_p(26, 103), _p(25, 100.5), thin);
    canvas.drawLine(_p(27.5, 103), _p(28.5, 100.8), thin);
    canvas.drawLine(_p(72, 103), _p(71, 100.5), thin);
    canvas.drawLine(_p(74.5, 103), _p(75.5, 100.8), thin);

    // Legs.
    for (final cx in [34.0, 46.0, 64.0, 78.0]) {
      final rect = Rect.fromLTRB(
          (cx - 4.3) * _sx, 79 * _sy, (cx + 4.3) * _sx, 103 * _sy);
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(3 * _sx)), blue);
      canvas.drawLine(_p(cx - 4, 93), _p(cx + 4, 93), thin);
      canvas.drawLine(_p(cx - 4, 99.5), _p(cx + 4, 99.5), thin);
    }

    // Body with three suggested stripes.
    final bodyRect =
        Rect.fromCenter(center: _p(61, 70), width: 65 * _sx, height: 41 * _sy);
    canvas.drawOval(bodyRect, blue);
    for (final s in [
      [50.0, 52.0, 47.0, 68.0, 48.0, 84.0],
      [62.0, 51.0, 60.0, 68.0, 61.0, 85.0],
      [74.0, 53.0, 72.0, 68.0, 72.0, 82.0],
    ]) {
      final path = Path();
      _move(path, s[0], s[1]);
      _quad(path, s[2], s[3], s[4], s[5]);
      canvas.drawPath(path, thin);
    }

    // Neck edges and two suggested stripes.
    final leftEdge = Path();
    _move(leftEdge, 29, 32);
    _quad(leftEdge, 26, 47, 29, 62);
    canvas.drawPath(leftEdge, blue);
    final rightEdge = Path();
    _move(rightEdge, 50, 33);
    _quad(rightEdge, 51, 46, 53, 59);
    canvas.drawPath(rightEdge, blue);
    for (final s in [
      [47.0, 37.0, 40.0, 47.0, 33.0, 55.0],
      [49.0, 45.0, 43.0, 53.0, 38.0, 60.0],
    ]) {
      final path = Path();
      _move(path, s[0], s[1]);
      _quad(path, s[2], s[3], s[4], s[5]);
      canvas.drawPath(path, thin);
    }
    // Mane dashes.
    canvas.drawLine(_p(52.5, 36), _p(56, 37), blue);
    canvas.drawLine(_p(53, 42), _p(56.5, 43), blue);
    canvas.drawLine(_p(53.5, 48), _p(57, 49), blue);

    // Ears.
    void ear(double cx, double cy, double w, double h, double rot) {
      canvas.save();
      canvas.translate(_p(cx, cy).dx, _p(cx, cy).dy);
      canvas.rotate(rot);
      final r =
          Rect.fromCenter(center: Offset.zero, width: w * _sx, height: h * _sy);
      canvas.drawOval(r, blue);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset.zero,
              width: w * 0.4 * _sx,
              height: h * 0.45 * _sy),
          thin);
      canvas.restore();
    }

    ear(20, 10.5, 9, 11.5, -0.22);
    ear(55, 10, 9.5, 11, 0.4);

    // Head, forehead stripes, tuft hint, eyes, muzzle.
    _oval(canvas, 38, 20, 46, 35, blue);
    for (final s in [
      [34.0, 5.0, 33.0, 11.0, 33.5, 17.0],
      [42.0, 5.0, 42.0, 11.0, 41.5, 17.0],
    ]) {
      final path = Path();
      _move(path, s[0], s[1]);
      _quad(path, s[2], s[3], s[4], s[5]);
      canvas.drawPath(path, thin);
    }
    canvas.drawLine(_p(36, 5), _p(34, 1.5), blue);
    canvas.drawLine(_p(40.5, 4.5), _p(40, 1), blue);
    canvas.drawLine(_p(45, 5), _p(47, 1.8), blue);
    _oval(canvas, 30, 22.5, 3.4, 3.4, dot);
    _oval(canvas, 46, 22.5, 3.4, 3.4, dot);
    _oval(canvas, 38, 31.5, 27, 13.5, blue);
    _oval(canvas, 32.5, 30.3, 2.2, 2.8, dot);
    _oval(canvas, 43.5, 30.3, 2.2, 2.8, dot);
    final smile = Path();
    _move(smile, 34.8, 34.4);
    _quad(smile, 38, 37, 41.4, 34.2);
    canvas.drawPath(smile, thin);
  }

  @override
  bool shouldRepaint(_ZebraPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.ink != ink ||
      oldDelegate.outline != outline ||
      oldDelegate.paper != paper;
}
