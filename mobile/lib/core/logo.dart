import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Original MamaCare logo: a mother holding her newborn, drawn in code (no image file needed).
class MamaLogo extends StatelessWidget {
  const MamaLogo({super.key, this.size = 110});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    Paint fill(int argb) => Paint()..color = Color(argb);
    Paint stroke(int argb, double w) => Paint()
      ..color = Color(argb)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;

    // Soft round background.
    canvas.drawCircle(const Offset(50, 50), 48, fill(0xFFF3E5F5));

    // Hair bun and hair.
    canvas.drawCircle(const Offset(50, 19), 6.5, fill(0xFF4E342E));
    canvas.drawCircle(const Offset(50, 36), 16, fill(0xFF4E342E));

    // Mother's body (shoulders).
    final body = Path()
      ..moveTo(17, 94)
      ..cubicTo(17, 68, 31, 58, 50, 58)
      ..cubicTo(69, 58, 83, 68, 83, 94)
      ..close();
    canvas.drawPath(body, fill(0xFF8E6C9E));

    // Neck and face.
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(45, 49, 10, 12), const Radius.circular(4)),
      fill(0xFFF2C6A0),
    );
    canvas.drawCircle(const Offset(50, 41), 13.5, fill(0xFFF2C6A0));
    // Closed, smiling eyes and a small smile.
    canvas.drawArc(const Rect.fromLTWH(41.5, 38, 6, 5), 0.2, math.pi - 0.4, false, stroke(0xFF4E342E, 1.3));
    canvas.drawArc(const Rect.fromLTWH(52.5, 38, 6, 5), 0.2, math.pi - 0.4, false, stroke(0xFF4E342E, 1.3));
    canvas.drawArc(const Rect.fromLTWH(45, 44, 10, 6), 0.3, math.pi - 0.6, false, stroke(0xFFC2185B, 1.4));

    // Swaddled baby lying across her arms.
    canvas.save();
    canvas.translate(50, 77);
    canvas.rotate(-0.28);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 46, height: 22),
      fill(0xFFFFF3E0),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 46, height: 22),
      stroke(0xFFE1BEE7, 1.4),
    );
    canvas.restore();
    // Baby's head with a little cap.
    canvas.drawCircle(const Offset(68, 68), 8, fill(0xFFF8D5B8));
    canvas.drawArc(const Rect.fromLTWH(60, 60, 16, 14), math.pi, math.pi, true, fill(0xFFF48FB1));
    canvas.drawCircle(const Offset(65.5, 70), 0.9, fill(0xFF4E342E));
    canvas.drawCircle(const Offset(70.5, 70), 0.9, fill(0xFF4E342E));

    // Her arm holding the baby.
    canvas.drawArc(const Rect.fromLTWH(22, 64, 42, 30), 0.2, 2.2, false, stroke(0xFF7A5A8A, 7));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
