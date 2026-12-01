import 'dart:io';
import 'dart:ui' as ui;

import 'package:drops/hydration.dart';
import 'package:drops/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/ui-review/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  test('All profiles conserve fluid, ions and capacity', () {
    for (final profile in Profile.demos) {
      final session = HydrationSession(profile)
        ..supplyEnabled = true
        ..elapsed = 9;
      expect(session.dispense(), isNull);
      session.elapsed = 11;
      final first = session.dispense()!;
      expect(first.volumeL * 1000,
        closeTo(first.waterMl + first.sodiumStockMl + first.potassiumStockMl, .0001));
      expect(first.mmol(Ion.chloride),
        closeTo(first.sodiumStockMl + first.potassiumStockMl, .0001));
      expect(session.remaining.minutes, 1);
      expect(session.dispense(), isNull);
      expect(session.bottleVolumeL, closeTo(.25 + first.volumeL, .0001));
      session.elapsed = 120;
      while (session.dispense() != null) {}
      expect(session.bottleVolumeL, lessThanOrEqualTo(1.000000001));
      final queued = session.remaining.minutes;
      session.refreshBottle();
      expect(session.remaining.minutes, queued);
      expect(session.dispense(), isNotNull);
    }
  });

  testWidgets('Measures three profiles and injects at the 10-minute boundary',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final fontFile = Platform.environment['DROPS_REVIEW_FONT'];
    if (fontFile != null) {
      await tester.runAsync(() async {
        await (FontLoader('Drops Review')
          ..addFont(File(fontFile).readAsBytes().then(ByteData.sublistView))).load();
        final flutter = Platform.environment['FLUTTER_ROOT'];
        final icons = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        if (await icons.exists()) {
          await (FontLoader('MaterialIcons')
            ..addFont(icons.readAsBytes().then(ByteData.sublistView))).load();
        }
      });
    }
    await tester.pumpWidget(RepaintBoundary(
      key: const ValueKey('capture'),
      child: DropsApp(showSplash: false, fontFamily: fontFile == null ? null : 'Drops Review'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('— L'), findsOneWidget);
    final profileLabels = ['철수', '유리', '맹구'].map(find.text).toList();
    final profilePositions = profileLabels.map(tester.getCenter).toList();
    expect(tester.getCenter(profileLabels[1]).dx, closeTo(195, .5));
    expect(tester.getBottomLeft(profileLabels[1]).dy, greaterThan(750));
    final startLabel = tester.widget<Text>(find.text('달리기 시작'));
    expect(startLabel.maxLines, 1);
    expect(startLabel.softWrap, isFalse);
    await capture(tester, '01-before-measurement');
    await tester.tap(find.text('땀 측정'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('0.90 L/h'), findsOneWidget);
    await tester.tap(find.text('달리기 시작'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byTooltip('운동 다시 시작'), findsOneWidget);
    expect(profileLabels.map(tester.getCenter).toList(), profilePositions);
    await tester.tap(find.text('공급'));
    await tester.pump(const Duration(seconds: 8));
    expect(find.text('운동 9분'), findsOneWidget);
    expect(find.text('0.250 L'), findsOneWidget);
    await capture(tester, '02-running');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.textContaining('주입 중'), findsOneWidget);
    expect(find.text('0.400 L'), findsOneWidget);
    await capture(tester, '03-injection');
    await tester.tap(find.text('일시정지'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('유리'));
    await tester.pumpAndSettle();
    expect(find.text('— L'), findsOneWidget);
    await tester.tap(find.text('땀 측정'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('0.66 L/h'), findsOneWidget);
    await tester.tap(find.text('맹구'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('땀 측정'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('1.14 L/h'), findsOneWidget);
  });
}
