import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/hand_angles.dart';

/// Draws the clock face, the 12 hour marks and the three hands.
///
/// Only draws; holds no time-keeping logic (ADL ARCH-05).
class ClockPainter extends CustomPainter {
  const ClockPainter({required this.angles, required this.color});

  final HandAngles angles;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    final facePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.04
      ..color = color;
    canvas.drawCircle(center, radius * 0.96, facePaint);

    final markPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * 0.03
      ..color = color;
    for (var i = 0; i < 12; i++) {
      final angle = i * 30.0;
      canvas.drawLine(
        _point(center, radius * 0.82, angle),
        _point(center, radius * 0.9, angle),
        markPaint,
      );
    }

    _hand(canvas, center, angles.hour, radius * 0.5, radius * 0.06, color);
    _hand(canvas, center, angles.minute, radius * 0.75, radius * 0.04, color);
    _hand(
      canvas,
      center,
      angles.second,
      radius * 0.78,
      radius * 0.02,
      Colors.red,
    );

    canvas.drawCircle(center, radius * 0.05, Paint()..color = color);
  }

  void _hand(
    Canvas canvas,
    Offset center,
    double degrees,
    double length,
    double width,
    Color handColor,
  ) {
    canvas.drawLine(
      center,
      _point(center, length, degrees),
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..color = handColor,
    );
  }

  /// Point at [distance] from [center], [degrees] clockwise from 12 o'clock.
  Offset _point(Offset center, double distance, double degrees) {
    final radians = degrees * math.pi / 180;
    return Offset(
      center.dx + distance * math.sin(radians),
      center.dy - distance * math.cos(radians),
    );
  }

  @override
  bool shouldRepaint(ClockPainter oldDelegate) =>
      oldDelegate.angles.hour != angles.hour ||
      oldDelegate.angles.minute != angles.minute ||
      oldDelegate.angles.second != angles.second ||
      oldDelegate.color != color;
}
