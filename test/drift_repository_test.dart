import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/data/db/app_database.dart';

/// A fresh database in memory: nothing is written to disk.
AppDatabase memoryDb() => AppDatabase.forTesting(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDb());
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
}
