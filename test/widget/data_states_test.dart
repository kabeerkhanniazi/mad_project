import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/presentation/providers/exercises_providers.dart';
import 'package:fitness_habit_tracker/domain/repositories/exercises_repository.dart';
import 'package:fitness_habit_tracker/presentation/providers/habits_providers.dart';
import 'package:fitness_habit_tracker/data/sample_data.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/presentation/providers/settings_providers.dart';
import 'package:fitness_habit_tracker/presentation/providers/workouts_providers.dart';
import 'package:fitness_habit_tracker/domain/repositories/workouts_repository.dart';

import '../support.dart';

/// A repository that cannot read, to show the error state on purpose.
class BrokenWorkoutsRepository implements WorkoutsRepository {
  bool broken = true;
  final _samples = sampleWorkouts;

  @override
  Stream<List<Workout>> watchAll() => broken
      ? Stream.error(Exception('database is locked'))
      : Stream.value(_samples);

  @override
  Future<void> add(Workout draft) async => throw Exception('disk is full');
  @override
  Future<void> update(Workout edited) async => throw Exception('disk is full');
  @override
  Future<void> toggleFavourite(Workout workout) async {}
  @override
  Future<void> remove(String id) async {}
  @override
  Future<void> restore(Workout workout) async {}
  @override
  Future<void> clear() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('Home shows the loading state, then workouts from Drift', (
    t,
  ) async {
    final a = await LabApp.open(t, '/home', settle: false);
    expect(find.bySemanticsLabel('Loading workouts'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Loading workouts'), findsNothing);
    expect(find.text('Push day'), findsOneWidget);
    expect(a.state.read(workoutsProvider).requireValue, hasLength(10));
  });

  testWidgets('A read error shows a message and Retry loads the list', (
    t,
  ) async {
    final repo = BrokenWorkoutsRepository();
    final a = await LabApp.open(
      t,
      '/home',
      overrides: [workoutsRepositoryProvider.overrideWithValue(repo)],
    );
    expect(find.text('Could not load workouts'), findsOneWidget);
    expect(find.text('Exception: database is locked'), findsOneWidget);
    repo.broken = false;
    await a.textTap('Retry');
    expect(find.text('Could not load workouts'), findsNothing);
    expect(find.text('Push day'), findsOneWidget);
  });

  testWidgets('A failed save keeps the form open and says so', (t) async {
    final repo = BrokenWorkoutsRepository()..broken = false;
    final a = await LabApp.open(
      t,
      '/workouts/log?mode=past',
      overrides: [workoutsRepositoryProvider.overrideWithValue(repo)],
    );
    await a.type(a.field('Workout title'), 'Campus run');
    await a.textTap('Timed activity');
    await a.type(a.field('Duration (minutes)'), '25');
    await a.key('save-workout');
    expect(
      find.text('Could not save: Exception: disk is full'),
      findsOneWidget,
    );
    expect(find.text('Workout log'), findsOneWidget);
    expect(find.text('Campus run'), findsOneWidget);
  });

  testWidgets('A saved workout is still there after a restart', (t) async {
    // Both launches share one database, like the file on the phone.
    final db = memoryDb();
    addTearDown(db.close);
    final first = await LabApp.open(t, '/workouts/log?mode=past', database: db);
    await first.type(first.field('Workout title'), 'Campus run');
    await first.textTap('Timed activity');
    await first.type(first.field('Duration (minutes)'), '25');
    await first.key('save-workout');
    expect(find.text('Saved'), findsOneWidget);

    // "Kill the app": throw away the widgets and providers, then relaunch.
    await t.pumpWidget(const SizedBox());
    final second = await LabApp.open(t, '/home', database: db);
    expect(find.text('Campus run'), findsOneWidget);
    expect(second.state.read(workoutsProvider).requireValue, hasLength(11));
  });

  testWidgets('A habit tick is still there after a restart', (t) async {
    final db = memoryDb();
    addTearDown(db.close);
    final first = await LabApp.open(t, '/habits', database: db);
    expect(
      first.state.read(habitsProvider).requireValue.isDone('h2', 0),
      isFalse,
    );
    await first.key('habit-check-h2');
    await t.pumpWidget(const SizedBox());
    final second = await LabApp.open(t, '/habits', database: db);
    expect(
      second.state.read(habitsProvider).requireValue.isDone('h2', 0),
      isTrue,
    );
  });

  testWidgets('Dark theme and a new goal are kept after a restart', (t) async {
    final db = memoryDb();
    addTearDown(db.close);
    final first = await LabApp.open(t, '/settings', database: db);
    await first.state
        .read(settingsRepositoryProvider)
        .update(theme: ThemeMode.dark, stepGoal: 9500);
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());
    final second = await LabApp.open(t, '/home', database: db);
    expect(second.state.read(settingsProvider).theme, ThemeMode.dark);
    expect(second.state.read(settingsProvider).stepGoal, 9500);
    final app = t.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('Clear demo data empties every table and stays empty', (t) async {
    final db = memoryDb();
    addTearDown(db.close);
    final first = await LabApp.open(t, '/home', database: db);
    await first.state.read(settingsRepositoryProvider).clearAllData();
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());
    // The sample data is only added when the database file is first made.
    final second = await LabApp.open(t, '/home', database: db);
    expect(find.text('No workouts yet'), findsOneWidget);
    expect(second.state.read(workoutsProvider).requireValue, isEmpty);
    expect(second.state.read(habitsProvider).requireValue.habits, isEmpty);
    expect(second.state.read(settingsProvider).name, '');
    expect(await db.select(db.habitCompletionRows).get(), isEmpty);
  });

  testWidgets('Catalogue offline: message, Retry, and manual exercises', (
    t,
  ) async {
    final api = FakeExercisesRepository(error: ApiException('No connection'));
    final a = await LabApp.open(
      t,
      '/exercises?pick=true',
      overrides: [exercisesRepositoryProvider.overrideWithValue(api)],
    );
    expect(find.text('Could not load exercises'), findsOneWidget);
    expect(find.text('No connection'), findsOneWidget);
    // Picking for a workout still works without the network.
    expect(find.byKey(const Key('manual-exercise')), findsOneWidget);
    api.error = null; // the network is back
    await a.textTap('Retry');
    expect(find.text('Could not load exercises'), findsNothing);
    expect(find.text('Bench press'), findsOneWidget);
  });

  testWidgets('Catalogue offline with a saved copy: banner, then Retry', (
    t,
  ) async {
    final api = FakeExercisesRepository(
      savedAt: DateTime.now().subtract(const Duration(minutes: 10)),
    );
    final a = await LabApp.open(
      t,
      '/exercises',
      overrides: [exercisesRepositoryProvider.overrideWithValue(api)],
    );
    expect(
      find.text('Offline · showing exercises saved 10 min ago'),
      findsOneWidget,
    );
    expect(find.text('Bench press'), findsOneWidget); // the saved list
    api.savedAt = null; // the network is back
    await a.tap(
      find.descendant(
        of: find.byKey(const Key('offline-banner')),
        matching: find.text('Retry'),
      ),
    );
    expect(find.byKey(const Key('offline-banner')), findsNothing);
    expect(find.text('Bench press'), findsOneWidget);
  });

  testWidgets('A wger exercise added to a workout keeps its name', (t) async {
    final db = memoryDb();
    addTearDown(db.close);
    final a = await LabApp.open(
      t,
      '/workouts/log?mode=past&add=73&name=Kettlebell%20swing',
      database: db,
    );
    expect(find.text('Kettlebell swing'), findsOneWidget);
    await a.type(a.field('Workout title'), 'Swings');
    await a.type(a.field('Reps'), '15');
    await a.key('save-workout');
    // Relaunch with the API down: the saved name still shows.
    await t.pumpWidget(const SizedBox());
    final b = await LabApp.open(
      t,
      '/home',
      database: db,
      overrides: [
        exercisesRepositoryProvider.overrideWithValue(
          FakeExercisesRepository(error: ApiException('No connection')),
        ),
      ],
    );
    final saved = b.state.read(workoutsProvider).requireValue.first;
    expect(saved.exercises.single.exerciseId, '73');
    await b.textTap('Swings');
    expect(find.text('Kettlebell swing'), findsOneWidget);
  });

  testWidgets('An empty database shows the empty state', (t) async {
    final a = await LabApp.open(t, '/home');
    await a.state.read(workoutsRepositoryProvider).clear();
    await t.pumpAndSettle();
    expect(find.text('No workouts yet'), findsOneWidget);
  });
}
