import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/core/utils/format.dart';
import 'package:fitness_habit_tracker/data/sample_data.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';

void main() {
  test('Stored dates turn into days-ago values when read', () {
    final w = Workout(
      id: 'x',
      title: 'Yesterday run',
      date: dateDaysAgo(1),
      startMinutes: 8 * 60,
      minutes: 20,
      createdAt: DateTime.now(),
      type: WorkoutType.timed,
    );
    expect(w.daysAgo, 1);
    expect(w.description, startsWith('Yesterday'));

    final h = Habit(
      id: 'h',
      name: 'Walk',
      weekdays: const {1, 2, 3, 4, 5, 6, 7},
      since: dateDaysAgo(3),
    );
    expect(h.sinceDaysAgo, 3);
  });

  test('Samples list the newest record first and keep exercise names', () {
    final samples = sampleWorkouts;
    expect(samples.first.id, 'w1');
    for (var i = 1; i < samples.length; i++) {
      expect(samples[i].createdAt.isBefore(samples[i - 1].createdAt), isTrue);
    }
    expect(samples.first.exercises.first.name, 'Bench press');
  });
}
