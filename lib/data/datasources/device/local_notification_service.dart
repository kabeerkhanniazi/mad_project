/// Notifications through flutter_local_notifications. Reminders repeat
/// weekly; Android delivers them even when the app is closed, and the
/// plugin schedules them again after the phone restarts.
library;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../domain/services/notification_service.dart';

class LocalNotificationService implements NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Habit and daily reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// The test notification has its own id, after the scheduled ones.
  static const _testId = 100000;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Once: the plugin, and the phone's time zone, so that "07:30" means
  /// 07:30 where the phone is (Asia/Karachi here).
  Future<void> _init() => _ready ??= () async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Unknown zone name: times stay in UTC rather than crashing.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }();

  @override
  Future<bool> requestPermission() async {
    await _init();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> schedule(List<Reminder> reminders) async {
    await _init();
    // Scheduled ones only: a notification already on screen stays.
    await _plugin.cancelAllPendingNotifications();
    var id = 0;
    for (final r in reminders) {
      for (final day in r.weekdays) {
        await _plugin.zonedSchedule(
          id: id++,
          title: r.title,
          body: r.body,
          scheduledDate: nextTime(day, r.minutes, tz.TZDateTime.now(tz.local)),
          notificationDetails: _details,
          // Inexact needs no special alarm permission; Android may
          // deliver a reminder a few minutes late to save battery.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          // Then every week on the same day and time.
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    }
  }

  @override
  Future<void> showNow({required String title, required String body}) async {
    await _init();
    await _plugin.show(
      id: _testId,
      title: title,
      body: body,
      notificationDetails: _details,
    );
  }
}

/// The first [weekday] at [minutes] after midnight that is after [now].
tz.TZDateTime nextTime(int weekday, int minutes, tz.TZDateTime now) {
  for (var add = 0; ; add++) {
    final t = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day + add,
      minutes ~/ 60,
      minutes % 60,
    );
    if (t.weekday == weekday && t.isAfter(now)) return t;
  }
}
