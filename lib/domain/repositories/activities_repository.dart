import '../entities/entities.dart';

/// Recorded runs, walks and rides, kept on the phone.
abstract class ActivitiesRepository {
  /// Every activity, newest first. Emits again after each change.
  Stream<List<Activity>> watchAll();

  Future<void> save(Activity activity);

  Future<void> remove(String id);
}
