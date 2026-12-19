import 'dart:convert';

import 'package:fitness_habit_tracker/data/datasources/local/app_database.dart';
import 'package:fitness_habit_tracker/data/datasources/local/exercise_cache_data_source.dart';
import 'package:fitness_habit_tracker/data/datasources/remote/wger_remote_data_source.dart';
import 'package:fitness_habit_tracker/data/repositories/exercise_repository_impl.dart';
import 'package:fitness_habit_tracker/domain/repositories/exercises_repository.dart';
import 'package:fitness_habit_tracker/domain/usecases/get_exercise_catalogue.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support.dart';
import 'wger_remote_data_source_test.dart' show record;

/// A switch for the fake network: on answers like wger, off fails.
class Network {
  bool online = true;
  late final client = MockClient((req) async {
    if (!online) throw http.ClientException('offline');
    if (req.url.path.endsWith('/exerciseinfo/9/')) {
      return http.Response(jsonEncode(record(9, 'Kettlebell swing')), 200);
    }
    return http.Response(
      jsonEncode({
        'results': [record(9, 'Kettlebell swing'), record(11, 'Crunch')],
      }),
      200,
    );
  });
}

void main() {
  late AppDatabase db;
  late Network net;
  late ExerciseRepositoryImpl repo;
  final saved = DateTime(2026, 12, 19, 21, 30);

  setUp(() {
    db = memoryDb();
    net = Network();
    repo = ExerciseRepositoryImpl(
      WgerRemoteDataSource(net.client),
      ExerciseCacheDataSource(db),
      now: () => saved,
    );
  });
  tearDown(() => db.close());

  test('Online: the server answers and the list is saved', () async {
    final catalogue = await repo.fetchAll();
    expect(catalogue.isOffline, isFalse);
    expect(catalogue.exercises.map((e) => e.name), [
      'Kettlebell swing',
      'Crunch',
    ]);
    expect(await db.select(db.cachedExerciseRows).get(), hasLength(2));
  });

  test('Offline: the saved copy comes back with its time', () async {
    await repo.fetchAll();
    net.online = false;
    final catalogue = await repo.fetchAll();
    expect(catalogue.isOffline, isTrue);
    expect(catalogue.savedAt, saved);
    expect(catalogue.offlineReason, 'No connection');
    expect(catalogue.exercises, hasLength(2));
  });

  test('Offline with nothing saved: the error reaches the screen', () {
    net.online = false;
    expect(
      repo.fetchAll(),
      throwsA(isA<ApiException>().having((e) => '$e', 'text', 'No connection')),
    );
  });

  test('Detail offline comes from the saved copy', () async {
    await repo.fetchAll();
    net.online = false;
    expect((await repo.fetchById('9'))?.name, 'Kettlebell swing');
    expect(repo.fetchById('11'), completion(isNotNull));
    expect(repo.fetchById('404'), throwsA(isA<ApiException>()));
    expect(await repo.fetchById('e4'), isNull); // never asks the server
  });

  test('The use case sorts the catalogue by name', () async {
    final catalogue = await GetExerciseCatalogue(repo)();
    expect(catalogue.exercises.map((e) => e.name), [
      'Crunch',
      'Kettlebell swing',
    ]);
  });
}
