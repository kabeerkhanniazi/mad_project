import 'package:fitness_habit_tracker/data/repositories/drift_settings_repository.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_steps_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart' show memoryDb;

void main() {
  test('Steps per day from the sensor running total', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final repo = DriftStepsRepository(db);
    final sunday = DateTime(2026, 12, 20);
    DateTime at(DateTime day, int hour) => day.add(Duration(hours: hour));
    Future<int?> stepsOn(DateTime day) async =>
        (await repo.watchDays().first)[day];

    await repo.record(10000, at(sunday, 8)); // the first reading: from here
    await repo.record(10250, at(sunday, 9));
    await repo.record(10400, at(sunday, 10));
    expect(await stepsOn(sunday), 400);

    // The phone restarted, so the sensor began again from 0.
    await repo.record(30, at(sunday, 11));
    expect(await stepsOn(sunday), 430);

    // Monday morning: the steps since Sunday evening count for Monday.
    final monday = DateTime(2026, 12, 21);
    await repo.record(530, at(monday, 7));
    expect(await stepsOn(monday), 500);
    expect(await stepsOn(sunday), 430);

    // After days without a reading, nobody knows when those steps were.
    final friday = DateTime(2026, 12, 25);
    await repo.record(9000, at(friday, 9));
    expect(await stepsOn(friday), 0);
    await repo.record(9100, at(friday, 10));
    expect(await stepsOn(friday), 100);
  });

  test('Clear all data removes the counted steps', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final repo = DriftStepsRepository(db);
    await repo.record(100, DateTime(2026, 12, 20, 9));
    await DriftSettingsRepository(db).clearAllData();
    expect(await repo.watchDays().first, isEmpty);
  });
}
