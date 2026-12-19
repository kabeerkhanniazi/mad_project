/// A logged workout with its exercises and sets.
library;

import '../../core/utils/format.dart';

enum WorkoutType { strength, timed }

/// One row in an exercise: reps, optional weight, and whether it was done.
class ExerciseSet {
  const ExerciseSet(this.reps, [this.kg, this.done = true]);

  final int reps;

  /// Null for bodyweight exercises.
  final double? kg;
  final bool done;
}

class WorkoutExercise {
  const WorkoutExercise(this.exerciseId, this.name, this.sets);

  /// The catalogue id ('manual' for an exercise typed by the user).
  final String exerciseId;

  /// Copied when the exercise is added, so a saved workout still shows its
  /// exercise names when the catalogue (the wger API) is not reachable.
  final String name;
  final List<ExerciseSet> sets;
}

class Workout {
  const Workout({
    required this.id,
    required this.title,
    required this.date,
    required this.startMinutes,
    required this.minutes,
    required this.createdAt,
    this.type = WorkoutType.strength,
    this.exercises = const [],
    this.favourite = false,
  });

  final String id;
  final String title;

  /// The calendar day of the workout. Stored as a real date, so "Today"
  /// becomes "Yesterday" by itself after midnight.
  final DateTime date;

  /// When the record was saved. Lists show the newest first.
  final DateTime createdAt;

  /// Start time, minutes after midnight.
  final int startMinutes;
  final int minutes;
  final WorkoutType type;
  final List<WorkoutExercise> exercises;

  final bool favourite;

  /// 0 for today, 1 for yesterday, and so on.
  int get daysAgo => calendarDaysAgo(date);

  Workout copyWith({String? id, bool? favourite, DateTime? createdAt}) =>
      Workout(
        id: id ?? this.id,
        title: title,
        date: date,
        startMinutes: startMinutes,
        minutes: minutes,
        createdAt: createdAt ?? this.createdAt,
        type: type,
        exercises: exercises,
        favourite: favourite ?? this.favourite,
      );

  String get description => [
    dayLabel(daysAgo),
    if (minutes > 0) '$minutes min',
    type == WorkoutType.timed
        ? 'Timed activity'
        : plural(exercises.length, 'exercise'),
  ].join(' | ');
}
