import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../entities/entities.dart';

/// The contract. Screens only know THIS, never Drift.
/// The Drift version is in db/drift_settings_repository.dart.
abstract class SettingsRepository {
  /// The profile and preferences. Emits again after every change.
  Stream<TrackerSettings> watch();

  /// Saves only the values that are given; the others stay as they are.
  Future<void> update({
    String? name,
    String? email,
    int? stepGoal,
    int? weeklyTarget,
    bool? reminder,
    int? reminderMinutes,
    bool? tracking,
    ThemeMode? theme,
  });

  /// "Clear demo data": deletes every workout, habit and tick and resets
  /// the profile, all in one transaction (all or nothing).
  Future<void> clearAllData();
}
