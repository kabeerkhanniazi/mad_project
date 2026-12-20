import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/services/notification_service.dart';
import '../../domain/usecases/plan_reminders.dart';
import 'habits_providers.dart';
import 'settings_providers.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => getIt<NotificationService>(),
);

/// The reminders the phone should hold, or null while the data loads.
/// MyApp schedules them again whenever this list changes.
final reminderPlanProvider = Provider<List<Reminder>?>((ref) {
  final log = ref.watch(habitsProvider).valueOrNull;
  final settings = ref.watch(settingsStreamProvider).valueOrNull;
  if (log == null || settings == null) return null;
  return planReminders(log, settings);
});
