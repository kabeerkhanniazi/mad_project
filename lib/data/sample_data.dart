/// Seed records for the first launch, and the offline catalogue the tests use.
library;

import '../core/utils/format.dart';
import '../domain/entities/entities.dart';

// =================================================================== profile

const sampleProfile = TrackerSettings(
  name: 'Sara Ahmed',
  email: 'sara@example.com',
  stepGoal: 8000,
  weeklyWorkoutTarget: 3,
  dailyReminder: true,
  reminderMinutes: 19 * 60,
);

// ================================================================= exercises

const sampleExercises = <Exercise>[
  Exercise(
    id: 'e1',
    name: 'Bench press',
    category: 'Chest',
    equipment: ['Barbell', 'Bench'],
    muscles: ['Chest', 'Triceps', 'Front shoulders'],
    description:
        'Lie on a flat bench with your feet on the floor. Lower the '
        'bar to the middle of your chest, then press it up until your arms '
        'are straight.',
  ),
  Exercise(
    id: 'e2',
    name: 'Push-up',
    category: 'Chest',
    equipment: ['Bodyweight'],
    muscles: ['Chest', 'Triceps', 'Core'],
    description:
        'Start in a high plank with your hands under your shoulders. '
        'Keep your body straight, lower your chest towards the floor, then '
        'push back up.',
  ),
  Exercise(
    id: 'e3',
    name: 'Dumbbell fly',
    category: 'Chest',
    equipment: ['Dumbbell', 'Bench'],
    muscles: ['Chest'],
    description:
        'Lie on a bench with the dumbbells above your chest. Open '
        'your arms in a wide arc with soft elbows, then bring them back '
        'together.',
  ),
  Exercise(
    id: 'e4',
    name: 'Pull-up',
    category: 'Back',
    equipment: ['Pull-up bar'],
    muscles: ['Lats', 'Biceps'],
    description:
        'Hang from the bar with an overhand grip. Pull until your '
        'chin is over the bar, then lower yourself slowly.',
  ),
  Exercise(
    id: 'e5',
    name: 'Bent-over row',
    category: 'Back',
    equipment: ['Barbell'],
    muscles: ['Lats', 'Upper back', 'Biceps'],
    description:
        'Hinge at the hips with a flat back. Pull the bar to your '
        'lower ribs, squeeze your shoulder blades, then lower it.',
  ),
  Exercise(
    id: 'e6',
    name: 'Lat pulldown',
    category: 'Back',
    equipment: ['Machine'],
    muscles: ['Lats', 'Biceps'],
    description:
        'Sit with your thighs under the pads. Pull the bar down to '
        'your upper chest, then let it rise with control.',
  ),
  Exercise(
    id: 'e7',
    name: 'Squat',
    category: 'Legs',
    equipment: ['Barbell'],
    muscles: ['Quadriceps', 'Glutes', 'Hamstrings'],
    description:
        'Stand with feet shoulder-width apart and the bar on your '
        'upper back. Sit down and back until your thighs are level with the '
        'floor, then stand up.',
  ),
  Exercise(
    id: 'e8',
    name: 'Lunge',
    category: 'Legs',
    equipment: ['Bodyweight', 'Dumbbell'],
    muscles: ['Quadriceps', 'Glutes'],
    description:
        'Step forward and lower your back knee towards the floor. '
        'Push through the front heel to return, then switch legs.',
  ),
  Exercise(
    id: 'e9',
    name: 'Deadlift',
    category: 'Legs',
    equipment: ['Barbell'],
    muscles: ['Hamstrings', 'Glutes', 'Lower back'],
    description:
        'Stand with the bar over your mid-foot. Keep your back flat, '
        'push the floor away and stand tall, then lower the bar the same way.',
  ),
  Exercise(
    id: 'e10',
    name: 'Calf raise',
    category: 'Legs',
    equipment: ['Bodyweight'],
    muscles: ['Calves'],
    description:
        'Stand on the edge of a step. Rise onto your toes, pause, '
        'then lower your heels below the step.',
  ),
  Exercise(
    id: 'e11',
    name: 'Shoulder press',
    category: 'Shoulders',
    equipment: ['Dumbbell'],
    muscles: ['Shoulders', 'Triceps'],
    description:
        'Hold the dumbbells at shoulder height. Press them overhead '
        'until your arms are straight, then lower them.',
  ),
  Exercise(
    id: 'e12',
    name: 'Lateral raise',
    category: 'Shoulders',
    equipment: ['Dumbbell'],
    muscles: ['Side shoulders'],
    description:
        'Hold light dumbbells at your sides. Raise your arms out to '
        'shoulder height with a slight bend in the elbows, then lower them.',
  ),
  Exercise(
    id: 'e13',
    name: 'Bicep curl',
    category: 'Arms',
    equipment: ['Dumbbell'],
    muscles: ['Biceps'],
    description:
        'Keep your elbows by your sides. Curl the dumbbells up to '
        'your shoulders, then lower them slowly.',
  ),
  Exercise(
    id: 'e14',
    name: 'Triceps dip',
    category: 'Arms',
    equipment: ['Bench', 'Bodyweight'],
    muscles: ['Triceps'],
    description:
        'Put your hands on the edge of a bench behind you. Bend your '
        'elbows to lower your body, then press back up.',
  ),
  Exercise(
    id: 'e15',
    name: 'Plank',
    category: 'Abs',
    equipment: ['Bodyweight'],
    muscles: ['Core', 'Shoulders'],
    description:
        'Rest on your forearms and toes with your body in a straight '
        'line. Hold the position and keep breathing.',
  ),
  Exercise(
    id: 'e16',
    name: 'Russian twist',
    category: 'Abs',
    equipment: ['Bodyweight'],
    muscles: ['Obliques', 'Core'],
    description:
        'Sit with your knees bent and lean back a little. Turn your '
        'chest from side to side, touching the floor beside your hips.',
  ),
  Exercise(
    id: 'e17',
    name: 'Kettlebell swing',
    category: 'Cardio',
    equipment: ['Kettlebell'],
    muscles: ['Glutes', 'Hamstrings', 'Core'],
    description:
        'Hinge at the hips and swing the kettlebell between your '
        'legs. Drive your hips forward to swing it to chest height.',
  ),
  Exercise(
    id: 'e18',
    name: 'Jumping jacks',
    category: 'Cardio',
    equipment: ['Bodyweight'],
    muscles: ['Full body'],
    description:
        'Jump your feet out while raising your arms overhead, then '
        'jump back to the start. Keep a steady rhythm.',
  ),
  Exercise(
    id: 'e19',
    name: 'Jump rope',
    category: 'Cardio',
    equipment: ['Jump rope'],
    muscles: ['Calves', 'Shoulders'],
    description:
        'Turn the rope with your wrists and jump just high enough '
        'for it to pass under your feet.',
  ),
  Exercise(
    id: 'e20',
    name: 'Burpee',
    category: 'Cardio',
    equipment: ['Bodyweight'],
    muscles: ['Full body'],
    description:
        'Squat, place your hands down and jump your feet back into a '
        'plank. Jump your feet in again and leap up with your arms overhead.',
  ),
];

