import '../entities/entities.dart';

/// The contract. Screens only know THIS, never Drift.
/// The Drift version is in db/drift_workouts_repository.dart.
abstract class WorkoutsRepository {
  /// Every workout, newest first. Emits again after every change.
  Stream<List<Workout>> watchAll();

  /// Saves a new workout. The repository gives it an id and a createdAt.
  Future<void> add(Workout draft);

  /// Saves the edited fields. The id, favourite flag and createdAt stay.
  Future<void> update(Workout edited);

  Future<void> toggleFavourite(Workout workout);

  Future<void> remove(String id);

  /// Undo: puts a removed workout back with its original id and createdAt,
  /// so it returns to the same place in the list.
  Future<void> restore(Workout workout);

  Future<void> clear();
}
