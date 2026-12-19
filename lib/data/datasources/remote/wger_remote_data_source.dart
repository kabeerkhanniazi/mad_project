/// Path C (REST): the only code that knows HTTP and the wger API.
/// Docs: https://wger.de/api/v2/ (public, read-only, no key needed).
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/repositories/exercises_repository.dart';
import '../../models/wger_mapper.dart';
import '../../models/wger_models.dart';

class WgerRemoteDataSource {
  WgerRemoteDataSource(this._client);
  final http.Client _client;

  // Set at run time, never typed into a committed file:
  // flutter run --dart-define=API_BASE=https://... --dart-define=API_KEY=abc
  static const _base = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://wger.de/api/v2',
  );
  static const _key = String.fromEnvironment('API_KEY');

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    // wger reads keys as "Token <key>". The public catalogue needs none.
    if (_key.isNotEmpty) 'Authorization': 'Token $_key',
  };

  /// Turns every failure into an [ApiException] with a sentence the
  /// screen can show.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw ApiException('Request timed out');
    } on http.ClientException {
      throw ApiException('No connection');
    } on FormatException {
      throw ApiException('Bad data from the server');
    } on TypeError {
      // A field had an unexpected type (the API changed its format).
      throw ApiException('Bad data from the server');
    }
  }

  /// The first 100 English exercises, in the server's order.
  Future<List<WgerExerciseInfo>> fetchAll() => _guard(() async {
    final res = await _client.get(
      Uri.parse('$_base/exerciseinfo/?language=$wgerEnglish&limit=100'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw ApiException('Server said ${res.statusCode}');
    }
    return WgerPage.fromJson(_decode(res)).results;
  });

  /// One exercise, or null when the server has no such id.
  Future<WgerExerciseInfo?> fetchById(int id) => _guard(() async {
    final res = await _client.get(
      Uri.parse('$_base/exerciseinfo/$id/'),
      headers: _headers,
    );
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) {
      throw ApiException('Server said ${res.statusCode}');
    }
    return WgerExerciseInfo.fromJson(_decode(res));
  });

  static Map<String, dynamic> _decode(http.Response res) =>
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
}
