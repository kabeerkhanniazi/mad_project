import '../entities/entities.dart';

/// The contract for the exercise catalogue. Screens and use cases only know
/// THIS, never HTTP or Drift. The real one is ExerciseRepositoryImpl in
/// data/repositories; the tests use a fake built from the sample exercises.
abstract class ExercisesRepository {
  /// The catalogue from the server, or the copy saved on the phone when the
  /// server cannot be reached. Throws an [ApiException] with a readable
  /// message when neither is available.
  Future<ExerciseCatalogue> fetchAll();

  /// One exercise, or null when that id does not exist.
  Future<Exercise?> fetchById(String id);
}

/// A server problem as a plain sentence for the screen.
class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message; // the screen shows this text
}
