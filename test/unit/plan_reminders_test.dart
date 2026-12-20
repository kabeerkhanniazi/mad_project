import 'package:fitness_habit_tracker/data/datasources/device/local_notification_service.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/domain/services/notification_service.dart';
import 'package:fitness_habit_tracker/domain/usecases/plan_reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

Habit habit(String id, {int? at, Set<int> days = const {1, 3, 5}}) => Habit(
  id: id,
  name: 'Habit $id',
  weekdays: days,
  since: DateTime(2026, 12, 1),
  reminderMinutes: at,
);

const settings = TrackerSettings(
  name: 'Sara',
  email: 'sara@example.com',
  stepGoal: 8000,
  weeklyWorkoutTarget: 3,
  dailyReminder: true,
  reminderMinutes: 19 * 60,
);

void main() {
  test('The daily reminder, then each habit with a reminder time', () {
    final log = HabitLog([
      habit('a', at: 7 * 60 + 30),
      habit('b'), // no reminder time
      Habit(
        id: 'c',
        name: 'Archived',
        weekdays: const {1},
        since: DateTime(2026, 12, 1),
        archived: true,
        reminderMinutes: 600,
      ),
    ], const {});
    final plan = planReminders(log, settings);
    expect(plan.map((r) => r.title), ['Time to log today', 'Habit a']);
    expect(plan.first.weekdays, hasLength(7));
    expect(plan.last.minutes, 7 * 60 + 30);
    expect(plan.last.weekdays, {1, 3, 5}); // only on the habit's days
  });

  test('Daily reminder off: only the habits remain', () {
    const off = TrackerSettings(
      name: '',
      email: '',
      stepGoal: 8000,
      weeklyWorkoutTarget: 3,
      dailyReminder: false,
      reminderMinutes: 19 * 60,
    );
    final plan = planReminders(HabitLog([habit('a', at: 60)], const {}), off);
    expect(plan.single.title, 'Habit a');
  });

  test('Two plans with the same reminders are equal', () {
    const a = Reminder(title: 't', body: 'b', minutes: 1, weekdays: {1, 2});
    const b = Reminder(title: 't', body: 'b', minutes: 1, weekdays: {2, 1});
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      a,
      isNot(const Reminder(title: 't', body: 'b', minutes: 2, weekdays: {1})),
    );
  });

  test('The next reminder time, in the phone time zone', () {
    tzdata.initializeTimeZones();
    final karachi = tz.getLocation('Asia/Karachi');
    // Sunday 20 Dec 2026, 03:00 in Islamabad.
    final now = tz.TZDateTime(karachi, 2026, 12, 20, 3);
    final monday = nextTime(DateTime.monday, 7 * 60 + 30, now);
    expect([monday.day, monday.hour, monday.minute], [21, 7, 30]);
    // Today, later on.
    expect(nextTime(DateTime.sunday, 4 * 60, now).day, 20);
    // Today, but already past: next week.
    expect(nextTime(DateTime.sunday, 2 * 60, now).day, 27);
    expect(monday.location.name, 'Asia/Karachi');
  });
}
