// Renders redesigned screens at the demo phone's size (360 x 820 at 2x)
// in light and dark: docs/screens/<name>-<theme>.png, for the README and
// the "final screen next to the wireframe" slide.
//   flutter test tool/capture_screens_test.dart
// Uses an in-memory database and fakes, so it never touches real data.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:fitness_habit_tracker/app/router.dart';
import 'package:fitness_habit_tracker/core/di/injection.dart';
import 'package:fitness_habit_tracker/data/repositories/firestore_community_repository.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/domain/repositories/activities_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/community_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/settings_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/vitals_repository.dart';
import 'package:fitness_habit_tracker/main.dart';
import 'package:fitness_habit_tracker/presentation/providers/activities_providers.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart'
    show
        FakeAuthRepository,
        FakeExercisesRepository,
        FakeLocationService,
        FakeNotificationService,
        FakePulseSensor,
        FakeStepCounter,
        FakeWatchService,
        loadFonts,
        memoryDb;

const screens = {
  'summary': '/home',
  'workouts': '/workouts',
  'community': '/community',
  'habits': '/habits',
  'watch': '/watch',
  'steps': '/steps',
  'progress': '/progress',
  'login': '/login',
};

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

Future<void> _seedSampleContent() async {
  final now = DateTime.now();
  final runStart = now.subtract(const Duration(hours: 2));
  final sampleRun = Activity(
    id: 'a-sample-run',
    type: ActivityType.run,
    title: 'Morning Park Run',
    startedAt: runStart,
    movingSeconds: 1710,
    distanceMeters: 5200,
    route: [
      TrackPoint(33.6844, 73.0479, runStart),
      TrackPoint(33.6878, 73.0495, runStart.add(const Duration(minutes: 9))),
      TrackPoint(33.6902, 73.0528, runStart.add(const Duration(minutes: 18))),
      TrackPoint(33.6881, 73.0561, runStart.add(const Duration(minutes: 28))),
    ],
    createdAt: runStart,
    averageHeartRate: 148,
    maxHeartRate: 169,
  );
  await getIt<ActivitiesRepository>().save(sampleRun);

  final vitals = getIt<VitalsRepository>();
  await vitals.add(
    Vital.heartRate(now.subtract(const Duration(minutes: 45)), 72),
  );
  await vitals.add(
    Vital.bloodPressure(now.subtract(const Duration(hours: 3)), 118, 76),
  );

  final community = getIt<CommunityRepository>();
  await community.addPost(
    'Crisp morning loop around F-9 Park — felt strong on the last kilometre.',
    activity: SharedActivity.of(sampleRun),
  );
  await community.addSampleEvents(now);
  final posts = await community.watchFeed().first;
  if (posts.isNotEmpty) {
    await community.toggleKudos(posts.first);
  }
}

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
    final auth = FakeAuthRepository(user: FakeAuthRepository.runner);
    final firestore = FakeFirebaseFirestore();
    await configureDependencies(
      database: db,
      exercisesRepository: FakeExercisesRepository(),
      auth: auth,
      location: FakeLocationService(),
      watch: FakeWatchService(),
      notifications: FakeNotificationService(),
      stepCounter: FakeStepCounter(),
      pulse: FakePulseSensor(),
      community: FirestoreCommunityRepository(firestore, auth),
    );
    await _seedSampleContent();
    for (final MapEntry(key: name, value: path) in screens.entries) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await getIt<SettingsRepository>().update(theme: mode);
        final capture = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: capture,
            child: ProviderScope(
              overrides: [mapTilesProvider.overrideWithValue(false)],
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