Exercise? exerciseById(String id) {
  for (final e in sampleExercises) {
    if (e.id == id) return e;
  }
  return null;
}

// ================================================================== workouts

/// Looks up the sample exercise name once, when the sample is built.
WorkoutExercise _sample(String id, List<ExerciseSet> sets) =>
    WorkoutExercise(id, exerciseById(id)!.name, sets);

/// Built when called, so the dates are relative to the day they are seeded.
/// The first record has the newest createdAt, so it is listed first.
List<Workout> get sampleWorkouts {
  final seededAt = DateTime.now();
  // At least a minute in the past: the database keeps whole seconds, so a
  // workout saved right after seeding still sorts above every sample.
  DateTime order(int i) => seededAt.subtract(Duration(minutes: i + 1));
  return [
    Workout(
      id: 'w1',
      title: 'Push day',
      date: dateDaysAgo(0),
      createdAt: order(0),
      startMinutes: 7 * 60 + 15,
      minutes: 52,
      exercises: [
        _sample('e1', [
          ExerciseSet(10, 40),
          ExerciseSet(8, 45),
          ExerciseSet(8, 45),
        ]),
        _sample('e11', [ExerciseSet(10, 12), ExerciseSet(10, 12)]),
        _sample('e14', [ExerciseSet(12), ExerciseSet(10)]),
      ],
    ),
    Workout(
      id: 'w2',
      title: 'Evening run',
      date: dateDaysAgo(1),
      createdAt: order(1),
      startMinutes: 18 * 60 + 30,
      minutes: 30,
      type: WorkoutType.timed,
    ),
    Workout(
      id: 'w3',
      title: 'Leg day',
      date: dateDaysAgo(2),
      createdAt: order(2),
      startMinutes: 17 * 60,
      minutes: 60,
      exercises: [
        _sample('e7', [
          ExerciseSet(8, 60),
          ExerciseSet(8, 60),
          ExerciseSet(6, 65),
          ExerciseSet(6, 65, false),
        ]),
        _sample('e8', [ExerciseSet(12, 10), ExerciseSet(12, 10)]),
        _sample('e10', [ExerciseSet(20), ExerciseSet(20)]),
      ],
    ),
    Workout(
      id: 'w4',
      title: 'Pull day',
      date: dateDaysAgo(4),
      createdAt: order(3),
      startMinutes: 17 * 60 + 45,
      minutes: 48,
      exercises: [
        _sample('e4', [ExerciseSet(6), ExerciseSet(6), ExerciseSet(5)]),
        _sample('e5', [ExerciseSet(10, 40), ExerciseSet(10, 40)]),
        _sample('e13', [ExerciseSet(12, 10), ExerciseSet(10, 10)]),
      ],
    ),
    Workout(
      id: 'w5',
      title: 'Core and cardio',
      date: dateDaysAgo(6),
      createdAt: order(4),
      startMinutes: 8 * 60,
      minutes: 25,
      exercises: [
        _sample('e15', [ExerciseSet(60), ExerciseSet(45)]),
        _sample('e16', [ExerciseSet(20), ExerciseSet(20)]),
        _sample('e20', [ExerciseSet(10), ExerciseSet(10)]),
      ],
    ),
    Workout(
      id: 'w6',
      title: 'Cycling',
      date: dateDaysAgo(8),
      createdAt: order(5),
      startMinutes: 16 * 60,
      minutes: 45,
      type: WorkoutType.timed,
    ),
    Workout(
      id: 'w7',
      title: 'Full body',
      date: dateDaysAgo(9),
      createdAt: order(6),
      startMinutes: 18 * 60,
      minutes: 55,
      exercises: [
        _sample('e9', [ExerciseSet(5, 80), ExerciseSet(5, 80)]),
        _sample('e2', [ExerciseSet(15), ExerciseSet(12)]),
        _sample('e17', [ExerciseSet(15, 16), ExerciseSet(15, 16)]),
      ],
    ),
    Workout(
      id: 'w8',
      title: 'Upper body',
      date: dateDaysAgo(12),
      createdAt: order(7),
      startMinutes: 7 * 60,
      minutes: 40,
      exercises: [
        _sample('e6', [ExerciseSet(12, 35), ExerciseSet(10, 40)]),
        _sample('e12', [ExerciseSet(15, 6), ExerciseSet(12, 6)]),
      ],
    ),
    Workout(
      id: 'w9',
      title: 'Morning walk',
      date: dateDaysAgo(15),
      createdAt: order(8),
      startMinutes: 6 * 60 + 30,
      minutes: 35,
      type: WorkoutType.timed,
    ),
    Workout(
      id: 'w10',
      title: 'Leg day',
      date: dateDaysAgo(19),
      createdAt: order(9),
      startMinutes: 17 * 60,
      minutes: 50,
      exercises: [
        _sample('e7', [ExerciseSet(8, 55), ExerciseSet(8, 55)]),
        _sample('e9', [ExerciseSet(5, 75)]),
      ],
    ),
  ];
}

