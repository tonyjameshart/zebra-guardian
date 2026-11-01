import 'package:flutter/material.dart';

import '../theme.dart';

/// The Zebra Guardian mascot: an original zebra of our own, drawn in
/// code. Soft and storybook-simple in the Cute and Soft theme (cream
/// body, dark-brown stripes and outline, a terracotta muzzle), blocky
/// in Retro Fantasy, and a clean line drawing in Clinical Clean.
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
      size: Size(size, size * 0.8),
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
  const _ZebraPainter({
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
  static const Color _muzzle = Color(0xFFF0C8A8);
  static const Color _clinicalBlue = Color(0xFF1565C0);

  @override
  void paint(Canvas canvas, Size size) {
    switch (style) {
      case MascotStyle.pixel:
        _paintPixel(canvas, size);
      case MascotStyle.line:
        _paintLine(canvas, size);
      case MascotStyle.soft:
        _paintSoft(canvas, size);
    }
  }

  /// Soft storybook zebra, side profile facing left: rounded body,
  /// stripes, a short mane, one visible ear, a gentle eye.
  void _paintSoft(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..style = PaintingStyle.fill;

    // Legs.
    fill.color = _bodyCream;
    for (final x in [0.58, 0.78]) {
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * x, h * 0.68, w * 0.07, h * 0.26),
        Radius.circular(w * 0.03),
      );
      canvas.drawRRect(leg, fill);
      canvas.drawRRect(leg, stroke);
    }
    // Tail.
    final tail = Path()
      ..moveTo(w * 0.90, h * 0.38)
      ..quadraticBezierTo(w * 0.99, h * 0.52, w * 0.94, h * 0.70);
    canvas.drawPath(tail, stroke);
    fill.color = ink;
    canvas.drawCircle(Offset(w * 0.94, h * 0.72), w * 0.028, fill);

    // Body.
    final bodyRect = Rect.fromCenter(
      center: Offset(w * 0.60, h * 0.52),
      width: w * 0.62,
      height: h * 0.52,
    );
    fill.color = _bodyCream;
    canvas.drawOval(bodyRect, fill);
    // Stripes, clipped to the body.
    canvas.save();
    canvas.clipPath(Path()..addOval(bodyRect));
    final stripePaint = Paint()
      ..color = ink
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final x = w * (0.52 + i * 0.13);
      canvas.drawLine(
        Offset(x, h * 0.28),
        Offset(x - w * 0.05, h * 0.76),
        stripePaint,
      );
    }
    canvas.restore();
    canvas.drawOval(bodyRect, stroke);

    // Neck and head.
    final neck = Path()
      ..moveTo(w * 0.36, h * 0.52)
      ..quadraticBezierTo(w * 0.26, h * 0.34, w * 0.24, h * 0.24);
    canvas.drawPath(
      neck,
      Paint()
        ..color = _bodyCream
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.13
        ..strokeCap = StrokeCap.round,
    );
    // Mane: short strokes along the neck.
    final mane = Paint()
      ..color = ink
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final t = i / 3;
      final x = w * (0.33 - t * 0.07);
      final y = h * (0.46 - t * 0.20);
      canvas.drawLine(Offset(x + w * 0.05, y), Offset(x + w * 0.11, y - h * 0.05), mane);
    }
    // Ear.
    final ear = Path()
      ..moveTo(w * 0.28, h * 0.16)
      ..quadraticBezierTo(w * 0.33, h * 0.02, w * 0.38, h * 0.12)
      ..quadraticBezierTo(w * 0.33, h * 0.18, w * 0.28, h * 0.16)
      ..close();
    fill.color = _bodyCream;
    canvas.drawPath(ear, fill);
    canvas.drawPath(ear, stroke);
    // Head.
    final headRect = Rect.fromCenter(
      center: Offset(w * 0.22, h * 0.26),
      width: w * 0.30,
      height: h * 0.34,
    );
    fill.color = _bodyCream;
    canvas.drawOval(headRect, fill);
    canvas.drawOval(headRect, stroke);
    // Head stripes.
    canvas.save();
    canvas.clipPath(Path()..addOval(headRect));
    for (var i = 0; i < 2; i++) {
      final x = w * (0.22 + i * 0.06);
      canvas.drawLine(Offset(x, h * 0.08), Offset(x - w * 0.02, h * 0.30),
          Paint()..color = ink..strokeWidth = w * 0.028..strokeCap = StrokeCap.round);
    }
    canvas.restore();
    // Muzzle.
    final muzzleRect = Rect.fromCenter(
      center: Offset(w * 0.115, h * 0.335),
      width: w * 0.13,
      height: h * 0.17,
    );
    fill.color = _muzzle;
    canvas.drawOval(muzzleRect, fill);
    canvas.drawOval(muzzleRect, stroke);
    fill.color = ink;
    canvas.drawCircle(Offset(w * 0.10, h * 0.335), w * 0.011, fill);
    // Eye, with a highlight.
    canvas.drawCircle(Offset(w * 0.225, h * 0.235), w * 0.020, fill);
    fill.color = _bodyCream;
    canvas.drawCircle(Offset(w * 0.232, h * 0.228), w * 0.007, fill);
  }

  /// Blocky pixel zebra: the same profile built from chunky squares,
  /// quest-menu style.
  void _paintPixel(Canvas canvas, Size size) {
    final cell = size.width / 24;
    final body = Paint()..color = const Color(0xFFF2E3B3);
    final dark = Paint()..color = ink == const Color(0xFFF2E3B3)
        ? const Color(0xFF2A2118)
        : ink;
    final accent = Paint()..color = outline;

    void rect(double x, double y, double wCells, double hCells, Paint p) {
      canvas.drawRect(
        Rect.fromLTWH(x * cell, y * cell, wCells * cell, hCells * cell),
        p,
      );
    }

    // Legs.
    rect(13, 13, 2, 5, body);
    rect(19, 13, 2, 5, body);
    rect(13, 17, 2, 1, dark);
    rect(19, 17, 2, 1, dark);
    // Tail.
    rect(22, 7, 1, 5, body);
    rect(22, 12, 1, 1, dark);
    // Body.
    rect(8, 6, 14, 8, body);
    rect(8, 6, 14, 1, accent);
    // Stripes.
    rect(12, 6, 2, 8, dark);
    rect(16, 6, 2, 8, dark);
    rect(20, 6, 1, 8, dark);
    // Neck.
    rect(6, 4, 3, 6, body);
    rect(5, 3, 1, 5, dark); // mane
    // Head.
    rect(1, 2, 6, 4, body);
    rect(1, 5, 2, 2, accent); // muzzle block in quest gold
    rect(5, 1, 1, 1, body); // ear
    rect(3, 3, 1, 1, dark); // eye
    rect(4, 2, 1, 4, dark); // head stripe
  }

  /// Clean line zebra: outline only, in clinical blue-gray, no fills.
  void _paintLine(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final line = Paint()
      ..color = _clinicalBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.016
      ..strokeCap = StrokeCap.round;

    for (final x in [0.58, 0.78]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * x, h * 0.68, w * 0.07, h * 0.26),
          Radius.circular(w * 0.02),
        ),
        line,
      );
    }
    final bodyRect = Rect.fromCenter(
      center: Offset(w * 0.60, h * 0.52),
      width: w * 0.62,
      height: h * 0.52,
    );
    canvas.drawOval(bodyRect, line);
    canvas.save();
    canvas.clipPath(Path()..addOval(bodyRect));
    for (var i = 0; i < 3; i++) {
      final x = w * (0.52 + i * 0.13);
      canvas.drawLine(Offset(x, h * 0.28), Offset(x - w * 0.05, h * 0.76), line);
    }
    canvas.restore();
    final headRect = Rect.fromCenter(
      center: Offset(w * 0.22, h * 0.26),
      width: w * 0.30,
      height: h * 0.34,
    );
    canvas.drawOval(headRect, line);
    canvas.drawCircle(
      Offset(w * 0.225, h * 0.235),
      w * 0.014,
      Paint()..color = _clinicalBlue,
    );
    final ear = Path()
      ..moveTo(w * 0.28, h * 0.16)
      ..quadraticBezierTo(w * 0.33, h * 0.02, w * 0.38, h * 0.12)
      ..quadraticBezierTo(w * 0.33, h * 0.18, w * 0.28, h * 0.16)
      ..close();
    canvas.drawPath(ear, line);
  }

  @override
  bool shouldRepaint(_ZebraPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.ink != ink ||
      oldDelegate.outline != outline;
}
