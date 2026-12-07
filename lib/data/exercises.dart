import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'api/rest_exercises_repository.dart';
import 'exercises_repository.dart';
import 'sample_data.dart';

// THE ONE LINE you change when the data source changes:
final exercisesRepositoryProvider = Provider<ExercisesRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return RestExercisesRepository(client);
});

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
