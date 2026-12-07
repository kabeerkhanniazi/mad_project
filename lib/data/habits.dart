import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/format.dart';
import 'db/app_database.dart';
import 'db/drift_habits_repository.dart';
import 'habits_repository.dart';
import 'sample_data.dart';

class HabitLog {
  const HabitLog(this.habits, this.completions);
  final List<Habit> habits;
  final Set<String> completions;

  bool isDone(String id, int day) => completions.contains('$id@$day');
  bool activeOn(Habit h, int day) =>
      day <= h.sinceDaysAgo && (!h.archived || day > 0);
  bool due(Habit h, int day) =>
      activeOn(h, day) && h.isScheduledOn(dateDaysAgo(day));
  int streak(Habit h, int day) {
    var count = 0;
    for (int d = day; d <= h.sinceDaysAgo; d++) {
      if (!due(h, d)) continue;
      if (isDone(h.id, d)) {
        count++;
      } else if (d != 0) {
        break;
      }
    }
    return count;
  }
}

/// What the screens show while the database is still loading.
const emptyHabitLog = HabitLog([], {});

// THE ONE LINE you change when the data source changes:
final habitsRepositoryProvider = Provider<HabitsRepository>(
  (ref) => DriftHabitsRepository(ref.watch(databaseProvider)),
);

/// Habits and their ticks from the database (an `AsyncValue<HabitLog>`).
final habitsProvider = StreamProvider<HabitLog>(
  (ref) => ref.watch(habitsRepositoryProvider).watch(),
);
