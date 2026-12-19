/// The Zero Luna watch, behind a contract so tests use a fake watch.
library;

enum WatchLink {
  /// Not connected yet, or the connection dropped.
  disconnected,
  connecting,
  connected,

  /// Bluetooth is switched off for the whole phone.
  bluetoothOff,
}

class WatchStatus {
  const WatchStatus(this.link, {this.name, this.battery});
  final WatchLink link;

  /// The name the watch gives itself ("LUNA"), once connected.
  final String? name;

  /// Battery percent, read when the app connects.
  final int? battery;

  bool get connected => link == WatchLink.connected;
}

/// Systolic and diastolic, in mmHg.
typedef BloodPressure = ({int systolic, int diastolic});

/// A watch action failed. [message] is written for the user.
class WatchException implements Exception {
  const WatchException(this.message, {this.needsSettings = false});
  final String message;

  /// True when only Android Settings can fix it (a refused permission).
  final bool needsSettings;

  @override
  String toString() => message;
}

abstract class WatchService {
  WatchStatus get status;

  /// Every change of [status] from now on.
  Stream<WatchStatus> statusChanges();

  /// Finds the watch the phone is paired with and connects to it. When
  /// Bluetooth is off it sets [status] to bluetoothOff instead.
  /// Throws [WatchException] when there is no watch or no permission.
  Future<void> connect();

  Future<void> disconnect();

  /// Android's "Turn on Bluetooth?" dialog.
  Future<void> turnOnBluetooth();

  /// One measurement, which takes the watch up to a minute. Throws
  /// [WatchException] when it is not on a wrist or does not answer.
  Future<int> measureHeartRate();

  Future<BloodPressure> measureBloodPressure();

  /// Heart rate for as long as it is listened to (while recording).
  Stream<int> liveHeartRate();
}
