// Renders redesigned screens at the demo phone's size (360 x 820 at 2x)
// in light and dark: docs/screens/<name>-<theme>.png, for the README and
// the "final screen next to the wireframe" slide.
//   flutter test tool/capture_screens_test.dart
// Uses an in-memory database and fakes, so it never touches real data.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fitness_habit_tracker/app/router.dart';
import 'package:fitness_habit_tracker/core/di/injection.dart';
import 'package:fitness_habit_tracker/domain/repositories/settings_repository.dart';
import 'package:fitness_habit_tracker/main.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart'
    show FakeAuthRepository, FakeExercisesRepository, loadFonts, memoryDb;

const screens = {'summary': '/home'};

Future<void> _save(WidgetTester tester, GlobalKey capture, String path) =>
    tester.runAsync(() async {
      final box =
          capture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File(path);
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(png!.buffer.asUint8List());
      image.dispose();
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('Capture the redesigned screens in light and dark', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(720, 1640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final db = memoryDb();
    addTearDown(db.close);
    await configureDependencies(
      database: db,
      exercisesRepository: FakeExercisesRepository(),
      auth: FakeAuthRepository(user: FakeAuthRepository.runner),
    );
    for (final MapEntry(key: name, value: path) in screens.entries) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await getIt<SettingsRepository>().update(theme: mode);
        final capture = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: capture,
            child: ProviderScope(
              child: MyApp(router: createRouter(initial: path)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await _save(tester, capture, 'docs/screens/$name-${mode.name}.png');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
