import 'package:drift/drift.dart';

import '../../domain/repositories/steps_repository.dart';
import '../datasources/local/app_database.dart';

/// The sensor gives a running total since the phone started, not steps per
/// day. Each day's row keeps the last total seen, and every new reading adds
/// the difference to the day it was read on.
class DriftStepsRepository implements StepsRepository {
  DriftStepsRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<Map<DateTime, int>> watchDays() => _db
      .select(_db.stepDayRows)
      .watch()
      .map((rows) => {for (final r in rows) r.day: r.steps});

  @override
  Future<void> record(int total, DateTime at) => _db.transaction(() async {
    final day = DateTime(at.year, at.month, at.day);
    final last =
        await (_db.select(_db.stepDayRows)
              ..orderBy([(t) => OrderingTerm.desc(t.day)])
              ..limit(1))
            .getSingleOrNull();
    if (last == null) {
      // The first reading ever: counting starts here.
      await _db
          .into(_db.stepDayRows)
          .insert(
            StepDayRowsCompanion.insert(day: day, steps: 0, lastTotal: total),
          );
      return;
    }
    // A smaller total means the phone restarted and the sensor began at 0.
    final added = total >= last.lastTotal ? total - last.lastTotal : total;
    if (last.day == day) {
      await (_db.update(
        _db.stepDayRows,
      )..where((t) => t.day.equals(day))).write(
        StepDayRowsCompanion(
          steps: Value(last.steps + added),
          lastTotal: Value(total),
        ),
      );
      return;
    }
    // A new day. Steps since a reading yesterday count for today; after a
    // longer gap nobody knows which day they belong to, so they are left out.
    final gap = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(last.day.year, last.day.month, last.day.day));
    await _db
        .into(_db.stepDayRows)
        .insert(
          StepDayRowsCompanion.insert(
            day: day,
            steps: gap.inDays == 1 ? added : 0,
            lastTotal: total,
          ),
        );
  });
}
