/// Totals for one week or month, derived from workouts, habits and steps.
class PeriodSummary {
  const PeriodSummary({
    required this.workouts,
    required this.workoutTarget,
    required this.minutes,
    required this.steps,
    required this.trackedDays,
    required this.days,
    required this.goalMetDays,
    required this.habitsDone,
    required this.habitsDue,
  });

  final int workouts;
  final int workoutTarget;
  final int minutes;
  final int steps;
  final int trackedDays;

  /// Days in the period up to today.
  final int days;
  final int goalMetDays;
  final int habitsDone;
  final int habitsDue;

  int? get habitPercent =>
      habitsDue == 0 ? null : (habitsDone * 100 / habitsDue).round();

  bool get targetMet => workouts >= workoutTarget;

  bool get isEmpty => workouts == 0 && trackedDays == 0 && habitsDone == 0;
}
