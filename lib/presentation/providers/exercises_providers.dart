import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercises_repository.dart';

/// The repository comes from get_it; tests can still override this provider.
final exercisesRepositoryProvider = Provider<ExercisesRepository>(
  (ref) => getIt<ExercisesRepository>(),
);

/// Path C: a FutureProvider, because an API gives ONE answer, not a stream.
/// Retry calls ref.invalidate(exercisesProvider) to ask again.
final exercisesProvider = FutureProvider<List<Exercise>>(
  (ref) => ref.watch(exercisesRepositoryProvider).fetchAll(),
);

/// One exercise by id. Uses the catalogue already loaded when it can, and
/// asks the server only when the detail is opened directly.
final exerciseProvider = FutureProvider.family<Exercise?, String>((ref, id) {
  final loaded = ref.read(exercisesProvider).valueOrNull;
  final hit = loaded?.where((e) => e.id == id).firstOrNull;
  if (hit != null) return hit;
  return ref.watch(exercisesRepositoryProvider).fetchById(id);
});
