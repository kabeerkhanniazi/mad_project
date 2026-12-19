import '../entities/entities.dart';

/// The contract. Screens only know THIS, never Drift.
/// The Drift version is in db/drift_habits_repository.dart.
abstract class HabitsRepository {
  /// Every habit (newest first) with its ticks. Emits after every change.
  Stream<HabitLog> watch();

  /// Adds a habit when [id] is null, otherwise updates that habit.
  Future<void> save({
    String? id,
    required String name,
    required Set<int> weekdays,
    int? reminder,
  });

  /// Ticks or unticks [habitId] on the day [daysAgo] days before today.
  Future<void> toggle(String habitId, int daysAgo);

  /// Hides the habit from today on. Past ticks are kept.
  Future<void> archive(String id);

  Future<void> clear();
}
