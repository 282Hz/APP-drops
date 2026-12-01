import 'dart:math' as math;

import 'package:flutter/material.dart';

class BottlePainter extends CustomPainter {
  const BottlePainter({
    required this.fraction, required this.progress, required this.injecting,
    this.fontFamily,
  });

  final double fraction;
  final double progress;
  final bool injecting;
  final String? fontFamily;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 330, size.height / 330);
    canvas.save();
    canvas.translate((size.width - 330 * scale) / 2, (size.height - 330 * scale) / 2);
    canvas.scale(scale);
    final halo = Paint()..shader = const RadialGradient(
      colors: [Color(0x880cf9ff), Color(0x000cf9ff)],
    ).createShader(const Rect.fromLTWH(14, 12, 302, 300));
    canvas.drawCircle(const Offset(165, 162), 150, halo);
    final line = Paint()..color = const Color(0x44b6f4ff)
      ..style = PaintingStyle.stroke..strokeWidth = 1;
    canvas.drawCircle(const Offset(165, 164), 101, line);
    canvas.drawCircle(const Offset(165, 164), 123, line);
    for (final point in const [Offset(62, 92), Offset(249, 197), Offset(72, 221),
      Offset(255, 108), Offset(102, 59), Offset(227, 268)]) {
      canvas.drawCircle(point, 3, line);
      canvas.drawCircle(point, 1, Paint()..color = const Color(0x99e8ffff));
    }

    final tube = Path()..moveTo(289, 89)..lineTo(289, 59)
      ..quadraticBezierTo(289, 43, 272, 43)..lineTo(185, 43)
      ..quadraticBezierTo(164, 43, 164, 64)..lineTo(164, 109);
    final pipe = Paint()..strokeWidth = 10..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round..color = const Color(0xff05398a);
    canvas.drawPath(tube, pipe);
    canvas.drawPath(tube, Paint()..strokeWidth = 5..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round..color = const Color(0xff9df3ff));
    canvas.drawRRect(RRect.fromRectAndRadius(
      const Rect.fromLTWH(274, 79, 30, 38), const Radius.circular(9),
    ), Paint()..color = const Color(0xff093b87));
    canvas.drawRRect(RRect.fromRectAndRadius(
      const Rect.fromLTWH(278, 84, 22, 28), const Radius.circular(6),
    ), Paint()..color = const Color(0xffc8f7ff));
    canvas.drawCircle(const Offset(289, 97), 4,
      Paint()..color = injecting ? const Color(0xff00b49d) : const Color(0xff258bd0));

    final bottle = Path()..moveTo(137, 91)..lineTo(191, 91)
      ..lineTo(191, 108)..cubicTo(191, 124, 228, 123, 228, 151)
      ..lineTo(228, 260)..quadraticBezierTo(228, 283, 207, 283)
      ..lineTo(121, 283)..quadraticBezierTo(100, 283, 100, 260)
      ..lineTo(100, 151)..cubicTo(100, 123, 137, 124, 137, 108)..close();

    canvas.drawOval(const Rect.fromLTWH(86, 279, 156, 19),
      Paint()..color = const Color(0x44072068)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
    canvas.drawPath(bottle, Paint()..shader = const LinearGradient(
      colors: [Color(0xb1ffffff), Color(0x336de7ff), Color(0x9adafcff)],
    ).createShader(const Rect.fromLTWH(100, 100, 128, 183)));
    canvas.save();
    canvas.clipPath(bottle);
    final surface = 277.0 - fraction.clamp(0.0, 1.0).toDouble() * 143;
    final wave = injecting ? 4 + math.sin(progress * math.pi * 10) * 4 : 4.0;
    final liquid = Path()..moveTo(94, surface)
      ..cubicTo(125, surface + wave, 149, surface - wave, 179, surface)
      ..quadraticBezierTo(207, surface + wave, 239, surface - 2)
      ..lineTo(239, 288)..lineTo(94, 288)..close();
    canvas.drawPath(liquid, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xff8bf9ff), Color(0xff29cfee), Color(0xff187bdd)],
    ).createShader(Rect.fromLTWH(94, surface, 145, 288 - surface)));
    for (final point in const [Offset(121, 262), Offset(193, 244), Offset(147, 272),
      Offset(203, 264), Offset(182, 259), Offset(136, 251)]) {
      if (point.dy > surface + 3) canvas.drawCircle(point, 2.5, line);
    }
    for (var i = 0; i < 6; i++) {
      final y = 163.0 + 17 * i;
      canvas.drawLine(Offset(203, y), Offset(i.isEven ? 216 : 212, y),
        Paint()..color = const Color(0xaaefffff)..strokeWidth = 1.4);
    }
    canvas.restore();
    canvas.drawPath(bottle, Paint()..color = const Color(0xffd8fcff)
      ..style = PaintingStyle.stroke..strokeWidth = 2.4);
    canvas.drawRRect(RRect.fromRectAndRadius(
      const Rect.fromLTWH(130, 82, 68, 15), const Radius.circular(6),
    ), Paint()..shader = const LinearGradient(
      colors: [Color(0xff83eaff), Color(0xffe4fcff), Color(0xff51a5df)],
    ).createShader(const Rect.fromLTWH(130, 82, 68, 15)));
    final reflection = Path()..moveTo(112, 170)..lineTo(112, 155)
      ..quadraticBezierTo(111, 141, 130, 134);
    canvas.drawPath(reflection, Paint()..color = const Color(0xaaffffff)
      ..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round);

    if (injecting) {
      final metric = tube.computeMetrics().first;
      const symbols = ['Na+', 'K+', 'Cl−', 'H2O'];
      const colors = [Color(0xffd5fb6e), Color(0xffffc6fb),
        Color(0xffb5f0ff), Color(0xffd7ffff)];
      for (var i = 0; i < 12; i++) {
        final t = progress * 1.9 - i * .085;
        if (t <= 0 || t >= 1) continue;
        final Offset point;
        if (t < .57) {
          point = metric.getTangentForOffset(metric.length * t / .57)!.position;
        } else {
          final fall = (t - .57) / .43;
          point = Offset(164 + math.sin(i * 1.9) * 37 * fall, 108 + (surface - 93) * fall);
        }
        final color = colors[i % colors.length];
        canvas.drawCircle(point, 9, Paint()..color = color.withValues(alpha: .45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        canvas.drawCircle(point, 5, Paint()..color = color);
        if (i < 4 && t > .62) {
          final label = TextPainter(
            text: TextSpan(text: symbols[i], style: TextStyle(
              fontFamily: fontFamily, fontSize: 10,
              fontWeight: FontWeight.w800, color: Colors.white,
            )),
            textDirection: TextDirection.ltr,
          )..layout();
          label.paint(canvas, point + const Offset(7, -10));
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BottlePainter oldDelegate) =>
    oldDelegate.fraction != fraction || oldDelegate.progress != progress ||
    oldDelegate.injecting != injecting || oldDelegate.fontFamily != fontFamily;
}
