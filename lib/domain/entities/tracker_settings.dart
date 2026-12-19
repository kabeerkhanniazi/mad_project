/// The user's profile and preferences.
library;

// ThemeMode is a plain enum; the domain uses no widgets.
import 'package:material_ui/material_ui.dart' show ThemeMode;

class TrackerSettings {
  const TrackerSettings({
    required this.name,
    required this.email,
    required this.stepGoal,
    required this.weeklyWorkoutTarget,
    required this.dailyReminder,
    required this.reminderMinutes,
    this.tracking = true,
    this.theme = ThemeMode.system,
    this.hasSampleSteps = true,
  });

  final String name;
  final String email;
  final bool tracking, hasSampleSteps;
  final ThemeMode theme;
  int? stepsOnDay(int day) =>
      hasSampleSteps && (tracking || day != 0) ? stepsOn(day) : null;
  final int stepGoal;
  final int weeklyWorkoutTarget;
  final bool dailyReminder;

  /// Minutes after midnight, 19 * 60 = 19:00.
  final int reminderMinutes;

  /// The daily goal for the Active minutes ring. Fixed until Settings lets
  /// the user change it.
  int get activeMinutesGoal => 30;
}

/// The profile after "Clear demo data", and while the database loads.
const clearedSettings = TrackerSettings(
  name: '',
  email: '',
  stepGoal: 8000,
  weeklyWorkoutTarget: 3,
  dailyReminder: false,
  reminderMinutes: 1140,
  tracking: false,
  hasSampleSteps: false,
);

/// Steps per day. Index 0 is today, 1 is yesterday, and so on.
/// Null means the phone did not record that day ("not tracked").
const sampleStepsByDaysAgo = <int?>[
  6300, 9120, 8480, 10450, 7480, null, 8230, 5120, 8890, 9340, //
  null, null, 7210, 8640, 11020, 6480, 8120, 9900, 4300, 8010, //
  7700, null, 8600, 5900,
];

int? stepsOn(int daysAgo) =>
    daysAgo >= 0 && daysAgo < sampleStepsByDaysAgo.length
    ? sampleStepsByDaysAgo[daysAgo]
    : null;
