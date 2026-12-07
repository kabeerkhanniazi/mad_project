import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db/app_database.dart';
import 'db/drift_workouts_repository.dart';
import 'sample_data.dart';
import 'workouts_repository.dart';

// THE ONE LINE you change when the data source changes:
final workoutsRepositoryProvider = Provider<WorkoutsRepository>(
  (ref) => DriftWorkoutsRepository(ref.watch(databaseProvider)),
);

/// Every workout, newest first. Screens read it with ref.watch and get
/// loading, error and data states (an AsyncValue).
final workoutsProvider = StreamProvider<List<Workout>>(
  (ref) => ref.watch(workoutsRepositoryProvider).watchAll(),
);
