import 'package:fitness_habit_tracker/data/repositories/drift_settings_repository.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_vitals_repository.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart' show memoryDb;

void main() {
  test('Watch readings are kept newest first', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final repo = DriftVitalsRepository(db);
    final t = DateTime(2026, 12, 20, 2, 40);
    await repo.add(Vital.heartRate(t, 68));
    await repo.add(
      Vital.bloodPressure(t.add(const Duration(minutes: 2)), 117, 77),
    );
    await repo.add(Vital.heartRate(t.add(const Duration(minutes: 2)), 72));

    final all = await repo.watchAll().first;
    // The same minute: the later insert comes first.
    expect(all.map((v) => v.reading), ['72', '117/77', '68']);
    expect(all[1].kind, VitalKind.bloodPressure);
    expect(all[1].diastolic, 77);
    expect(all.last.diastolic, isNull);
  });

  test('Clear all data removes the readings too', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final repo = DriftVitalsRepository(db);
    await repo.add(Vital.heartRate(DateTime(2026, 12, 20), 68));
    await DriftSettingsRepository(db).clearAllData();
    expect(await repo.watchAll().first, isEmpty);
  });
}
