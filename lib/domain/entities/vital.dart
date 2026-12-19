/// Heart rate and blood pressure measured by the Zero Luna watch.
library;

enum VitalKind {
  heartRate('Heart rate', 'bpm'),
  bloodPressure('Blood pressure', 'mmHg');

  const VitalKind(this.label, this.unit);
  final String label, unit;
}

/// One reading. For blood pressure, [value] is the systolic (upper) number
/// and [diastolic] the lower one; heart rate has no [diastolic].
class Vital {
  const Vital({
    required this.kind,
    required this.measuredAt,
    required this.value,
    this.diastolic,
  });

  const Vital.heartRate(this.measuredAt, int bpm)
    : kind = VitalKind.heartRate,
      value = bpm,
      diastolic = null;

  const Vital.bloodPressure(this.measuredAt, int systolic, int this.diastolic)
    : kind = VitalKind.bloodPressure,
      value = systolic;

  final VitalKind kind;
  final DateTime measuredAt;
  final int value;
  final int? diastolic;

  /// "68" or "117/77".
  String get reading => diastolic == null ? '$value' : '$value/$diastolic';
}
