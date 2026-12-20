/// The back camera and its flash through the camera plugin. Each frame is
/// reduced to two numbers right away: nothing is recorded or saved.
library;

import 'dart:async';

import 'package:camera/camera.dart';

import '../../../domain/services/pulse_sensor.dart';

class CameraPulseSensor implements PulseSensor {
  CameraController? _camera;
  StreamController<PulseFrame>? _frames;

  @override
  Future<Stream<PulseFrame>> start() async {
    await stop();
    final List<CameraDescription> cameras;
    try {
      cameras = await availableCameras();
    } on CameraException catch (e) {
      throw _explain(e);
    }
    final back = cameras
        .where((c) => c.lensDirection == CameraLensDirection.back)
        .firstOrNull;
    if (back == null) {
      throw const PulseSensorException('This phone has no back camera.');
    }
    // Small frames are enough for one average, and quick to read.
    final camera = CameraController(
      back,
      ResolutionPreset.low,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    try {
      await camera.initialize(); // Android asks for the camera here
      await camera.setFlashMode(FlashMode.torch);
    } on CameraException catch (e) {
      await camera.dispose();
      throw _explain(e);
    }
    _camera = camera;
    final frames = _frames = StreamController<PulseFrame>();
    final clock = Stopwatch()..start();
    await camera.startImageStream((image) {
      if (!frames.isClosed) frames.add(measureFrame(image, clock.elapsed));
    });
    return frames.stream;
  }

  @override
  Future<void> stop() async {
    final camera = _camera, frames = _frames;
    _camera = null;
    _frames = null;
    // Not awaited: after the listener cancels, close() never completes,
    // and the camera must still be released below.
    if (frames != null) unawaited(frames.close());
    if (camera == null) return;
    try {
      if (camera.value.isStreamingImages) await camera.stopImageStream();
      await camera.setFlashMode(FlashMode.off);
    } on CameraException {
      // Closing anyway.
    }
    await camera.dispose();
  }

  static PulseSensorException _explain(CameraException e) {
    if (e.code.startsWith('CameraAccess')) {
      return PulseSensorException(
        'Allow the camera to measure your pulse with it.',
        needsSettings:
            e.code.contains('WithoutPrompt') || e.code.contains('Restricted'),
      );
    }
    return PulseSensorException('The camera did not start (${e.code}).');
  }
}

/// The middle half of a YUV frame: the mean brightness (Y) and the mean
/// redness (V, above 128 when red). A lit fingertip makes it all red.
PulseFrame measureFrame(CameraImage image, Duration time) {
  final w = image.width, h = image.height;
  final y = image.planes[0];
  var sum = 0, count = 0;
  for (var row = h ~/ 4; row < h * 3 ~/ 4; row += 4) {
    for (var col = w ~/ 4; col < w * 3 ~/ 4; col += 4) {
      final i = row * y.bytesPerRow + col;
      if (i < y.bytes.length) {
        sum += y.bytes[i];
        count++;
      }
    }
  }
  var redness = 128.0;
  if (image.planes.length >= 3) {
    // V has one value for each 2 x 2 block, so half the rows and columns.
    final v = image.planes[2];
    final stride = v.bytesPerPixel ?? 1;
    var vSum = 0, vCount = 0;
    for (var row = h ~/ 8; row < h * 3 ~/ 8; row += 4) {
      for (var col = w ~/ 8; col < w * 3 ~/ 8; col += 4) {
        final i = row * v.bytesPerRow + col * stride;
        if (i < v.bytes.length) {
          vSum += v.bytes[i];
          vCount++;
        }
      }
    }
    if (vCount > 0) redness = vSum / vCount;
  }
  final brightness = count == 0 ? 0.0 : sum / count;
  return PulseFrame(
    time,
    brightness,
    fingerOn: isFingertip(brightness: brightness, redness: redness),
  );
}

/// A fingertip over the lens with the flash on: red, and neither dark nor
/// burnt out to white.
bool isFingertip({required double brightness, required double redness}) =>
    redness > 150 && brightness > 25 && brightness < 245;
