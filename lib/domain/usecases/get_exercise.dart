import '../entities/entities.dart';
import '../repositories/exercises_repository.dart';

/// Use case: one exercise for the detail screen, or null when the id does
/// not exist.
class GetExercise {
  const GetExercise(this._repository);
  final ExercisesRepository _repository;

  Future<Exercise?> call(String id) => _repository.fetchById(id);
}
