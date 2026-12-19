import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/exercises_repository.dart';
import '../../domain/usecases/get_exercise.dart';
import '../../domain/usecases/get_exercise_catalogue.dart';

/// The repository comes from get_it; tests can still override this provider.
final exercisesRepositoryProvider = Provider<ExercisesRepository>(
  (ref) => getIt<ExercisesRepository>(),
);

final getExerciseCatalogueProvider = Provider(
  (ref) => GetExerciseCatalogue(ref.watch(exercisesRepositoryProvider)),
);

final getExerciseProvider = Provider(
  (ref) => GetExercise(ref.watch(exercisesRepositoryProvider)),
);

/// The catalogue screen's state: loading, an error, or the catalogue, which
/// says whether it is the copy saved on the phone.
class ExerciseCatalogueNotifier extends AsyncNotifier<ExerciseCatalogue> {
  @override
  Future<ExerciseCatalogue> build() =>
      ref.watch(getExerciseCatalogueProvider)();

  /// Retry: shows the spinner, then asks again.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(getExerciseCatalogueProvider)(),
    );
  }
}

final exerciseCatalogueProvider =
    AsyncNotifierProvider<ExerciseCatalogueNotifier, ExerciseCatalogue>(
      ExerciseCatalogueNotifier.new,
    );

/// One exercise by id. Uses the catalogue already loaded when it can, and
/// asks the repository only when the detail is opened directly.
final exerciseProvider = FutureProvider.family<Exercise?, String>((ref, id) {
  final loaded = ref.read(exerciseCatalogueProvider).valueOrNull;
  final hit = loaded?.exercises.where((e) => e.id == id).firstOrNull;
  if (hit != null) return hit;
  return ref.watch(getExerciseProvider)(id);
});
