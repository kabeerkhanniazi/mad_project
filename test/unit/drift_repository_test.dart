import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/core/utils/format.dart';
import 'package:fitness_habit_tracker/data/datasources/local/app_database.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_workouts_repository.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';

import '../support.dart' show memoryDb;

Workout draft(String title) => Workout(
  id: '',
  title: title,
  date: today(),
  startMinutes: 8 * 60,
  minutes: 25,
  createdAt: DateTime.now(),
  type: WorkoutType.timed,
);

void main() {
  late AppDatabase db;
  late DriftWorkoutsRepository repo;
  setUp(() {
    db = memoryDb();
    repo = DriftWorkoutsRepository(db);
  });
  tearDown(() => db.close());

  test('A new database starts with the sample records', () async {
    expect(await db.select(db.workoutRows).get(), hasLength(10));
    expect(await db.select(db.habitRows).get(), hasLength(6));
    expect(await db.select(db.habitCompletionRows).get(), hasLength(32));
    final settings = await db.select(db.settingsRows).getSingle();
    expect(settings.name, 'Sara Ahmed');
  });

  test('Exercises and weekdays survive the JSON and text columns', () async {
    final push = await (db.select(
      db.workoutRows,
    )..where((t) => t.id.equals('w1'))).getSingle();
    expect(push.exercises.first.name, 'Bench press');
    expect(push.exercises.first.sets.first.kg, 40);
    final strength = await (db.select(
      db.habitRows,
    )..where((t) => t.id.equals('h4'))).getSingle();
    expect(strength.weekdays, {1, 3, 5});
  });

  test('add gives a new id and lists the workout first', () async {
    await repo.add(draft('Campus run'));
    final list = await repo.watchAll().first;
    expect(list, hasLength(11));
    expect(list.first.title, 'Campus run');
    expect(list.first.id, startsWith('w-'));
  });

  test('update changes fields but keeps id, favourite and order', () async {
    final before = await repo.watchAll().first;
    final legDay = before.firstWhere((w) => w.id == 'w3');
    await repo.toggleFavourite(legDay);
    await repo.update(
      Workout(
        id: 'w3',
        title: 'Leg day (heavy)',
        date: legDay.date,
        startMinutes: legDay.startMinutes,
        minutes: 70,
        createdAt: DateTime.now(), // ignored: createdAt never changes
        exercises: legDay.exercises,
      ),
    );
    final after = await repo.watchAll().first;
    final edited = after.firstWhere((w) => w.id == 'w3');
    expect(edited.title, 'Leg day (heavy)');
    expect(edited.minutes, 70);
    expect(edited.favourite, isTrue);
    expect(after.indexOf(edited), before.indexOf(legDay));
  });

  test('remove then restore puts the same workout back in place', () async {
    final before = await repo.watchAll().first;
    final pullDay = before.firstWhere((w) => w.id == 'w4');
    await repo.remove('w4');
    expect((await repo.watchAll().first).any((w) => w.id == 'w4'), isFalse);
    await repo.restore(pullDay);
    await repo.restore(pullDay); // a second Undo adds nothing
    final after = await repo.watchAll().first;
    expect(after, hasLength(10));
    expect(after.indexWhere((w) => w.id == 'w4'), before.indexOf(pullDay));
  });

  test('clear empties the workout table', () async {
    await repo.clear();
    expect(await repo.watchAll().first, isEmpty);
  });
}
