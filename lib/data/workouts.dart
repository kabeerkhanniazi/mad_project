import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_data.dart';

final workoutsProvider = NotifierProvider<WorkoutsNotifier, List<Workout>>(
  WorkoutsNotifier.new,
);

typedef RemovedWorkout = ({Workout workout, int index, String? nextId});

class WorkoutsNotifier extends Notifier<List<Workout>> {
  int _next = 1;
  @override
  List<Workout> build() => List.unmodifiable(sampleWorkouts);

  void add(Workout draft) {
    state = [
      draft.copyWith(id: 'session-${_next++}', createdAt: DateTime.now()),
      ...state,
    ];
  }

  void update(Workout edited) {
    state = [
      for (final w in state)
        if (w.id == edited.id)
          edited.copyWith(favourite: w.favourite, createdAt: w.createdAt)
        else
          w,
    ];
  }

  void toggleFavourite(String id) {
    state = [
      for (final w in state)
        if (w.id == id) w.copyWith(favourite: !w.favourite) else w,
    ];
  }

  RemovedWorkout? remove(String id) {
    final i = state.indexWhere((w) => w.id == id);
    if (i < 0) return null;
    final removed = (
      workout: state[i],
      index: i,
      nextId: i + 1 < state.length ? state[i + 1].id : null,
    );
    state = [...state.take(i), ...state.skip(i + 1)];
    return removed;
  }

  void restore(RemovedWorkout removed) {
    if (state.any((w) => w.id == removed.workout.id)) return;
    final next = state.indexWhere((w) => w.id == removed.nextId);
    final at = next >= 0
        ? next
        : removed.nextId == null
        ? state.length
        : removed.index.clamp(0, state.length);
    state = [...state.take(at), removed.workout, ...state.skip(at)];
  }

  void clear() => state = [];
}

// The lab asks for one second of loading on the first visit. Both workout
// lists watch the same future, so tab changes do not restart the delay.
final workoutListReadyProvider = FutureProvider<void>(
  (ref) => Future<void>.delayed(const Duration(seconds: 1)),
);
