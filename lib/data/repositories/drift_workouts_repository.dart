import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';
import '../../domain/repositories/workouts_repository.dart';
import '../datasources/local/app_database.dart';

/// Path A: the only workout code that knows Drift.
class DriftWorkoutsRepository implements WorkoutsRepository {
  DriftWorkoutsRepository(this._db);
  final AppDatabase _db;

  static Workout _toModel(WorkoutRow r) => Workout(
    id: r.id,
    title: r.title,
    date: r.date,
    startMinutes: r.startMinutes,
    minutes: r.minutes,
    createdAt: r.createdAt,
    type: r.type,
    exercises: r.exercises,
    favourite: r.favourite,
  );

  SimpleSelectStatement<$WorkoutRowsTable, WorkoutRow> _byId(String id) =>
      _db.select(_db.workoutRows)..where((t) => t.id.equals(id));

  @override
  Stream<List<Workout>> watchAll() =>
      (_db.select(_db.workoutRows)..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch() // emits again after EVERY change
          .map((rows) => rows.map(_toModel).toList());

  @override
  Future<void> add(Workout draft) {
    final now = DateTime.now();
    return _db
        .into(_db.workoutRows)
        .insert(
          workoutRow(
            draft.copyWith(
              id: 'w-${now.microsecondsSinceEpoch}',
              createdAt: now,
            ),
          ),
        );
  }

  @override
  Future<void> update(Workout edited) =>
      (_db.update(_db.workoutRows)..where((t) => t.id.equals(edited.id))).write(
        WorkoutRowsCompanion(
          title: Value(edited.title),
          date: Value(edited.date),
          startMinutes: Value(edited.startMinutes),
          minutes: Value(edited.minutes),
          type: Value(edited.type),
          exercises: Value(edited.exercises),
        ),
      );

  @override
  Future<void> toggleFavourite(Workout workout) =>
      (_db.update(_db.workoutRows)..where((t) => t.id.equals(workout.id)))
          .write(WorkoutRowsCompanion(favourite: Value(!workout.favourite)));

  @override
  Future<void> remove(String id) =>
      (_db.delete(_db.workoutRows)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> restore(Workout workout) async {
    // Undo twice must not add a second copy.
    if (await _byId(workout.id).getSingleOrNull() != null) return;
    await _db.into(_db.workoutRows).insert(workoutRow(workout));
  }

  @override
  Future<void> clear() => _db.delete(_db.workoutRows).go();
}
