import 'dart:math' as math;

/// A heart rate and how clearly the pulse showed (0 to 1).
class PulseEstimate {
  const PulseEstimate(this.bpm, this.confidence);
  final int bpm;
  final double confidence;
}

/// Values per second after resampling.
const pulseRate = 30.0;

/// Use case: beats per minute from fingertip brightness over time. [times]
/// are seconds, [values] the brightness at each time. It needs 6 seconds or
/// more, and gives null when no steady pulse shows.
///
/// 1. Resample to 30 values a second: the camera's timing is uneven.
/// 2. Take away the slow drift (a 1-second moving average), so only the
///    beat-to-beat change is left, and smooth out the noise a little.
/// 3. Autocorrelation: compare the signal with itself shifted by 0.33 to
///    1.5 seconds (180 to 40 bpm). The shift where it matches best is the
///    time of one beat.
PulseEstimate? estimatePulse(
  List<double> times,
  List<double> values, {
  double minConfidence = 0.3,
}) {
  if (times.length < 2 || times.last - times.first < 6) return null;

  // 1. Even spacing, by straight lines between the camera's samples.
  final count = ((times.last - times.first) * pulseRate).floor();
  final even = List<double>.filled(count, 0);
  var j = 0;
  for (var i = 0; i < count; i++) {
    final t = times.first + i / pulseRate;
    while (j < times.length - 2 && times[j + 1] < t) {
      j++;
    }
    final span = times[j + 1] - times[j];
    final f = span <= 0 ? 0.0 : ((t - times[j]) / span).clamp(0.0, 1.0);
    even[i] = values[j] + (values[j + 1] - values[j]) * f;
  }

  // 2. The pulse alone. The edges are dropped: their averages are lopsided.
  final drift = movingAverage(even, pulseRate.round());
  final pulse = movingAverage([
    for (var i = 0; i < count; i++) even[i] - drift[i],
  ], 3);
  final edge = (pulseRate / 2).round();
  if (pulse.length - 2 * edge < 4 * pulseRate) return null;
  final x = pulse.sublist(edge, pulse.length - edge);
  final mean = x.reduce((a, b) => a + b) / x.length;
  for (var i = 0; i < x.length; i++) {
    x[i] -= mean;
  }
  final energy = x.fold(0.0, (sum, v) => sum + v * v);
  if (energy < 1e-9) return null; // a flat line: nothing to measure

  // 3. How well the signal matches itself [lag] values later (1 = exactly).
  final minLag = (pulseRate * 60 / 180).round(); // 180 bpm
  final maxLag = (pulseRate * 60 / 40).round(); // 40 bpm
  double match(int lag) {
    var sum = 0.0;
    for (var i = 0; i + lag < x.length; i++) {
      sum += x[i] * x[i + lag];
    }
    return sum / energy * x.length / (x.length - lag);
  }

  final r = {
    for (var lag = minLag - 1; lag <= maxLag + 1; lag++) lag: match(lag),
  };
  var best = minLag;
  for (var lag = minLag; lag <= maxLag; lag++) {
    if (r[lag]! > r[best]!) best = lag;
  }
  // A match two beats apart is nearly as good as one beat apart, and
  // would halve the rate. Take the shortest shift that is a peak and
  // nearly as good.
  for (var lag = minLag; lag < best; lag++) {
    final peak = r[lag]! >= r[lag - 1]! && r[lag]! >= r[lag + 1]!;
    if (peak && r[lag]! >= 0.9 * r[best]!) {
      best = lag;
      break;
    }
  }
  final confidence = r[best]!;
  if (confidence < minConfidence) return null;

  // Between two samples: the top of a parabola through the best three.
  final (a, b, c) = (r[best - 1]!, r[best]!, r[best + 1]!);
  final bend = a - 2 * b + c;
  final shift = bend == 0 ? 0.0 : (0.5 * (a - c) / bend).clamp(-0.5, 0.5);
  final beatSeconds = (best + shift) / pulseRate;
  return PulseEstimate((60 / beatSeconds).round(), math.min(confidence, 1.0));
}

/// Each value replaced by the mean of the [window] values around it.
List<double> movingAverage(List<double> v, int window) {
  final sums = List<double>.filled(v.length + 1, 0);
  for (var i = 0; i < v.length; i++) {
    sums[i + 1] = sums[i] + v[i];
  }
  final half = window ~/ 2;
  return [
    for (var i = 0; i < v.length; i++)
      () {
        final lo = math.max(0, i - half), hi = math.min(v.length, i + half + 1);
        return (sums[hi] - sums[lo]) / (hi - lo);
      }(),
  ];
}
