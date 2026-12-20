/// The phone camera as a pulse sensor. With the flash on and a fingertip
/// over the lens, the fingertip gets a little darker each time the heart
/// pushes blood into it (the same idea as the optical sensor on a watch).
library;

/// One camera frame, reduced to what the measurement needs.
class PulseFrame {
  const PulseFrame(this.time, this.brightness, {required this.fingerOn});

  /// Since the camera started.
  final Duration time;

  /// The mean brightness of the middle of the image, 0 to 255.
  final double brightness;

  /// Whether the frame looks like a lit fingertip: red all over.
  final bool fingerOn;
}

class PulseSensorException implements Exception {
  const PulseSensorException(this.message, {this.needsSettings = false});
  final String message;

  /// True when only Android Settings can fix it (camera refused for good).
  final bool needsSettings;

  @override
  String toString() => message;
}

abstract class PulseSensor {
  /// Starts the back camera with the flash on, then gives a frame for each
  /// picture. Throws [PulseSensorException] when the camera is refused.
  Future<Stream<PulseFrame>> start();

  /// Flash off and camera closed.
  Future<void> stop();
}
