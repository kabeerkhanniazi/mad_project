/// Reminders in the phone's notification shade, behind a contract so the
/// tests check what would be scheduled without a phone.
library;

/// One reminder that repeats every week on [weekdays] (1 = Monday ...
/// 7 = Sunday) at [minutes] after midnight.
class Reminder {
  const Reminder({
    required this.title,
    required this.body,
    required this.minutes,
    required this.weekdays,
  });

  final String title, body;
  final int minutes;
  final Set<int> weekdays;

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.title == title &&
      other.body == body &&
      other.minutes == minutes &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.containsAll(weekdays);

  @override
  int get hashCode =>
      Object.hash(title, body, minutes, Object.hashAllUnordered(weekdays));
}

abstract class NotificationService {
  /// Shows Android's "Allow notifications?" prompt when Android still may
  /// (13 and later). True when the app may show notifications.
  Future<bool> requestPermission();

  /// Replaces every scheduled reminder with [reminders].
  Future<void> schedule(List<Reminder> reminders);

  /// Shows one notification now.
  Future<void> showNow({required String title, required String body});
}
