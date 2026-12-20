/// get_it is the one place that decides which class implements each
/// contract. Screens never build a repository themselves: Riverpod providers
/// ask get_it, so swapping Drift for Firestore is a change in this file.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../data/datasources/device/geolocator_location_service.dart';
import '../../data/datasources/device/local_notification_service.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/repositories/drift_activities_repository.dart';
import '../../data/repositories/drift_habits_repository.dart';
import '../../data/repositories/drift_settings_repository.dart';
import '../../data/repositories/drift_workouts_repository.dart';
import '../../data/datasources/local/exercise_cache_data_source.dart';
import '../../data/datasources/remote/wger_remote_data_source.dart';
import '../../data/datasources/watch/luna_watch_service.dart';
import '../../data/repositories/drift_vitals_repository.dart';
import '../../data/repositories/exercise_repository_impl.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/repositories/activities_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/exercises_repository.dart';
import '../../domain/repositories/habits_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/vitals_repository.dart';
import '../../domain/repositories/workouts_repository.dart';
import '../../domain/services/location_service.dart';
import '../../domain/services/notification_service.dart';
import '../../domain/services/watch_service.dart';

final getIt = GetIt.instance;

/// Registers everything once, in main(). Tests call it again with an
/// in-memory [database] and fakes, so no test touches the disk or network.
/// Objects passed in belong to the caller, so a reset does not close them.
Future<void> configureDependencies({
  AppDatabase? database,
  http.Client? httpClient,
  ExercisesRepository? exercisesRepository,
  AuthRepository? auth,
  LocationService? location,
  WatchService? watch,
  NotificationService? notifications,
}) async {
  await getIt.reset();
  getIt
    ..registerLazySingleton<AppDatabase>(
      () => database ?? AppDatabase(),
      dispose: database == null ? (db) => db.close() : null,
    )
    ..registerLazySingleton<http.Client>(
      () => httpClient ?? http.Client(),
      dispose: httpClient == null ? (c) => c.close() : null,
    )
    ..registerLazySingleton<WorkoutsRepository>(
      () => DriftWorkoutsRepository(getIt()),
    )
    ..registerLazySingleton<HabitsRepository>(
      () => DriftHabitsRepository(getIt()),
    )
    ..registerLazySingleton<ActivitiesRepository>(
      () => DriftActivitiesRepository(getIt()),
    )
    ..registerLazySingleton<LocationService>(
      () => location ?? GeolocatorLocationService(),
    )
    ..registerLazySingleton<VitalsRepository>(
      () => DriftVitalsRepository(getIt()),
    )
    // One watch connection for the whole app.
    ..registerLazySingleton<WatchService>(() => watch ?? LunaWatchService())
    ..registerLazySingleton<NotificationService>(
      () => notifications ?? LocalNotificationService(),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => DriftSettingsRepository(getIt()),
    )
    ..registerLazySingleton<WgerRemoteDataSource>(
      () => WgerRemoteDataSource(getIt()),
    )
    ..registerLazySingleton<ExerciseCacheDataSource>(
      () => ExerciseCacheDataSource(getIt()),
    )
    ..registerLazySingleton<ExercisesRepository>(
      () => exercisesRepository ?? ExerciseRepositoryImpl(getIt(), getIt()),
    )
    // Firebase is only touched when no fake is given (main() starts it).
    ..registerLazySingleton<AuthRepository>(
      () =>
          auth ??
          FirebaseAuthRepository(
            FirebaseAuth.instance,
            FirebaseFirestore.instance,
          ),
    );
}
