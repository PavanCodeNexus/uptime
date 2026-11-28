import 'package:flutter/material.dart';

/// Custom-painted UPTIME U-Gear-Wrench-Green-Crescent brand mark matching the official logo.
class UptimeBrandLogo extends StatelessWidget {
  final double size;

  const UptimeBrandLogo({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF05070B),
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: const Color(0xFF1E293B), width: 1.2),
      ),
      padding: EdgeInsets.all(size * 0.12),
      child: CustomPaint(painter: _UptimeLogoPainter()),
    );
  }
}

class _UptimeLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100.0;
    canvas.save();
    canvas.scale(s, s);

    // Electric-blue U + gear body
    final uPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0096FF), Color(0xFF1D4ED8)],
      ).createShader(const Rect.fromLTWH(15, 10, 75, 75));

    final uPath = Path()
      ..moveTo(52, 14)
      ..lineTo(60, 11)
      ..lineTo(65, 18)
      ..lineTo(73, 14)
      ..lineTo(79, 22)
      ..lineTo(75, 29)
      ..lineTo(84, 32)
      ..lineTo(85, 41)
      ..lineTo(78, 45)
      ..lineTo(84, 52)
      ..lineTo(80, 60)
      ..lineTo(72, 60)
      ..cubicTo(72, 74, 59, 83, 45, 83)
      ..cubicTo(29, 83, 18, 72, 18, 55)
      ..lineTo(18, 25)
      ..lineTo(35, 25)
      ..lineTo(35, 54)
      ..cubicTo(35, 63, 40, 68, 48, 68)
      ..cubicTo(57, 68, 64, 60, 64, 49)
      ..cubicTo(64, 38, 56, 30, 46, 30)
      ..lineTo(42, 18)
      ..close();
    canvas.drawPath(uPath, uPaint);

    // Inner dark-navy wrench
    final wrenchPaint = Paint()..color = const Color(0xFF0B2545);
    final wrenchPath = Path()
      ..moveTo(44, 37)
      ..cubicTo(39, 37, 36, 41, 37, 46)
      ..cubicTo(38, 49, 40, 51, 42, 52)
      ..lineTo(42, 65)
      ..lineTo(50, 65)
      ..lineTo(50, 52)
      ..cubicTo(52, 51, 54, 49, 55, 46)
      ..cubicTo(56, 41, 53, 37, 48, 37)
      ..lineTo(48, 43)
      ..lineTo(44, 43)
      ..close();
    canvas.drawPath(wrenchPath, wrenchPaint);

    // Vibrant green inner crescent arc
    final greenPaint = Paint()..color = const Color(0xFF46B900);
    final greenPath = Path()
      ..moveTo(53, 30)
      ..cubicTo(64, 33, 70, 44, 67, 56)
      ..cubicTo(65, 63, 60, 68, 53, 71)
      ..cubicTo(60, 65, 63, 57, 62, 48)
      ..cubicTo(61, 40, 58, 34, 53, 30)
      ..close();
    canvas.drawPath(greenPath, greenPaint);

    // Bright-blue bottom orbital swoosh
    final swooshPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [Color(0xFF00B4FF), Color(0xFF1E40AF)],
      ).createShader(const Rect.fromLTWH(8, 60, 70, 32));
    final swooshPath = Path()
      ..moveTo(17, 65)
      ..cubicTo(7, 73, 8, 86, 22, 89)
      ..cubicTo(38, 92, 61, 82, 76, 62)
      ..cubicTo(61, 76, 41, 83, 25, 81)
      ..cubicTo(15, 80, 12, 73, 17, 65)
      ..close();
    canvas.drawPath(swooshPath, swooshPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