// ==================================================================== habits

/// Built when called. Every sample habit started 28 days before seeding.
List<Habit> get sampleHabits {
  final since = dateDaysAgo(28);
  return [
    Habit(
      id: 'h1',
      since: since,
      name: 'Drink water with every meal',
      weekdays: {1, 2, 3, 4, 5, 6, 7},
    ),
    Habit(
      id: 'h2',
      since: since,
      name: 'Stretch for 10 minutes',
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      reminderMinutes: 7 * 60 + 30,
    ),
    Habit(
      id: 'h3',
      since: since,
      name: 'Walk outside',
      weekdays: {1, 2, 3, 4, 5},
    ),
    Habit(
      id: 'h4',
      since: since,
      name: 'Strength session',
      weekdays: {1, 3, 5},
      reminderMinutes: 18 * 60,
    ),
    Habit(
      id: 'h5',
      since: since,
      name: 'Be in bed by 23:00',
      weekdays: {1, 2, 3, 4, 7},
      reminderMinutes: 22 * 60 + 30,
    ),
    Habit(id: 'h6', since: since, name: 'Read 10 pages', weekdays: {6, 7}),
  ];
}

/// Ticks already made, written as "habitId@daysAgo".
const sampleCompletions = <String>{
  'h1@0',
  'h3@0',
  'h6@0',
  'h1@1',
  'h2@1',
  'h3@1',
  'h4@1',
  'h6@1',
  'h1@2',
  'h2@2',
  'h3@2',
  'h5@2',
  'h6@2',
  'h1@3',
  'h2@3',
  'h4@3',
  'h5@3',
  'h6@3',
  'h1@4',
  'h2@4',
  'h3@4',
  'h6@4',
  'h1@5',
  'h2@5',
  'h3@5',
  'h4@5',
  'h5@5',
  'h6@5',
  'h1@6',
  'h2@6',
  'h3@6',
  'h6@6',
};
