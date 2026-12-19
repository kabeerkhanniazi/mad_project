import '../entities/entities.dart';

/// Readings from the watch, kept on the phone.
abstract class VitalsRepository {
  /// Every reading, newest first. Emits again after each change.
  Stream<List<Vital>> watchAll();

  Future<void> add(Vital vital);
}
