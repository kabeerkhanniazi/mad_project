import 'dart:math' as math;

import 'package:fitness_habit_tracker/domain/usecases/estimate_pulse.dart';
import 'package:flutter_test/flutter_test.dart';

/// A pretend fingertip: [bpm] beats as small dips in brightness, with the
/// uneven timing, slow drift and noise of a real phone camera.
({List<double> t, List<double> v}) fingertip(
  double bpm, {
  double seconds = 15,
  double fps = 28,
  double noise = 0.3,
  int seed = 1,
}) {
  final random = math.Random(seed);
  final t = <double>[], v = <double>[];
  for (var now = 0.0; now < seconds;) {
    // A sharp pulse, not a smooth wave: it has harmonics, like a real one.
    final beat = math.pow((1 + math.sin(2 * math.pi * bpm / 60 * now)) / 2, 3);
    final drift = 6 * now / seconds; // the finger presses a little harder
    t.add(now);
    v.add(140 - 3 * beat + drift + noise * (random.nextDouble() * 2 - 1));
    now += 1 / fps + (random.nextDouble() - 0.5) * 0.012;
  }
  return (t: t, v: v);
}

void main() {
  for (final bpm in [48.0, 72.0, 95.0, 120.0, 150.0]) {
    test('A ${bpm.round()} bpm fingertip reads ${bpm.round()} bpm', () {
      final s = fingertip(bpm);
      final estimate = estimatePulse(s.t, s.v)!;
      expect(estimate.bpm, closeTo(bpm, 3));
      expect(estimate.confidence, greaterThan(0.5));
    });
  }

  test('Uneven camera timing between 15 and 30 frames a second', () {
    for (final fps in [15.0, 24.0, 30.0]) {
      final s = fingertip(80, fps: fps, seed: fps.round());
      expect(estimatePulse(s.t, s.v)!.bpm, closeTo(80, 3));
    }
  });

  test('No pulse: noise, a flat line or too short a recording', () {
    final random = math.Random(7);
    final t = [for (var i = 0; i < 450; i++) i / 30];
    final noise = [for (var i = 0; i < 450; i++) 100 + random.nextDouble()];
    expect(estimatePulse(t, noise), isNull);
    expect(estimatePulse(t, List.filled(450, 100.0)), isNull);
    final short = fingertip(72, seconds: 4);
    expect(estimatePulse(short.t, short.v), isNull);
    expect(estimatePulse(const [], const []), isNull);
  });

  test('The moving average keeps the length and evens out a step', () {
    final out = movingAverage([0, 0, 0, 3, 3, 3], 3);
    expect(out, hasLength(6));
    expect(out[2], 1);
    expect(out[3], 2);
    expect(out.first, 0);
  });
}
