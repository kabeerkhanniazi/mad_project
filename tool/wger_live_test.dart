// Talks to the REAL wger server, so it needs the internet.
// Run with: flutter test tool/wger_live_test.dart
// (The normal `flutter test` uses a fake catalogue and stays offline.)
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/data/datasources/remote/wger_remote_data_source.dart';
import 'package:fitness_habit_tracker/data/models/wger_mapper.dart';
import 'package:http/http.dart' as http;

void main() {
  test('wger returns a usable catalogue and detail', () async {
    final client = http.Client();
    addTearDown(client.close);
    final remote = WgerRemoteDataSource(client);
    final list = [for (final r in await remote.fetchAll()) ?r.toEntity()];
    expect(list.length, greaterThan(50));
    expect(
      list.every((e) => e.name.isNotEmpty && e.category.isNotEmpty),
      isTrue,
    );
    final first = list.first;
    final detail = await remote.fetchById(int.parse(first.id));
    expect(detail?.toEntity()?.name, first.name);
    // ignore: avoid_print
    print(
      'wger OK: ${list.length} exercises, first "${first.name}" '
      '(${first.category}), ${list.where((e) => e.imageUrl != null).length} with pictures',
    );
  }, timeout: const Timeout(Duration(seconds: 40)));
}
