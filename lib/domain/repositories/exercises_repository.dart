import '../entities/entities.dart';

/// The contract for the exercise catalogue. Screens only know THIS, never
/// HTTP. The wger version is in api/rest_exercises_repository.dart; the
/// tests use a fake built from the sample exercises.
abstract class ExercisesRepository {
  /// The catalogue, sorted by name. Throws an ApiException with a readable
  /// message when the server cannot be reached.
  Future<List<Exercise>> fetchAll();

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
