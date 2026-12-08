import 'package:drops/bottle.dart';
import 'package:drops/hydration.dart';
import 'package:drops/main.dart';
import 'package:drops/runner.dart';
import 'package:drops/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_review_capture.dart';

void main() {
  test('All profiles conserve fluid, ions and capacity', () {
    for (final profile in Profile.demos) {
      final session = HydrationSession(profile)
        ..supplyEnabled = true
        ..elapsed = 9;
      expect(session.bottleVolumeL, 0);
      for (final ion in Ion.values) {
        expect(session.bottleConcentration(ion), 0);
      }
      expect(session.dispense(), isNull);
      session.elapsed = 11;
      final first = session.dispense()!;
      expect(first.volumeL * 1000,
        closeTo(first.waterMl + first.sodiumStockMl + first.potassiumStockMl, .0001));
      expect(first.mmol(Ion.chloride),
        closeTo(first.sodiumStockMl + first.potassiumStockMl, .0001));
      expect(session.remaining.minutes, 1);
      expect(session.dispense(), isNull);
      expect(session.bottleVolumeL, closeTo(first.volumeL, .0001));
      for (final ion in Ion.values) {
        expect(session.bottleConcentration(ion), closeTo(profile.sweatConcentration(ion), .0001));
      }
      session.elapsed = 120;
      while (session.dispense() != null) {}
      expect(session.bottleVolumeL, lessThanOrEqualTo(1.000000001));
      final queued = session.remaining.minutes;
      session.refreshBottle();
      expect(session.bottleVolumeL, 0);
      expect(session.remaining.minutes, queued);
      expect(session.dispense(), isNotNull);
    }
  });

  testWidgets('Launch shows the supplied DROPS logo and opens the dashboard', (tester) async {
    setReviewViewport(tester, const Size(390, 800));
    final fontFile = reviewFontPath();
    await loadReviewFont(tester, fontFile);
    await tester.pumpWidget(RepaintBoundary(
      key: const ValueKey('capture'),
      child: DropsApp(fontFamily: fontFile == null ? null : 'Drops Review'),
    ));
    final splash = find.byType(DropsSplash);
    expect(splash, findsOneWidget);
    await tester.runAsync(() => precacheImage(dropsLogo, tester.element(splash)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2250));
    expect(splash, findsOneWidget);
    await capture(tester, '00-startup-logo');
    await tester.pump(const Duration(milliseconds: 750));
    await tester.pumpAndSettle();
    expect(splash, findsNothing);
    expect(find.text('땀 측정'), findsOneWidget);
  });

  testWidgets('Measures three profiles and injects at the 10-minute boundary',
      (tester) async {
    setReviewViewport(tester, const Size(390, 800));
    final fontFile = reviewFontPath();
    await loadReviewFont(tester, fontFile);
    await tester.pumpWidget(RepaintBoundary(
      key: const ValueKey('capture'),
      child: DropsApp(showSplash: false, fontFamily: fontFile == null ? null : 'Drops Review'),
    ));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('DROPS')).style?.fontSize, 29);
    expect(find.text('— L'), findsOneWidget);
    final brand = find.byWidgetPredicate((widget) => widget is Image && widget.image == dropsLogo);
    expect(brand, findsOneWidget);
    await tester.runAsync(() => precacheImage(dropsLogo, tester.element(brand)));
    await tester.pump();
    final profiles = ['철수', '유리', '맹구'].map(find.text).toList();
    final positions = profiles.map(tester.getCenter).toList();
    expect(positions[1].dx, closeTo(195, .5));
    final runLabel = tester.widget<Text>(find.text('달리기 시작'));
    expect(runLabel.maxLines, 1);
    expect(runLabel.softWrap, isFalse);
    await capture(tester, '01-before-measurement');
    await tester.tap(find.text('땀 측정'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('땀 분비율 0.90 L/h'), findsOneWidget);
    await tester.tap(find.text('달리기 시작'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('workout-figure')), findsOneWidget);
    expect(find.byTooltip('운동 다시 시작'), findsOneWidget);
    expect(profiles.map((label) => tester.getCenter(label).dx), positions.map((p) => p.dx));
    await tester.tap(find.text('공급'));
    await tester.pump(const Duration(seconds: 8));
    expect(find.text('운동 9분'), findsOneWidget);
    expect(find.text('0.000 L'), findsOneWidget);
    await capture(tester, '02-running');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.textContaining('주입 중'), findsOneWidget);
    expect(find.text('0.150 L'), findsOneWidget);
    await capture(tester, '03-injection');
    await tester.tap(find.text('일시정지'));
    await tester.pumpAndSettle();
    final pausedFigure = find.byKey(const ValueKey('workout-figure'));
    expect(pausedFigure, findsOneWidget);
    expect((tester.widget<CustomPaint>(pausedFigure).painter as RunnerPainter).stride, isNull);
    await tester.tap(find.text('유리'));
    await tester.pumpAndSettle();
    expect(find.text('— L'), findsOneWidget);
    await tester.tap(find.text('땀 측정'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('땀 분비율 0.66 L/h'), findsOneWidget);
    await tester.tap(find.text('맹구'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('땀 측정'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('땀 분비율 1.14 L/h'), findsOneWidget);
  });

  testWidgets('Tablet presentation shows profile amounts and the run state', (tester) async {
    setReviewViewport(tester, const Size(800, 1000));
    final fontFile = reviewFontPath();
    await loadReviewFont(tester, fontFile);
    await tester.pumpWidget(RepaintBoundary(
      key: const ValueKey('capture'),
      child: DropsApp(showSplash: false, fontFamily: fontFile == null ? null : 'Drops Review'),
    ));
    await tester.pumpAndSettle();
    await tester.runAsync(() => precacheImage(dropsLogo, tester.element(find.byType(DropsHome))));
    await tester.pump();
    expect(tester.widget<Text>(find.text('DROPS')).style?.fontSize, 38);
    final profiles = find.byType(ChoiceChip);
    expect(profiles, findsNWidgets(3));
    expect(tester.getSize(profiles.first).height, greaterThanOrEqualTo(48));
    expect(find.text('개인별 이온량 · 병 기준'), findsOneWidget);
    expect(find.text('부족 이온 · 수분'), findsOneWidget);
    final stage = find.byKey(const ValueKey('bottle-stage'));
    final nameButton = find.widgetWithText(ChoiceChip, '유리');
    final compactStage = tester.getRect(stage);
    final compactFooter = tester.getRect(nameButton);
    expect(compactFooter.bottom, closeTo(994, 1));

    tester.view.physicalSize = const Size(800, 1280);
    await tester.pumpAndSettle();
    expect(tester.getSize(stage).height, closeTo(compactStage.height + 280, 1));
    expect(tester.getRect(nameButton).bottom, closeTo(1274, 1));
    await capture(tester, '04-tablet-before-measurement');

    await tester.tap(find.text('유리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('땀 측정'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('땀 분비율 0.66 L/h'), findsOneWidget);
    expect(find.text('0 mg'), findsNWidgets(6));
    expect(find.text('0 mL'), findsOneWidget);
    final injectionDetails = find.textContaining('10분 주입량');
    expect(tester.getRect(nameButton).bottom, closeTo(1274, 1));
    final gap = tester.getTopLeft(nameButton).dy - tester.getBottomLeft(injectionDetails).dy;
    expect(gap, inInclusiveRange(0, 18));
    await tester.tap(find.text('달리기 시작'));
    await tester.pump(const Duration(seconds: 1));
    final runner = find.byKey(const ValueKey('workout-figure'));
    expect(runner, findsOneWidget);
    final bottle = find.byWidgetPredicate((widget) => widget is CustomPaint && widget.painter is BottlePainter);
    final runnerRect = tester.getRect(runner);
    final bottleRect = tester.getRect(bottle);
    expect(runnerRect.center.dx, closeTo(bottleRect.center.dx, .5));
    expect(runnerRect.top - bottleRect.bottom, greaterThanOrEqualTo(20));
    expect(runnerRect.height, greaterThan(53));
    expect(find.text('−11 mL'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 120));
    await capture(tester, '05-tablet-running');
    await tester.tap(find.text('일시정지'));
    await tester.pumpAndSettle();
    expect(runner, findsOneWidget);
    expect((tester.widget<CustomPaint>(runner).painter as RunnerPainter).stride, isNull);
    expect(tester.getRect(runner), runnerRect);
    await capture(tester, '06-tablet-paused');
    await tester.tap(find.text('계속 달리기'));
    await tester.pump();
    expect((tester.widget<CustomPaint>(runner).painter as RunnerPainter).stride, isNotNull);
    await tester.tap(find.text('일시정지'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
