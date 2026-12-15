import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Small original illustrations, drawn in code, one for each kind of page.
enum ArtKind { auth, profile, home, checkin, baby, tips, chart }

class PageArt extends StatelessWidget {
  const PageArt(this.kind, {super.key, this.size = 100});

  final ArtKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ArtPainter(kind)),
    );
  }
}

Paint _fill(int argb) => Paint()..color = Color(argb);

Paint _stroke(int argb, double w) => Paint()
  ..color = Color(argb)
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

/// A four-pointed sparkle.
void _star(Canvas c, double x, double y, double s, Paint p) {
  final path = Path()
    ..moveTo(x, y - s)
    ..quadraticBezierTo(x, y, x + s, y)
    ..quadraticBezierTo(x, y, x, y + s)
    ..quadraticBezierTo(x, y, x - s, y)
    ..quadraticBezierTo(x, y, x, y - s);
  c.drawPath(path, p);
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.kind);

  final ArtKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    switch (kind) {
      case ArtKind.auth:
        _auth(canvas);
      case ArtKind.profile:
        _profile(canvas);
      case ArtKind.home:
        _home(canvas);
      case ArtKind.checkin:
        _checkin(canvas);
      case ArtKind.baby:
        _baby(canvas);
      case ArtKind.tips:
        _tips(canvas);
      case ArtKind.chart:
        _chart(canvas);
    }
  }

  // A heart with sparkles.
  void _auth(Canvas c) {
    c.drawCircle(const Offset(50, 50), 48, _fill(0xFFFCE4EC));
    final heart = Path()
      ..moveTo(50, 80)
      ..cubicTo(16, 56, 22, 26, 40, 26)
      ..cubicTo(46, 26, 50, 30, 50, 35)
      ..cubicTo(50, 30, 54, 26, 60, 26)
      ..cubicTo(78, 26, 84, 56, 50, 80)
      ..close();
    c.drawPath(heart, _fill(0xFFEC407A));
    c.drawArc(const Rect.fromLTWH(30, 34, 14, 14), math.pi, math.pi / 2, false, _stroke(0xFFFFFFFF, 2.4));
    _star(c, 22, 24, 6, _fill(0xFFFFC107));
    _star(c, 80, 20, 5, _fill(0xFFFFC107));
    _star(c, 82, 72, 4, _fill(0xFFFFC107));
  }

  // A calendar with a highlighted day.
  void _profile(Canvas c) {
    c.drawCircle(const Offset(50, 50), 48, _fill(0xFFE0F2F1));
    final box = RRect.fromRectAndRadius(const Rect.fromLTWH(22, 26, 56, 52), const Radius.circular(7));
    c.drawRRect(box, _fill(0xFFFFFFFF));
    c.drawRRect(box, _stroke(0xFF26A69A, 2));
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(22, 26, 56, 15), const Radius.circular(7)),
      _fill(0xFF26A69A),
    );
    c.drawRect(const Rect.fromLTWH(22, 34, 56, 7), _fill(0xFF26A69A));
    for (final x in [36.0, 60.0]) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 19, 5, 13), const Radius.circular(2.5)),
        _fill(0xFF00796B),
      );
    }
    for (final y in [51.0, 61.0, 71.0]) {
      for (final x in [34.0, 50.0, 66.0]) {
        final highlight = x == 50.0 && y == 61.0;
        c.drawCircle(Offset(x, y), highlight ? 5 : 2.6, _fill(highlight ? 0xFFEC407A : 0xFFB2DFDB));
      }
    }
  }

  // A rainbow between two clouds.
  void _home(Canvas c) {
    c.drawCircle(const Offset(50, 50), 48, _fill(0xFFE3F2FD));
    const colors = [0xFFEF5350, 0xFFFFB74D, 0xFFFFF176, 0xFF81C784];
    for (var i = 0; i < colors.length; i++) {
      c.drawArc(
        Rect.fromCircle(center: const Offset(50, 68), radius: 36.0 - i * 6),
        math.pi,
        math.pi,
        false,
        _stroke(colors[i], 6),
      );
    }
    final cloud = _fill(0xFFFFFFFF);
    for (final o in const [
      [18.0, 74.0, 7.0],
      [26.0, 70.0, 9.0],
      [35.0, 75.0, 6.0],
      [65.0, 75.0, 6.0],
      [74.0, 70.0, 9.0],
      [82.0, 74.0, 7.0],
    ]) {
      c.drawCircle(Offset(o[0], o[1]), o[2], cloud);
    }
    c.drawRect(const Rect.fromLTWH(18, 74, 17, 7), cloud);
    c.drawRect(const Rect.fromLTWH(65, 74, 17, 7), cloud);
  }

  // A crescent moon and stars.
  void _checkin(Canvas c) {
    c.drawCircle(const Offset(50, 50), 48, _fill(0xFFE8EAF6));
    c.drawCircle(const Offset(46, 52), 24, _fill(0xFFFFD54F));
    c.drawCircle(const Offset(58, 45), 20, _fill(0xFFE8EAF6));
    _star(c, 72, 26, 7, _fill(0xFFFFB300));
    _star(c, 80, 58, 5, _fill(0xFFFFB300));
    _star(c, 28, 22, 4, _fill(0xFFFFB300));
  }

  // A sleeping baby face with a little cap.
  void _baby(Canvas c) {
    c.drawCircle(const Offset(50, 50), 48, _fill(0xFFFFF3E0));
    c.drawCircle(const Offset(22, 60), 4.5, _fill(0xFFFFE0B2));
    c.drawCircle(const Offset(78, 60), 4.5, _fill(0xFFFFE0B2));
    c.drawCircle(const Offset(50, 56), 28, _fill(0xFFFFE0B2));
    c.drawArc(Rect.fromCircle(center: const Offset(50, 56), radius: 28), math.pi, math.pi, true, _fill(0xFFF48FB1));
    c.drawCircle(const Offset(50, 24), 5, _fill(0xFFFFFFFF));
    c.drawArc(const Rect.fromLTWH(35, 58, 12, 8), 0.2, math.pi - 0.4, false, _stroke(0xFF5D4037, 1.8));
    c.drawArc(const Rect.fromLTWH(53, 58, 12, 8), 0.2, math.pi - 0.4, false, _stroke(0xFF5D4037, 1.8));
    c.drawCircle(const Offset(35, 70), 4.5, _fill(0x66F48FB1));
    c.drawCircle(const Offset(65, 70), 4.5, _fill(0x66F48FB1));
    c.drawArc(const Rect.fromLTWH(44, 68, 12, 9), 0.3, math.pi - 0.6, false, _stroke(0xFFC2185B, 1.6));
  }

  // Rising bars with a sparkle.
  void _chart(Canvas c) {
    c.drawCircle(const Offset(50, 50), 48, _fill(0xFFE8F5E9));
    const bars = [
      [26.0, 56.0, 0xFF81C784],
      [41.0, 44.0, 0xFF4DB6AC],
      [56.0, 34.0, 0xFF64B5F6],
      [71.0, 22.0, 0xFF9575CD],
    ];
    for (final b in bars) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(b[0].toDouble(), b[1].toDouble(), b[0].toDouble() + 11, 78), const Radius.circular(4)),
        _fill(b[2].toInt()),
      );
    }
    c.drawLine(const Offset(20, 80), const Offset(82, 80), _stroke(0xFF78909C, 2));
    _star(c, 78, 16, 6, _fill(0xFFFFB300));
  }

  // A light bulb with rays.
  void _tips(Canvas c) {
    c.drawCircle(const Offset(50, 50), 48, _fill(0xFFFFFDE7));
    for (final deg in [-160.0, -130.0, -100.0, -80.0, -50.0, -20.0]) {
      final a = deg * math.pi / 180;
      c.drawLine(
        Offset(50 + 28 * math.cos(a), 42 + 28 * math.sin(a)),
        Offset(50 + 36 * math.cos(a), 42 + 36 * math.sin(a)),
        _stroke(0xFFFFB300, 3),
      );
    }
    c.drawCircle(const Offset(50, 42), 19, _fill(0xFFFFD54F));
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(41, 58, 18, 9), const Radius.circular(3)),
      _fill(0xFFFFD54F),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(41, 66, 18, 7), const Radius.circular(3)),
      _fill(0xFF9E9E9E),
    );
    c.drawArc(const Rect.fromLTWH(38, 31, 12, 12), math.pi, math.pi / 2, false, _stroke(0xFFFFFFFF, 2.4));
    final heart = Path()
      ..moveTo(50, 52)
      ..cubicTo(42, 46, 44, 38, 48, 38)
      ..cubicTo(49.5, 38, 50, 39, 50, 40)
      ..cubicTo(50, 39, 50.5, 38, 52, 38)
      ..cubicTo(56, 38, 58, 46, 50, 52)
      ..close();
    c.drawPath(heart, _fill(0xFFEC407A));
  }

  @override
  bool shouldRepaint(covariant _ArtPainter oldDelegate) => oldDelegate.kind != kind;
}
