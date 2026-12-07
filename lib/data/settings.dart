import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_data.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, TrackerSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<TrackerSettings> {
  @override
  TrackerSettings build() => sampleProfile;

  void update({
    String? name,
    String? email,
    int? stepGoal,
    int? weeklyTarget,
    bool? reminder,
    int? reminderMinutes,
    bool? tracking,
    ThemeMode? theme,
  }) {
    state = TrackerSettings(
      name: name ?? state.name,
      email: email ?? state.email,
      stepGoal: stepGoal ?? state.stepGoal,
      weeklyWorkoutTarget: weeklyTarget ?? state.weeklyWorkoutTarget,
      dailyReminder: reminder ?? state.dailyReminder,
      reminderMinutes: reminderMinutes ?? state.reminderMinutes,
      tracking: tracking ?? state.tracking,
      theme: theme ?? state.theme,
      hasSampleSteps: state.hasSampleSteps,
    );
  }

  void clear() => state = const TrackerSettings(
    name: '',
    email: '',
    stepGoal: 8000,
    weeklyWorkoutTarget: 3,
    dailyReminder: false,
    reminderMinutes: 1140,
    tracking: false,
    hasSampleSteps: false,
  );
}
