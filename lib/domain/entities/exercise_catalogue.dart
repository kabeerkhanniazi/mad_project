import 'exercise.dart';

/// The exercise catalogue and where it came from.
class ExerciseCatalogue {
  const ExerciseCatalogue(this.exercises, {this.savedAt, this.offlineReason});

  final List<Exercise> exercises;

  /// When this list was saved on the phone. Null when it came from the
  /// server just now.
  final DateTime? savedAt;

  /// Why the server could not be reached, such as "No connection".
  final String? offlineReason;

  bool get isOffline => savedAt != null;
}
