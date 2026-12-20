import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format.dart';
import 'habits_providers.dart';
import '../../domain/entities/entities.dart';
import 'settings_providers.dart';
import 'steps_providers.dart';
import 'workouts_providers.dart';

const sampleWeekCount = 4;
int weekStartDaysAgo(int weeksBack) => today().weekday - 1 + 7 * weeksBack;

/// Days in a row with the goal met, counting today only once it is met.
int stepStreak(int? Function(int daysAgo) steps, int goal) {
  var streak = (steps(0) ?? 0) >= goal ? 1 : 0;
  for (var d = 1; (steps(d) ?? 0) >= goal; d++) {
    streak++;
  }
  return streak;
}

final weekSummaryProvider = Provider.family<PeriodSummary, int>((
  ref,
  weeksBack,
) {
  final start = weekStartDaysAgo(weeksBack);
  return _summarise(ref, start, weeksBack == 0 ? 0 : start - 6);
});

final monthSummaryProvider = Provider<PeriodSummary>(
  (ref) => _summarise(ref, today().day - 1, 0),
);

PeriodSummary _summarise(Ref ref, int oldest, int newest) {
  final settings = ref.watch(settingsProvider);
  final stepsOn = ref.watch(stepsOnDayProvider);
  final habits = ref.watch(habitsProvider).valueOrNull ?? emptyHabitLog;
  // While the database is still loading, the totals count no workouts.
  final workouts =
      (ref.watch(workoutsProvider).valueOrNull ?? const <Workout>[]).where(
        (w) => w.daysAgo >= newest && w.daysAgo <= oldest,
      );
  var steps = 0, tracked = 0, met = 0, done = 0, due = 0;
  for (int day = newest; day <= oldest; day++) {
    final count = stepsOn(day);
    if (count != null) {
      tracked++;
      steps += count;
      if (count >= settings.stepGoal) met++;
    }
    for (final h in habits.habits) {
      if (!habits.due(h, day)) continue;
      due++;
      if (habits.isDone(h.id, day)) done++;
    }
  }
  return PeriodSummary(
    workouts: workouts.length,
    workoutTarget: settings.weeklyWorkoutTarget,
    minutes: workouts.fold(0, (total, w) => total + w.minutes),
    steps: steps,
    trackedDays: tracked,
    days: oldest - newest + 1,
    goalMetDays: met,
    habitsDone: done,
    habitsDue: due,
  );
}
