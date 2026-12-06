import 'dart:math' as math;

import 'package:flutter/material.dart';

class RunnerPainter extends CustomPainter {
  RunnerPainter(this.stride) : super(repaint: stride);

  final Animation<double>? stride;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 40);

    final front = Paint()
      ..color = const Color(0xffefffff)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    final back = Paint()
      ..color = const Color(0xff9feaff)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;

    canvas.drawLine(const Offset(14.5, 38), const Offset(49.5, 38), back);
    final animation = stride;
    if (animation == null) {
      const shoulder = Offset(32, 13);
      const hip = Offset(32, 24);
      canvas.drawCircle(const Offset(32, 7), 3.5, front);
      canvas.drawLine(shoulder, hip, front);
      canvas.drawLine(shoulder, const Offset(26, 23), back);
      canvas.drawLine(shoulder, const Offset(38, 23), front);
      canvas.drawLine(hip, const Offset(28, 36), back);
      canvas.drawLine(hip, const Offset(36, 36), front);
      canvas.restore();
      return;
    }

    final phase = animation.value * 2 * math.pi;
    final swing = math.sin(phase);
    final bounce = 1.7 * math.cos(phase * 2);
    final hip = Offset(29, 22 + bounce);
    final shoulder = Offset(36, 11 + bounce);
    canvas.drawLine(const Offset(5, 18), const Offset(16, 18), back);
    canvas.drawLine(const Offset(9, 24), const Offset(19, 24), back);

    void limb(Offset start, Offset joint, Offset end, Paint paint) {
      canvas.drawLine(start, joint, paint);
      canvas.drawLine(joint, end, paint);
    }

    void leg(double swing, Paint paint) {
      limb(hip, hip + Offset(3 + 8 * swing, 6),
        hip + Offset(12 * swing, 13 - 4 * math.max(0, -swing)), paint);
    }

    void arm(double swing, Paint paint) {
      final elbow = shoulder + Offset(-3 + 6 * swing, 6);
      limb(shoulder, elbow, elbow + const Offset(6, -3), paint);
    }

    leg(-swing, back);
    arm(swing, back);
    canvas.drawLine(shoulder, hip, front);
    canvas.drawCircle(shoulder + const Offset(3, -6), 3.5, front);
    leg(swing, front);
    arm(-swing, front);
    canvas.restore();
  }

  @override
  bool shouldRepaint(RunnerPainter oldDelegate) => oldDelegate.stride != stride;
}
