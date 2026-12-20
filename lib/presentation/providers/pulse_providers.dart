import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/entities.dart';
import '../../domain/services/pulse_sensor.dart';
import '../../domain/usecases/estimate_pulse.dart';
import 'watch_providers.dart';

final pulseSensorProvider = Provider<PulseSensor>(
  (ref) => getIt<PulseSensor>(),
);

enum PulsePhase { idle, starting, measuring, done, failed }

class PulseState {
  const PulseState({
    this.phase = PulsePhase.idle,
    this.fingerOn = false,
    this.progress = 0,
    this.wave = const [],
    this.bpm,
    this.error,
  });

  final PulsePhase phase;
  final bool fingerOn;

  /// 0 to 1 of the time needed.
  final double progress;

  /// The last few seconds of the pulse, for the line on screen.
  final List<double> wave;
  final int? bpm;
  final PulseSensorException? error;
}

/// One measurement with the phone camera. Closed with its screen, so the
/// camera and the flash never stay on.
class CameraPulseNotifier extends AutoDisposeNotifier<PulseState> {
  /// Fingertip time needed for one reading.
  static const needed = 15.0;

  /// The camera adjusts to the finger for about a second: left out.
  static const settle = 1.0;

  /// Kept from build(): providers cannot be read while this one closes.
  late PulseSensor _sensor;
  StreamSubscription<PulseFrame>? _frames;
  final _times = <double>[], _values = <double>[];
  double? _touchedAt;

  @override
  PulseState build() {
    _sensor = ref.read(pulseSensorProvider);
    ref.onDispose(_close);
    return const PulseState();
  }

  Future<void> start() async {
    await _close();
    _forget();
    state = const PulseState(phase: PulsePhase.starting);
    try {
      final frames = await _sensor.start();
      state = const PulseState(phase: PulsePhase.measuring);
      _frames = frames.listen(_onFrame);
    } on PulseSensorException catch (e) {
      state = PulseState(phase: PulsePhase.failed, error: e);
    }
  }

  Future<void> cancel() async {
    await _close();
    state = const PulseState();
  }

  void _onFrame(PulseFrame f) {
    if (state.phase != PulsePhase.measuring) return;
    final t = f.time.inMicroseconds / 1e6;
    if (!f.fingerOn) {
      // Lifted: the pulse line breaks, so the count starts again.
      _forget();
      if (state.fingerOn || state.progress > 0) {
        state = const PulseState(phase: PulsePhase.measuring);
      }
      return;
    }
    _touchedAt ??= t;
    if (t - _touchedAt! < settle) {
      if (!state.fingerOn) {
        state = const PulseState(phase: PulsePhase.measuring, fingerOn: true);
      }
      return;
    }
    _times.add(t);
    _values.add(f.brightness);
    final done = t - _times.first;
    if (done < needed) {
      state = PulseState(
        phase: PulsePhase.measuring,
        fingerOn: true,
        progress: done / needed,
        wave: _wave(),
      );
      return;
    }
    final estimate = estimatePulse(_times, _values);
    final wave = _wave();
    _close();
    state = estimate == null
        ? const PulseState(
            phase: PulsePhase.failed,
            error: PulseSensorException(
              'No steady pulse. Rest your fingertip lightly on the camera and '
              'the flash, keep still, and try again.',
            ),
          )
        : PulseState(phase: PulsePhase.done, bpm: estimate.bpm, wave: wave);
  }

  /// The last 4 seconds with the slow drift taken away.
  List<double> _wave() {
    final last = _values.length > 120
        ? _values.sublist(_values.length - 120)
        : _values;
    final drift = movingAverage(last, 30);
    return [for (var i = 0; i < last.length; i++) last[i] - drift[i]];
  }

  Future<void> save() async {
    final bpm = state.bpm;
    if (bpm == null) return;
    await ref
        .read(vitalsRepositoryProvider)
        .add(Vital.heartRate(DateTime.now(), bpm, source: VitalSource.camera));
  }

  void _forget() {
    _times.clear();
    _values.clear();
    _touchedAt = null;
  }

  Future<void> _close() async {
    final frames = _frames;
    _frames = null;
    // Frames stop at once; waiting for cancel() would only delay turning
    // the camera and the flash off.
    unawaited(frames?.cancel());
    await _sensor.stop();
  }
}

final cameraPulseProvider =
    AutoDisposeNotifierProvider<CameraPulseNotifier, PulseState>(
      CameraPulseNotifier.new,
    );
