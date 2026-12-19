/// Path C (REST): the only code that knows HTTP and the wger API.
/// Docs: https://wger.de/api/v2/ (public, read-only, no key needed).
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/repositories/exercises_repository.dart';
import '../../domain/entities/entities.dart';

class RestExercisesRepository implements ExercisesRepository {
  RestExercisesRepository(this._client);
  final http.Client _client;

  // Set at run time, never typed into a committed file:
  // flutter run --dart-define=API_BASE=https://... --dart-define=API_KEY=abc
  static const _base = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://wger.de/api/v2',
  );
  static const _key = String.fromEnvironment('API_KEY');

  /// wger's id for English.
  static const _english = 2;

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    // wger reads keys as "Token <key>". The public catalogue needs none.
    if (_key.isNotEmpty) 'Authorization': 'Token $_key',
  };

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

  @override
  Future<List<Exercise>> fetchAll() => _guard(() async {
    final res = await _client.get(
      Uri.parse('$_base/exerciseinfo/?language=$_english&limit=100'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw ApiException('Server said ${res.statusCode}');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final list = [
      for (final j in body['results'] as List)
        ?_fromJson(j as Map<String, dynamic>), // skips non-English records
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  });

  @override
  Future<Exercise?> fetchById(String id) => _guard(() async {
    // Ids are numbers on wger; anything else cannot exist.
    if (int.tryParse(id) == null) return null;
    final res = await _client.get(
      Uri.parse('$_base/exerciseinfo/$id/'),
      headers: _headers,
    );
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) {
      throw ApiException('Server said ${res.statusCode}');
    }
    return _fromJson(
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>,
    );
  });

  /// One wger record -> our Exercise. Null when it has no English name.
  static Exercise? _fromJson(Map<String, dynamic> j) {
    final english = [
      for (final t in j['translations'] as List)
        if (t['language'] == _english) t as Map<String, dynamic>,
    ];
    if (english.isEmpty) return null;
    final name = (english.first['name'] as String).trim();
    if (name.isEmpty) return null;
    final images = j['images'] as List;
    final main = images.where((i) => i['is_main'] == true).firstOrNull;
    final image = (main ?? images.firstOrNull) as Map<String, dynamic>?;
    final id = '${j['id']}';
    final author = j['license_author'] as String?;
    final license = (j['license'] as Map?)?['short_name'] as String?;
    return Exercise(
      id: id,
      name: name,
      category: (j['category'] as Map)['name'] as String,
      equipment: [
        for (final e in j['equipment'] as List)
          _equipmentName(e['name'] as String),
      ],
      // Main muscles first, then secondary ones, each name once.
      muscles: <String>{
        for (final m in [
          ...j['muscles'] as List,
          ...j['muscles_secondary'] as List,
        ])
          _muscleName(m as Map<String, dynamic>),
      }.toList(),
      description: stripHtml(english.first['description'] as String? ?? ''),
      imageUrl: image?['image'] as String?,
      source: [
        'From the wger open exercise database (wger.de/exercise/$id).',
        if (license != null) 'Licence: $license.',
        if (author != null && author.isNotEmpty) 'Author: $author.',
      ].join(' '),
    );
  }

  static String _equipmentName(String raw) =>
      raw.startsWith('none') ? 'Bodyweight' : raw;

  static String _muscleName(Map<String, dynamic> m) {
    final en = m['name_en'] as String?;
    return en == null || en.isEmpty ? m['name'] as String : en;
  }
}

/// wger descriptions are HTML. Keeps the text, one list item per line.
String stripHtml(String html) => html
    .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '\n• ')
    .replaceAll(
      RegExp(r'</(p|li|ol|ul)>|<br\s*/?>', caseSensitive: false),
      '\n',
    )
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&')
    .replaceAll(RegExp(r'[ \t]+'), ' ')
    .replaceAll(RegExp(r'\n\s*\n+'), '\n')
    .trim();
