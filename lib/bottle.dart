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
    const drawingWidth = 264.0;
    const drawingHeight = 282.0;
    final scale = math.min(size.width / drawingWidth, size.height / drawingHeight);
    canvas.save();
    canvas.translate(
      (size.width - drawingWidth * scale) / 2,
      (size.height - drawingHeight * scale) / 2,
    );
    canvas.scale(scale);
    canvas.translate(-32, -18);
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

    final bottle = Path()..moveTo(137, 91)..lineTo(191, 91)
      ..lineTo(191, 108)..cubicTo(191, 124, 241, 123, 241, 151)
      ..lineTo(241, 260)..quadraticBezierTo(241, 283, 218, 283)
      ..lineTo(110, 283)..quadraticBezierTo(87, 283, 87, 260)
      ..lineTo(87, 151)..cubicTo(87, 123, 137, 124, 137, 108)..close();

    canvas.drawOval(const Rect.fromLTWH(77, 279, 174, 19),
      Paint()..color = const Color(0x44072068)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
    canvas.drawPath(bottle, Paint()..shader = const LinearGradient(
      colors: [Color(0xb1ffffff), Color(0x336de7ff), Color(0x9adafcff)],
    ).createShader(const Rect.fromLTWH(87, 100, 154, 183)));
    canvas.save();
    canvas.clipPath(bottle);
    final surface = 277.0 - fraction.clamp(0.0, 1.0).toDouble() * 143;
    if (fraction > 0) {
      final wave = injecting ? 4 + math.sin(progress * math.pi * 10) * 4 : 4.0;
      final liquid = Path()..moveTo(81, surface)
        ..cubicTo(125, surface + wave, 149, surface - wave, 179, surface)
        ..quadraticBezierTo(207, surface + wave, 247, surface - 2)
        ..lineTo(247, 288)..lineTo(81, 288)..close();
      canvas.drawPath(liquid, Paint()..shader = const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xff8bf9ff), Color(0xff29cfee), Color(0xff187bdd)],
      ).createShader(Rect.fromLTWH(81, surface, 166, 288 - surface)));
      for (final point in const [Offset(121, 262), Offset(193, 244), Offset(147, 272),
        Offset(203, 264), Offset(182, 259), Offset(136, 251)]) {
        if (point.dy > surface + 3) canvas.drawCircle(point, 2.5, line);
      }
    }
    for (var i = 0; i < 6; i++) {
      final y = 163.0 + 17 * i;
      canvas.drawLine(Offset(216, y), Offset(i.isEven ? 229 : 225, y),
        Paint()..color = const Color(0xaaefffff)..strokeWidth = 1.4);
    }
    canvas.restore();
    canvas.drawPath(bottle, Paint()..color = const Color(0xffd8fcff)
      ..style = PaintingStyle.stroke..strokeWidth = 2.4);

    const channels = [
      (label: 'Na+', color: Color(0xffd5fb6e), inlet: 114.0, outlet: 146.0),
      (label: 'K+', color: Color(0xffffc6fb), inlet: 164.0, outlet: 164.0),
      (label: 'Cl−', color: Color(0xffb5f0ff), inlet: 214.0, outlet: 182.0),
    ];
    final tubes = <Path>[];
    for (final channel in channels) {
      final tube = Path()
        ..moveTo(channel.inlet, 46)
        ..cubicTo(channel.inlet, 67, channel.outlet, 64, channel.outlet, 81)
        ..lineTo(channel.outlet, 118);
      tubes.add(tube);
      canvas.drawPath(tube, Paint()..strokeWidth = 9..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round..color = const Color(0xff05398a));
      canvas.drawPath(tube, Paint()..strokeWidth = 4.5..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round..color = channel.color);
      final label = TextPainter(
        text: TextSpan(text: channel.label, style: TextStyle(
          fontFamily: fontFamily, fontSize: 12,
          fontWeight: FontWeight.w800, color: channel.color,
        )),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(channel.inlet - label.width / 2, 22));
      label.dispose();
    }

    canvas.drawRRect(RRect.fromRectAndRadius(
      const Rect.fromLTWH(130, 82, 68, 15), const Radius.circular(6),
    ), Paint()..shader = const LinearGradient(
      colors: [Color(0xff83eaff), Color(0xffe4fcff), Color(0xff51a5df)],
    ).createShader(const Rect.fromLTWH(130, 82, 68, 15)));
    final reflection = Path()..moveTo(100, 170)..lineTo(100, 155)
      ..quadraticBezierTo(99, 141, 119, 134);
    canvas.drawPath(reflection, Paint()..color = const Color(0xaaffffff)
      ..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round);

    if (injecting) {
      final metrics = [for (final tube in tubes) tube.computeMetrics().first];
      for (var i = 0; i < 12; i++) {
        final channel = i % channels.length;
        final t = progress * 1.9 - (i ~/ channels.length) * .22 - channel * .025;
        if (t <= 0 || t >= 1) continue;
        final Offset point;
        if (t < .35) {
          final metric = metrics[channel];
          point = metric.getTangentForOffset(metric.length * t / .35)!.position;
        } else {
          final fall = (t - .35) / .65;
          point = Offset(channels[channel].outlet + (channel - 1) * 21 * fall,
            118 + (surface - 118) * fall);
        }
        final color = i < 9 ? channels[channel].color : const Color(0xffd7ffff);
        canvas.drawCircle(point, 8, Paint()..color = color.withValues(alpha: .45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        canvas.drawCircle(point, t < .35 ? 2.8 : 4.0, Paint()..color = color);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BottlePainter oldDelegate) =>
    oldDelegate.fraction != fraction || oldDelegate.progress != progress ||
    oldDelegate.injecting != injecting || oldDelegate.fontFamily != fontFamily;
}
