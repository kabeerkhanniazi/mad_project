/// Steps per day, counted by the phone and kept on the phone.
abstract class StepsRepository {
  /// Steps by calendar day (local midnight). Emits again after each change.
  Stream<Map<DateTime, int>> watchDays();

  /// Adds one reading of the sensor's running total, taken at [at].
  Future<void> record(int total, DateTime at);
}
