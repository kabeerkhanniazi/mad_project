/// The phone's own step sensor, behind a contract so tests count by hand.
library;

enum StepAccess {
  granted,

  /// Not allowed yet; the app may ask.
  denied,

  /// Refused with "don't ask again": only Settings can change it.
  deniedForever,

  /// This phone has no step sensor.
  unavailable,
}

abstract class StepCounter {
  Future<StepAccess> check();

  /// Shows Android's "physical activity" permission prompt if it may.
  Future<StepAccess> request();

  /// The sensor's running total: steps since the phone last started. It
  /// counts all day, also while the app is closed.
  Stream<int> totals();
}
