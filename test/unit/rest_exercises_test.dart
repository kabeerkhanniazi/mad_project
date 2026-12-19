import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/data/repositories/rest_exercises_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/exercises_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// One record shaped like GET /api/v2/exerciseinfo/ (checked against the
/// live wger server on 7 Dec 2026), trimmed to the fields the app reads.
Map<String, dynamic> record(int id, String name, {int language = 2}) => {
  'id': id,
  'category': {'id': 10, 'name': 'Abs'},
  'muscles': [
    {'id': 11, 'name': 'Biceps femoris', 'name_en': 'Hamstrings'},
  ],
  'muscles_secondary': [
    {'id': 6, 'name': 'Rectus abdominis', 'name_en': ''},
  ],
  'equipment': [
    {'id': 10, 'name': 'Kettlebell'},
    {'id': 7, 'name': 'none (bodyweight exercise)'},
  ],
  'license': {'short_name': 'CC-BY-SA 4'},
  'license_author': 'deusinvictus',
  'images': [
    {'image': 'https://wger.de/media/a.webp', 'is_main': false},
    {'image': 'https://wger.de/media/main.webp', 'is_main': true},
  ],
  'translations': [
    {'language': 7, 'name': 'Ignored', 'description': ''},
    {
      'language': language,
      'name': name,
      'description':
          '<ol>\n<li>Stand tall.</li>\n<li>Swing &amp; breathe.</li>\n</ol>\n',
    },
  ],
};

RestExercisesRepository repoFor(MockClientHandler handler) =>
    RestExercisesRepository(MockClient(handler));

void main() {
  test('200: parses English records, sorted by name', () async {
    final repo = repoFor((req) async {
      expect(req.url.path, '/api/v2/exerciseinfo/');
      expect(req.url.queryParameters['language'], '2');
      return http.Response(
        jsonEncode({
          'count': 3,
          'results': [
            record(9, 'Kettlebell swing'),
            record(10, 'Nur Deutsch', language: 1),
            record(11, 'Crunch'),
          ],
        }),
        200,
      );
    });
    final list = await repo.fetchAll();
    expect(list.map((e) => e.name), ['Crunch', 'Kettlebell swing']);
    final swing = list.last;
    expect(swing.id, '9');
    expect(swing.category, 'Abs');
    expect(swing.equipment, ['Kettlebell', 'Bodyweight']);
    expect(swing.muscles, ['Hamstrings', 'Rectus abdominis']);
    expect(swing.description, '• Stand tall.\n• Swing & breathe.');
    expect(swing.imageUrl, 'https://wger.de/media/main.webp');
    expect(swing.source, contains('wger.de/exercise/9'));
  });

  test('500: the screen gets "Server said 500"', () async {
    final repo = repoFor((_) async => http.Response('oops', 500));
    expect(
      repo.fetchAll(),
      throwsA(
        isA<ApiException>().having((e) => '$e', 'text', 'Server said 500'),
      ),
    );
  });

  test('No network: the screen gets "No connection"', () async {
    final repo = repoFor((_) async => throw http.ClientException('offline'));
    expect(
      repo.fetchAll(),
      throwsA(isA<ApiException>().having((e) => '$e', 'text', 'No connection')),
    );
  });

  test('Broken JSON: the screen gets "Bad data from the server"', () async {
    final repo = repoFor((_) async => http.Response('{not json', 200));
    expect(
      repo.fetchAll(),
      throwsA(
        isA<ApiException>().having(
          (e) => '$e',
          'text',
          'Bad data from the server',
        ),
      ),
    );
  });

  test(
    'Detail by id: 200 parses, 404 and non-numeric ids are "not found"',
    () async {
      final repo = repoFor((req) async {
        if (req.url.path == '/api/v2/exerciseinfo/9/') {
          return http.Response(jsonEncode(record(9, 'Kettlebell swing')), 200);
        }
        return http.Response('{"detail":"Not found."}', 404);
      });
      expect((await repo.fetchById('9'))?.name, 'Kettlebell swing');
      expect(await repo.fetchById('12345'), isNull);
      expect(await repo.fetchById('e4'), isNull); // never asks the server
    },
  );
}
