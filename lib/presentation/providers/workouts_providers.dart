import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/workout.dart';
import '../../domain/repositories/workouts_repository.dart';

/// The repository comes from get_it; tests can still override this provider.
final workoutsRepositoryProvider = Provider<WorkoutsRepository>(
  (ref) => getIt<WorkoutsRepository>(),
);

/// Every workout, newest first. Screens read it with ref.watch and get
/// loading, error and data states (an AsyncValue).
final workoutsProvider = StreamProvider<List<Workout>>(
  (ref) => ref.watch(workoutsRepositoryProvider).watchAll(),
);
