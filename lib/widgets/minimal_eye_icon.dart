import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Minimal line-art password visibility eye icon:
/// - [isHidden] == false (visible): simple upper eyelid arc + open circle.
/// - [isHidden] == true (hidden): simple closed downward arc + diagonal stroke.
class MinimalEyeIcon extends StatelessWidget {
  const MinimalEyeIcon({
    super.key,
    required this.isHidden,
    this.size = 22,
    this.color = Colors.black,
    this.strokeWidth = 1.6,
  });

  final bool isHidden;
  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MinimalEyePainter(
          isHidden: isHidden,
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _MinimalEyePainter extends CustomPainter {
  const _MinimalEyePainter({
    required this.isHidden,
    required this.color,
    required this.strokeWidth,
  });

  final bool isHidden;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width / 2;
    final cy = size.height / 2;

    if (isHidden) {
      // Closed minimal eyelid (gentle downward curve).
      final lidPath = Path()
        ..moveTo(size.width * 0.14, cy - size.height * 0.02)
        ..quadraticBezierTo(
          cx,
          cy + size.height * 0.30,
          size.width * 0.86,
          cy - size.height * 0.02,
        );
      canvas.drawPath(lidPath, paint);
    } else {
      // Upper arc matching the minimal reference icon.
      final arcRect = Rect.fromCenter(
        center: Offset(cx, cy + size.height * 0.10),
        width: size.width * 0.78,
        height: size.height * 0.62,
      );
      canvas.drawArc(arcRect, math.pi * 1.08, math.pi * 0.84, false, paint);

      // Small open circle (pupil/iris) nestled underneath the arc.
      canvas.drawCircle(
        Offset(cx, cy + size.height * 0.09),
        size.width * 0.17,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MinimalEyePainter oldDelegate) =>
      oldDelegate.isHidden != isHidden ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
