import 'dart:convert';

import 'package:fitness_habit_tracker/data/datasources/remote/wger_remote_data_source.dart';
import 'package:fitness_habit_tracker/data/models/wger_mapper.dart';
import 'package:fitness_habit_tracker/data/models/wger_models.dart';
import 'package:fitness_habit_tracker/domain/repositories/exercises_repository.dart';
import 'package:flutter_test/flutter_test.dart';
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

WgerRemoteDataSource remoteFor(MockClientHandler handler) =>
    WgerRemoteDataSource(MockClient(handler));

Matcher apiError(String text) =>
    throwsA(isA<ApiException>().having((e) => '$e', 'text', text));

void main() {
  test('200: Freezed parses the page; the mapper skips non-English', () async {
    final remote = remoteFor((req) async {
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
    final records = await remote.fetchAll();
    expect(records.map((r) => r.id), [9, 10, 11]);
    final list = [for (final r in records) ?r.toEntity()];
    expect(list.map((e) => e.name), ['Kettlebell swing', 'Crunch']);
    final swing = list.first;
    expect(swing.id, '9');
    expect(swing.category, 'Abs');
    expect(swing.equipment, ['Kettlebell', 'Bodyweight']);
    expect(swing.muscles, ['Hamstrings', 'Rectus abdominis']);
    expect(swing.description, '• Stand tall.\n• Swing & breathe.');
    expect(swing.imageUrl, 'https://wger.de/media/main.webp');
    expect(swing.source, contains('wger.de/exercise/9'));
  });

  test('A Freezed record survives a JSON round trip unchanged', () {
    final parsed = WgerExerciseInfo.fromJson(record(9, 'Kettlebell swing'));
    final again = WgerExerciseInfo.fromJson(
      jsonDecode(jsonEncode(parsed.toJson())) as Map<String, dynamic>,
    );
    expect(again, parsed); // Freezed gives value equality
  });

  test('500: the screen gets "Server said 500"', () {
    final remote = remoteFor((_) async => http.Response('oops', 500));
    expect(remote.fetchAll(), apiError('Server said 500'));
  });

  test('No network: the screen gets "No connection"', () {
    final remote = remoteFor((_) async => throw http.ClientException('off'));
    expect(remote.fetchAll(), apiError('No connection'));
  });

  test('Broken JSON or a missing field: "Bad data from the server"', () {
    final broken = remoteFor((_) async => http.Response('{not json', 200));
    expect(broken.fetchAll(), apiError('Bad data from the server'));
    final noId = remoteFor(
      (_) async => http.Response(
        jsonEncode({
          'results': [
            {
              'category': {'name': 'Abs'},
            },
          ],
        }),
        200,
      ),
    );
    expect(noId.fetchAll(), apiError('Bad data from the server'));
  });

  test('Detail by id: 200 parses, 404 is "not found"', () async {
    final remote = remoteFor((req) async {
      if (req.url.path == '/api/v2/exerciseinfo/9/') {
        return http.Response(jsonEncode(record(9, 'Kettlebell swing')), 200);
      }
      return http.Response('{"detail":"Not found."}', 404);
    });
    expect((await remote.fetchById(9))?.toEntity()?.name, 'Kettlebell swing');
    expect(await remote.fetchById(12345), isNull);
  });
}
