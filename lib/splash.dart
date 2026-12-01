import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

const dropsLogo = AssetImage('assets/brand/drops-logo.webp');
const _artSize = 2048.0;
const _smileTip = Offset(1565, 1090);

class DropsSplash extends StatefulWidget {
  const DropsSplash({
    super.key,
    required this.backgroundColor,
    required this.wordmarkColor,
    required this.onFinished,
  });

  final Color backgroundColor;
  final Color wordmarkColor;
  final VoidCallback onFinished;

  @override
  State<DropsSplash> createState() => _DropsSplashState();
}

class _DropsSplashState extends State<DropsSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  bool _loadingLogo = false;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2650),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onFinished();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadingLogo) return;
    _loadingLogo = true;
    precacheImage(dropsLogo, context).then((_) {
      if (mounted) _animation.forward();
    });
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: widget.backgroundColor,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                final t = _animation.value;
                final pop = const Interval(.64, .83).transform(t);
                final logoScale = 1.0 + .11 * math.sin(math.pi * pop);
                final wordScale = .76 + .24 * Curves.easeOutBack.transform(pop);
                final flash = const Interval(.84, .975).transform(t);
                const logo = Image(image: dropsLogo, excludeFromSemantics: true);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: logoScale,
                      child: SizedBox.square(
                        dimension: 228,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (t >= .64)
                              logo
                            else
                              ClipPath(clipper: _LogoReveal(t), child: logo),
                            if (flash > 0 && flash < 1)
                              CustomPaint(painter: _Sparkle(flash)),
                          ],
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: wordScale,
                      child: Opacity(
                        opacity: const Interval(.64, .73, curve: Curves.easeOut).transform(t),
                        child: Text(
                          'DROPS',
                          style: TextStyle(
                            color: widget.wordmarkColor,
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 5,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

class _LogoReveal extends CustomClipper<Path> {
  const _LogoReveal(this.progress);

  final double progress;

  @override
  Path getClip(Size size) {
    final mask = Path();
    for (final stroke in _strokes) {
      final fraction = stroke.interval.transform(progress);
      if (fraction == 0) continue;
      mask.addPath(stroke.reveal(fraction), Offset.zero);
    }
    return mask.transform(Matrix4.diagonal3Values(
      size.width / _artSize, size.height / _artSize, 1,
    ).storage);
  }

  @override
  bool shouldReclip(_LogoReveal oldClipper) => oldClipper.progress != progress;
}

class _ArrowStroke {
  _ArrowStroke({
    required this.interval,
    required List<Offset> outline,
    required Path centerline,
    required this.shaftRadius,
    required this.headRadius,
  }) : boundary = (Path()..addPolygon(outline, true)),
       metric = centerline.computeMetrics().single;

  final Interval interval;
  final Path boundary;
  final PathMetric metric;
  final double shaftRadius;
  final double headRadius;

  Path reveal(double fraction) {
    if (fraction == 1) return boundary;
    const samples = 64;
    final swept = Path();
    void addSample(double at) {
      final point = metric.getTangentForOffset(metric.length * at)!.position;
      final width = const Interval(.62, .88).transform(at);
      swept.addOval(Rect.fromCircle(
        center: point,
        radius: shaftRadius + (headRadius - shaftRadius) * width,
      ));
    }

    for (var i = 0; i < fraction * samples; i++) {
      addSample(i / samples);
    }
    addSample(fraction);
    return Path.combine(PathOperation.intersect, swept, boundary);
  }
}

// These paths follow the four strokes in the supplied 2048 px artwork.
final _strokes = [
  _ArrowStroke(
    interval: const Interval(0, .16, curve: Curves.easeInOutSine),
    outline: const [
      Offset(397, 443), Offset(975, 435), Offset(990, 750), Offset(897, 824),
      Offset(759, 1222), Offset(634, 1230), Offset(395, 1085),
    ],
    centerline: Path()
      ..moveTo(932, 594)
      ..cubicTo(815, 451, 711, 437, 637, 526)
      ..cubicTo(536, 648, 550, 850, 598, 946)
      ..quadraticBezierTo(639, 1045, 680, 1200),
    shaftRadius: 67,
    headRadius: 216,
  ),
  _ArrowStroke(
    interval: const Interval(.16, .32, curve: Curves.easeInOutSine),
    outline: const [
      Offset(1000, 292), Offset(1480, 295), Offset(1480, 560), Offset(1360, 600),
      Offset(1320, 934), Offset(1220, 1100), Offset(1070, 1100), Offset(911, 940),
      Offset(906, 850), Offset(1022, 755),
    ],
    centerline: Path()
      ..moveTo(1435, 460)
      ..cubicTo(1322, 320, 1218, 307, 1144, 392)
      ..cubicTo(1042, 513, 1049, 714, 1104, 812)
      ..quadraticBezierTo(1142, 911, 1185, 1064),
    shaftRadius: 67,
    headRadius: 216,
  ),
  _ArrowStroke(
    interval: const Interval(.32, .46, curve: Curves.easeInOutSine),
    outline: const [
      Offset(828, 1050), Offset(950, 1030), Offset(972, 1165), Offset(1135, 1165),
      Offset(1128, 1345), Offset(1065, 1362), Offset(946, 1435), Offset(840, 1435),
      Offset(750, 1350), Offset(750, 1180),
    ],
    centerline: Path()
      ..moveTo(901, 1083)
      ..cubicTo(814, 1112, 753, 1320, 867, 1364)
      ..cubicTo(939, 1396, 1022, 1310, 1077, 1210),
    shaftRadius: 49,
    headRadius: 116,
  ),
  _ArrowStroke(
    interval: const Interval(.46, .64, curve: Curves.easeInOutSine),
    outline: const [
      Offset(1340, 1100), Offset(1610, 1045), Offset(1655, 1244), Offset(1580, 1410),
      Offset(1400, 1610), Offset(1090, 1778), Offset(590, 1778), Offset(580, 1640),
      Offset(720, 1600), Offset(990, 1520), Offset(1220, 1400), Offset(1320, 1260),
    ],
    centerline: Path()
      ..moveTo(624, 1668)
      ..cubicTo(807, 1782, 1272, 1646, 1454, 1271)
      ..quadraticBezierTo(1510, 1165, 1564, 1088),
    shaftRadius: 64,
    headRadius: 152,
  ),
];

class _Sparkle extends CustomPainter {
  const _Sparkle(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final intensity = math.sin(math.pi * progress);
    final sizeFactor = (size.shortestSide / 228) * (.42 + .58 * intensity);
    canvas.save();
    canvas.translate(
      size.width * _smileTip.dx / _artSize,
      size.height * _smileTip.dy / _artSize,
    );
    canvas.rotate(-.12 + progress * .30);
    canvas.scale(sizeFactor);
    final star = Path()
      ..moveTo(0, -16)
      ..quadraticBezierTo(1, -2, 12, 0)
      ..quadraticBezierTo(1, 2, 0, 16)
      ..quadraticBezierTo(-1, 2, -12, 0)
      ..quadraticBezierTo(-1, -2, 0, -16)
      ..close();
    canvas.drawPath(star, Paint()
      ..color = const Color(0xff6bceff).withValues(alpha: intensity * .9)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.drawPath(star, Paint()..color = Colors.white.withValues(alpha: intensity));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Sparkle oldDelegate) => oldDelegate.progress != progress;
}
