/// Heart rate and blood pressure, from the Zero Luna watch or (heart rate
/// only) the phone camera.
library;

enum VitalKind {
  heartRate('Heart rate', 'bpm'),
  bloodPressure('Blood pressure', 'mmHg');

  const VitalKind(this.label, this.unit);
  final String label, unit;
}

enum VitalSource {
  watch('Zero Luna'),
  camera('Phone camera');

  const VitalSource(this.label);
  final String label;
}

/// One reading. For blood pressure, [value] is the systolic (upper) number
/// and [diastolic] the lower one; heart rate has no [diastolic].
class Vital {
  const Vital({
    required this.kind,
    required this.measuredAt,
    required this.value,
    this.diastolic,
    this.source = VitalSource.watch,
  });

  const Vital.heartRate(
    this.measuredAt,
    int bpm, {
    this.source = VitalSource.watch,
  }) : kind = VitalKind.heartRate,
       value = bpm,
       diastolic = null;

  const Vital.bloodPressure(this.measuredAt, int systolic, int this.diastolic)
    : kind = VitalKind.bloodPressure,
      value = systolic,
      source = VitalSource.watch;

  final VitalKind kind;
  final DateTime measuredAt;
  final int value;
  final int? diastolic;
  final VitalSource source;

  /// "68" or "117/77".
  String get reading => diastolic == null ? '$value' : '$value/$diastolic';
}
