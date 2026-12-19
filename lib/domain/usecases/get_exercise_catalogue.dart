import '../entities/entities.dart';
import '../repositories/exercises_repository.dart';

/// Use case: the exercise catalogue in name order, online or saved.
class GetExerciseCatalogue {
  const GetExerciseCatalogue(this._repository);
  final ExercisesRepository _repository;

  Future<ExerciseCatalogue> call() async {
    final catalogue = await _repository.fetchAll();
    final sorted = [...catalogue.exercises]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return ExerciseCatalogue(
      sorted,
      savedAt: catalogue.savedAt,
      offlineReason: catalogue.offlineReason,
    );
  }
}
