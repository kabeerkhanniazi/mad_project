// Run with flutter test tool/capture_layout_test.dart. These PNGs use the
// Flutter engine, Material icons and the same Roboto fonts as Android.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/rendering.dart';
import '../test/support.dart' show loadFonts;
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/app/router.dart';
import 'package:fitness_habit_tracker/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  testWidgets('Capture Home and Workouts at the lab widths', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final capture = GlobalKey();
    for (final width in [360, 600, 1000]) {
      tester.view.physicalSize = Size(width.toDouble(), 800);
      await tester.pumpWidget(
        RepaintBoundary(
          key: capture,
          child: const ProviderScope(child: MyApp()),
        ),
      );
      for (final screen in ['home', 'workouts']) {
        appRouter.go('/$screen');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final box =
            capture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await box.toImage(pixelRatio: 1);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          const phase = String.fromEnvironment('PHASE', defaultValue: 'after');
          final file = File('docs/layout/$phase/$screen-$width.png');
          file.parent.createSync(recursive: true);
          file.writeAsBytesSync(png!.buffer.asUint8List());
          image.dispose();
        });
      }
    }
  });
}
