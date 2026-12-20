import '../entities/entities.dart';
import '../services/notification_service.dart';

/// Use case: the reminders the phone should hold. The daily reminder from
/// Settings, plus one for each habit with a reminder time, on its own days.
/// Archived habits stay quiet.
List<Reminder> planReminders(HabitLog log, TrackerSettings settings) => [
  if (settings.dailyReminder)
    Reminder(
      title: 'Time to log today',
      body: 'Tick your habits and log your workout.',
      minutes: settings.reminderMinutes,
      weekdays: const {1, 2, 3, 4, 5, 6, 7},
    ),
  for (final h in log.habits)
    if (!h.archived && h.reminderMinutes != null)
      Reminder(
        title: h.name,
        body: 'Your habit for today. Open the app to tick it.',
        minutes: h.reminderMinutes!,
        weekdays: h.weekdays,
      ),
];
