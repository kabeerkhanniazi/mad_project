import 'package:fitness_habit_tracker/core/di/injection.dart';
import 'package:fitness_habit_tracker/data/datasources/local/app_database.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_habits_repository.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_settings_repository.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_workouts_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/exercises_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/habits_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/settings_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/workouts_repository.dart';
import 'package:fitness_habit_tracker/data/datasources/watch/luna_watch_service.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_vitals_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/vitals_repository.dart';
import 'package:fitness_habit_tracker/domain/services/watch_service.dart';
import 'package:fitness_habit_tracker/data/datasources/device/local_notification_service.dart';
import 'package:fitness_habit_tracker/domain/services/notification_service.dart';
import 'package:fitness_habit_tracker/data/datasources/device/camera_pulse_sensor.dart';
import 'package:fitness_habit_tracker/data/datasources/device/pedometer_step_counter.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_steps_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/steps_repository.dart';
import 'package:fitness_habit_tracker/domain/services/pulse_sensor.dart';
import 'package:fitness_habit_tracker/domain/services/step_counter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  test('get_it gives each contract its Drift implementation', () async {
    final db = memoryDb();
    addTearDown(db.close);
    await configureDependencies(
      database: db,
      exercisesRepository: FakeExercisesRepository(),
    );

    expect(identical(getIt<AppDatabase>(), db), isTrue);
    expect(getIt<WorkoutsRepository>(), isA<DriftWorkoutsRepository>());
    expect(getIt<HabitsRepository>(), isA<DriftHabitsRepository>());
    expect(getIt<SettingsRepository>(), isA<DriftSettingsRepository>());
    expect(getIt<ExercisesRepository>(), isA<FakeExercisesRepository>());
    expect(getIt<VitalsRepository>(), isA<DriftVitalsRepository>());
    // The real watch: making it touches no Bluetooth until connect().
    expect(getIt<WatchService>(), isA<LunaWatchService>());
    expect(getIt<WatchService>().status.link, WatchLink.disconnected);
    expect(getIt<NotificationService>(), isA<LocalNotificationService>());
    expect(getIt<StepCounter>(), isA<PedometerStepCounter>());
    expect(getIt<StepsRepository>(), isA<DriftStepsRepository>());
    expect(getIt<PulseSensor>(), isA<CameraPulseSensor>());
    // Lazy singletons: every screen shares one repository.
    expect(
      identical(getIt<WorkoutsRepository>(), getIt<WorkoutsRepository>()),
      isTrue,
    );
  });

  test('configuring again replaces the old registrations', () async {
    final first = memoryDb(), second = memoryDb();
    addTearDown(first.close);
    addTearDown(second.close);
    await configureDependencies(database: first);
    await configureDependencies(database: second);
    expect(identical(getIt<AppDatabase>(), second), isTrue);
  });
}
