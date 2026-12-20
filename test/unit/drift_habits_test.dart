import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/data/datasources/local/app_database.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_habits_repository.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart'
    show VitalSource;

import '../support.dart' show memoryDb;

void main() {
  late AppDatabase db;
  late DriftHabitsRepository repo;
  setUp(() {
    db = memoryDb();
    repo = DriftHabitsRepository(db);
  });
  tearDown(() => db.close());

  test('The samples read back in order with their ticks', () async {
    final log = await repo.watch().first;
    expect(log.habits.map((h) => h.id), ['h1', 'h2', 'h3', 'h4', 'h5', 'h6']);
    expect(log.completions, hasLength(32));
    expect(log.isDone('h1', 0), isTrue);
    expect(log.isDone('h2', 0), isFalse);
  });

  test(
    'A tick made today reads back as day 0, and untick removes it',
    () async {
      await repo.toggle('h2', 0);
      expect((await repo.watch().first).isDone('h2', 0), isTrue);
      await repo.toggle('h2', 0);
      expect((await repo.watch().first).isDone('h2', 0), isFalse);
    },
  );

  test('A new habit is listed first; editing keeps its place', () async {
    await repo.save(name: 'Read for class', weekdays: {1, 3});
    var log = await repo.watch().first;
    final added = log.habits.first;
    expect(added.name, 'Read for class');
    expect(added.sinceDaysAgo, 0);
    await repo.save(id: added.id, name: 'Read one chapter', weekdays: {2});
    log = await repo.watch().first;
    expect(log.habits.first.name, 'Read one chapter');
    expect(log.habits.first.weekdays, {2});
  });

  test('Archive keeps past ticks', () async {
    await repo.archive('h1');
    final log = await repo.watch().first;
    expect(log.habits.firstWhere((h) => h.id == 'h1').archived, isTrue);
    expect(log.isDone('h1', 1), isTrue);
  });

  test('clear removes habits and ticks', () async {
    await repo.clear();
    final log = await repo.watch().first;
    expect(log.habits, isEmpty);
    expect(log.completions, isEmpty);
  });

  test('A version 2 database file gains the catalogue cache', () async {
    final dir = Directory.systemTemp.createTempSync('fitness_v2_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/fitness_db.sqlite');
    // Make the current schema look like version 2 left it: no cache table.
    final first = AppDatabase.forTesting(NativeDatabase(file));
    await first.customStatement('DROP TABLE cached_exercise_rows');
    await first.customStatement('DROP TABLE activity_rows');
    await first.customStatement('DROP TABLE vital_rows');
    await first.customStatement('DROP TABLE step_day_rows');
    await first.customStatement('PRAGMA user_version = 2');
    final workouts = (await first.select(first.workoutRows).get()).length;
    await first.close();
    // Opening it again runs the 2 -> 3 migration and keeps the records.
    final second = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(second.close);
    expect(await second.select(second.cachedExerciseRows).get(), isEmpty);
    expect(await second.select(second.vitalRows).get(), isEmpty); // 4 -> 5
    expect(await second.select(second.workoutRows).get(), hasLength(workouts));
    expect(workouts, greaterThan(0));
  });

  test(
    'A version 5 database file gains step days and reading sources',
    () async {
      final dir = Directory.systemTemp.createTempSync('fitness_v5_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/fitness_db.sqlite');
      // Make the current schema look like version 5 left it.
      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.customStatement('DROP TABLE step_day_rows');
      await first.customStatement('ALTER TABLE vital_rows DROP COLUMN source');
      await first.customStatement(
        "INSERT INTO vital_rows (kind, measured_at, value) "
        "VALUES ('heartRate', 0, 68)",
      );
      await first.customStatement('PRAGMA user_version = 5');
      await first.close();
      // Opening it again runs 5 -> 6: old readings came from the watch.
      final second = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(second.close);
      final reading = await second.select(second.vitalRows).getSingle();
      expect(reading.source, VitalSource.watch);
      expect(await second.select(second.stepDayRows).get(), isEmpty);
    },
  );

  test('A version 1 database file upgrades and keeps its habits', () async {
    // Build a database as version 1 left it: no position column.
    final raw = NativeDatabase.memory(
      setup: (sql) {
        sql.execute(
          'CREATE TABLE habit_rows (id TEXT NOT NULL PRIMARY KEY, '
          'name TEXT NOT NULL, weekdays TEXT NOT NULL, since INTEGER NOT NULL, '
          'archived INTEGER NOT NULL DEFAULT 0, reminder_minutes INTEGER)',
        );
        sql.execute(
          "INSERT INTO habit_rows (id, name, weekdays, since) "
          "VALUES ('old', 'Old habit', '1,2', 0)",
        );
        sql.userVersion = 1;
      },
    );
    final old = AppDatabase.forTesting(
      DatabaseConnection(raw, closeStreamsSynchronously: true),
    );
    addTearDown(old.close);
    final habits = await old.select(old.habitRows).get();
    expect(habits.single.name, 'Old habit');
    expect(habits.single.position, 0);
  });
}
