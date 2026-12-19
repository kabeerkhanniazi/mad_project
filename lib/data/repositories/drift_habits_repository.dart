import 'package:drift/drift.dart';

import '../../core/utils/format.dart';
import '../../domain/repositories/habits_repository.dart';
import '../../domain/entities/entities.dart';
import '../datasources/local/app_database.dart';

/// Path A: the only habit code that knows Drift.
class DriftHabitsRepository implements HabitsRepository {
  DriftHabitsRepository(this._db);
  final AppDatabase _db;

  static Habit _toModel(HabitRow r) => Habit(
    id: r.id,
    name: r.name,
    weekdays: Set.unmodifiable(r.weekdays),
    since: r.since,
    archived: r.archived,
    reminderMinutes: r.reminderMinutes,
  );

  @override
  Stream<HabitLog> watch() {
    // One query over both tables, so a new habit OR a new tick emits again.
    final query =
        _db.select(_db.habitRows).join([
          leftOuterJoin(
            _db.habitCompletionRows,
            _db.habitCompletionRows.habitId.equalsExp(_db.habitRows.id),
          ),
        ])..orderBy([
          OrderingTerm.asc(_db.habitRows.position),
          OrderingTerm.asc(_db.habitRows.id),
        ]);
    return query.watch().map((rows) {
      final habits = <String, Habit>{}; // keeps the query order
      final ticks = <String>{};
      for (final row in rows) {
        final habit = row.readTable(_db.habitRows);
        habits.putIfAbsent(habit.id, () => _toModel(habit));
        final tick = row.readTableOrNull(_db.habitCompletionRows);
        // Stored as a date; the screens use "habitId@daysAgo".
        if (tick != null) {
          ticks.add('${tick.habitId}@${calendarDaysAgo(tick.day)}');
        }
      }
      return HabitLog(
        List.unmodifiable(habits.values),
        Set.unmodifiable(ticks),
      );
    });
  }

  @override
  Future<void> save({
    String? id,
    required String name,
    required Set<int> weekdays,
    int? reminder,
  }) async {
    if (id != null) {
      await (_db.update(_db.habitRows)..where((t) => t.id.equals(id))).write(
        HabitRowsCompanion(
          name: Value(name),
          weekdays: Value(weekdays),
          reminderMinutes: Value(reminder),
        ),
      );
      return;
    }
    // A new habit goes to the top of the list.
    final smallest = _db.habitRows.position.min();
    final top = await (_db.selectOnly(
      _db.habitRows,
    )..addColumns([smallest])).map((r) => r.read(smallest)).getSingle();
    await _db
        .into(_db.habitRows)
        .insert(
          habitRow(
            Habit(
              id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
              name: name,
              weekdays: weekdays,
              since: today(),
              reminderMinutes: reminder,
            ),
            position: (top ?? 0) - 1,
          ),
        );
  }

  @override
  Future<void> toggle(String habitId, int daysAgo) async {
    final day = dateDaysAgo(daysAgo);
    final removed = await (_db.delete(
      _db.habitCompletionRows,
    )..where((t) => t.habitId.equals(habitId) & t.day.equals(day))).go();
    if (removed == 0) {
      await _db
          .into(_db.habitCompletionRows)
          .insert(
            HabitCompletionRowsCompanion.insert(habitId: habitId, day: day),
          );
    }
  }

  @override
  Future<void> archive(String id) =>
      (_db.update(_db.habitRows)..where((t) => t.id.equals(id))).write(
        const HabitRowsCompanion(archived: Value(true)),
      );

  @override
  Future<void> clear() => _db.transaction(() async {
    await _db.delete(_db.habitCompletionRows).go();
    await _db.delete(_db.habitRows).go();
  });
}
