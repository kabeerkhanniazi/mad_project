import 'package:drift/drift.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../domain/entities/entities.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/local/app_database.dart';

/// Path A: the only settings code that knows Drift. One row, id 1.
class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);
  final AppDatabase _db;

  static TrackerSettings _toModel(SettingsRow r) => TrackerSettings(
    name: r.name,
    email: r.email,
    stepGoal: r.stepGoal,
    weeklyWorkoutTarget: r.weeklyWorkoutTarget,
    dailyReminder: r.dailyReminder,
    reminderMinutes: r.reminderMinutes,
    tracking: r.tracking,
    theme: r.theme,
    hasSampleSteps: r.hasSampleSteps,
  );

  @override
  Stream<TrackerSettings> watch() =>
      (_db.select(
        _db.settingsRows,
      )..where((t) => t.id.equals(1))).watchSingleOrNull()
      // A missing row reads as the cleared profile instead of crashing.
      .map((r) => r == null ? clearedSettings : _toModel(r));

  @override
  Future<void> update({
    String? name,
    String? email,
    int? stepGoal,
    int? weeklyTarget,
    bool? reminder,
    int? reminderMinutes,
    bool? tracking,
    ThemeMode? theme,
  }) => (_db.update(_db.settingsRows)..where((t) => t.id.equals(1))).write(
    SettingsRowsCompanion(
      // Value.absentIfNull: a null argument leaves that column unchanged.
      name: Value.absentIfNull(name),
      email: Value.absentIfNull(email),
      stepGoal: Value.absentIfNull(stepGoal),
      weeklyWorkoutTarget: Value.absentIfNull(weeklyTarget),
      dailyReminder: Value.absentIfNull(reminder),
      reminderMinutes: Value.absentIfNull(reminderMinutes),
      tracking: Value.absentIfNull(tracking),
      theme: Value.absentIfNull(theme),
    ),
  );

  @override
  Future<void> clearAllData() => _db.transaction(() async {
    await _db.delete(_db.workoutRows).go();
    await _db.delete(_db.activityRows).go();
    await _db.delete(_db.vitalRows).go();
    await _db.delete(_db.stepDayRows).go();
    await _db.delete(_db.habitCompletionRows).go();
    await _db.delete(_db.habitRows).go();
    await _db
        .into(_db.settingsRows)
        .insertOnConflictUpdate(settingsRow(clearedSettings));
  });
}
