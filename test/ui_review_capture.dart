import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

void setReviewViewport(WidgetTester tester, ui.Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _loadFont(String family, File file) async {
  final bytes = await file.readAsBytes();
  final data = bytes.buffer.asByteData(bytes.offsetInBytes, bytes.lengthInBytes);
  await (FontLoader(family)..addFont(Future.value(data))).load();
}

String? reviewFontPath() {
  final configured = Platform.environment['DROPS_REVIEW_FONT'];
  if (configured != null) return configured;
  if (!Platform.isWindows) return null;
  final font = File('${Platform.environment['WINDIR']}\\Fonts\\malgun.ttf');
  return font.existsSync() ? font.path : null;
}

Future<void> loadReviewFont(WidgetTester tester, String? path) async {
  if (path == null) return;
  await tester.runAsync(() async {
    await _loadFont('Drops Review', File(path));
    final flutter = Platform.environment['FLUTTER_ROOT'];
    final icons = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (await icons.exists()) {
      await _loadFont('MaterialIcons', icons);
    }
  });
}

Future<void> capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('capture')),
  );
  final output = Platform.environment['UI_REVIEW_DIR'] ?? 'build/ui-review';
  final saved = await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final file = File('$output${Platform.pathSeparator}$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
      return file.lengthSync() > 0;
    } finally {
      image.dispose();
    }
  });
  expect(saved, isTrue, reason: 'Could not capture $name');
}
