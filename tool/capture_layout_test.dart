// Real Flutter renders for the README, with Roboto and Material icons.
//   flutter test tool/capture_layout_test.dart --plain-name "lab widths"
//     -> docs/layout/after/*.png (the layout lab's before/after pictures)
//   flutter test tool/capture_layout_test.dart --plain-name "data states"
//     -> docs/data/*.png (loading, error and empty states of real data)
// Both use an in-memory database and an offline catalogue, so they never
// touch the app's real data or the network.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/rendering.dart';
import '../test/support.dart'
    show FakeAuthRepository, FakeExercisesRepository, loadFonts, memoryDb;
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/app/router.dart';
import 'package:fitness_habit_tracker/data/datasources/local/app_database.dart';
import 'package:fitness_habit_tracker/presentation/providers/exercises_providers.dart';
import 'package:fitness_habit_tracker/domain/repositories/exercises_repository.dart';
import 'package:fitness_habit_tracker/presentation/providers/workouts_providers.dart';
import 'package:fitness_habit_tracker/domain/repositories/workouts_repository.dart';
import 'package:fitness_habit_tracker/core/di/injection.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/main.dart';

/// A read that never answers, to picture the loading state.
class _SlowWorkouts implements WorkoutsRepository {
  @override
  Stream<List<Workout>> watchAll() => StreamController<List<Workout>>().stream;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// A database that cannot be read, to picture the error state.
class _LockedWorkouts implements WorkoutsRepository {
  @override
  Stream<List<Workout>> watchAll() =>
      Stream.error(Exception('database is locked'));
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _save(WidgetTester tester, GlobalKey capture, String path) =>
    tester.runAsync(() async {
      final box =
          capture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 1);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File(path);
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(png!.buffer.asUint8List());
      image.dispose();
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  late AppDatabase db;
  setUp(() async {
    db = memoryDb();
    await configureDependencies(
      database: db,
      exercisesRepository: FakeExercisesRepository(),
      auth: FakeAuthRepository(user: FakeAuthRepository.runner),
    );
  });
  tearDown(() => db.close());

  Widget app(
    GlobalKey capture,
    String path, [
    List<Override> extra = const [],
  ]) => RepaintBoundary(
    key: capture,
    child: ProviderScope(
      overrides: extra,
      child: MyApp(router: createRouter(initial: path)),
    ),
  );

  testWidgets('Capture Home and Workouts at the lab widths', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final capture = GlobalKey();
    const phase = String.fromEnvironment('PHASE', defaultValue: 'after');
    for (final width in [360, 600, 1000]) {
      tester.view.physicalSize = Size(width.toDouble(), 800);
      for (final screen in ['home', 'workouts']) {
        await tester.pumpWidget(app(capture, '/$screen'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await _save(tester, capture, 'docs/layout/$phase/$screen-$width.png');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('Capture the data states', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final capture = GlobalKey();
    final shots = <String, (String, List<Override>)>{
      'home-loading': (
        '/home',
        [workoutsRepositoryProvider.overrideWithValue(_SlowWorkouts())],
      ),
      'home-error': (
        '/home',
        [workoutsRepositoryProvider.overrideWithValue(_LockedWorkouts())],
      ),
      'catalogue-error': (
        '/exercises?pick=true',
        [
          exercisesRepositoryProvider.overrideWithValue(
            FakeExercisesRepository(error: ApiException('No connection')),
          ),
        ],
      ),
    };
    for (final MapEntry(key: name, value: (path, overrides)) in shots.entries) {
      await tester.pumpWidget(app(capture, path, overrides));
      // The spinner never settles, so pump a fixed time for it to turn.
      if (name == 'home-loading') {
        await tester.pump(const Duration(milliseconds: 600));
      } else {
        await tester.pumpAndSettle();
      }
      await _save(tester, capture, 'docs/data/$name.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
    // Empty state: a cleared database.
    await tester.pumpWidget(app(capture, '/home'));
    await tester.pumpAndSettle();
    await db.delete(db.workoutRows).go();
    await tester.pumpAndSettle();
    await _save(tester, capture, 'docs/data/home-empty.png');
  });
}
