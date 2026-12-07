import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/format.dart';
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

final habitsProvider = NotifierProvider<HabitsNotifier, HabitLog>(
  HabitsNotifier.new,
);

class HabitsNotifier extends Notifier<HabitLog> {
  int _next = 1;
  @override
  HabitLog build() => const HabitLog(sampleHabits, sampleCompletions);

  void save({
    String? id,
    required String name,
    required Set<int> weekdays,
    int? reminder,
  }) {
    final existing = state.habits.where((h) => h.id == id).firstOrNull;
    final h = Habit(
      id: id ?? 'habit-${_next++}',
      name: name,
      weekdays: Set.unmodifiable(weekdays),
      sinceDaysAgo: existing?.sinceDaysAgo ?? 0,
      archived: existing?.archived ?? false,
      reminderMinutes: reminder,
    );
    state = HabitLog(
      id == null
          ? [h, ...state.habits]
          : [
              for (final old in state.habits)
                if (old.id == id) h else old,
            ],
      state.completions,
    );
  }

  void toggle(Habit habit, int day) {
    if (!state.due(habit, day)) return;
    final ticks = {...state.completions};
    final key = '${habit.id}@$day';
    if (!ticks.remove(key)) ticks.add(key);
    state = HabitLog(state.habits, ticks);
  }

  void archive(String id) {
    state = HabitLog([
      for (final h in state.habits)
        if (h.id == id)
          Habit(
            id: h.id,
            name: h.name,
            weekdays: h.weekdays,
            sinceDaysAgo: h.sinceDaysAgo,
            archived: true,
            reminderMinutes: h.reminderMinutes,
          )
        else
          h,
    ], state.completions);
  }

  void clear() => state = const HabitLog([], {});
}
