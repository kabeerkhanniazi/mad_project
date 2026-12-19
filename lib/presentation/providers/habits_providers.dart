import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habits_repository.dart';

/// The repository comes from get_it; tests can still override this provider.
final habitsRepositoryProvider = Provider<HabitsRepository>(
  (ref) => getIt<HabitsRepository>(),
);

/// Habits and their ticks from the database (an `AsyncValue<HabitLog>`).
final habitsProvider = StreamProvider<HabitLog>(
  (ref) => ref.watch(habitsRepositoryProvider).watch(),
);
