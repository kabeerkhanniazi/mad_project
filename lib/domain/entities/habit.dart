/// Habits and the record of which days they were done.
library;

import '../../core/utils/format.dart';

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.weekdays,
    required this.since,
    this.archived = false,
    this.reminderMinutes,
  });

  final String id;
  final String name;

  /// 1 = Monday ... 7 = Sunday, like DateTime.weekday.
  final Set<int> weekdays;

  /// The first day the habit counts. A real date, so streaks stay correct.
  final DateTime since;

  int get sinceDaysAgo => calendarDaysAgo(since);
  final bool archived;

  /// Reminder time in minutes after midnight, or null for no reminder.
  final int? reminderMinutes;

  bool isScheduledOn(DateTime day) => weekdays.contains(day.weekday);
}

/// Every habit with its ticks, written as "habitId@daysAgo".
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

/// Ready-made habits on the "Fitness template" tab of the habit editor.
const fitnessHabitTemplates = <({String name, Set<int> weekdays})>[
  (name: 'Stretch for 10 minutes', weekdays: {1, 2, 3, 4, 5, 6, 7}),
  (name: 'Walk outside', weekdays: {1, 2, 3, 4, 5, 6, 7}),
  (name: 'Drink water with every meal', weekdays: {1, 2, 3, 4, 5, 6, 7}),
  (name: 'Strength session', weekdays: {1, 3, 5}),
  (name: 'Take the stairs', weekdays: {1, 2, 3, 4, 5}),
  (name: 'Be in bed by 23:00', weekdays: {1, 2, 3, 4, 7}),
];
