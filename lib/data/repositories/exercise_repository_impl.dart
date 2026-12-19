/// The catalogue: wger first, then the copy saved on the phone.
library;

import '../../domain/entities/entities.dart';
import '../../domain/repositories/exercises_repository.dart';
import '../datasources/local/exercise_cache_data_source.dart';
import '../datasources/remote/wger_remote_data_source.dart';
import '../models/wger_mapper.dart';
import '../models/wger_models.dart';

class ExerciseRepositoryImpl implements ExercisesRepository {
  ExerciseRepositoryImpl(this._remote, this._cache, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final WgerRemoteDataSource _remote;
  final ExerciseCacheDataSource _cache;
  final DateTime Function() _now;

  @override
  Future<ExerciseCatalogue> fetchAll() async {
    try {
      final records = await _remote.fetchAll();
      await _saveQuietly(() => _cache.replaceAll(records, _now()));
      return ExerciseCatalogue(_entities(records));
    } on ApiException catch (e) {
      final saved = await _cache.readAll();
      if (saved == null || saved.items.isEmpty) rethrow;
      return ExerciseCatalogue(
        _entities(saved.items),
        savedAt: saved.savedAt,
        offlineReason: e.message,
      );
    }
  }

  @override
  Future<Exercise?> fetchById(String id) async {
    // Ids are numbers on wger; anything else cannot exist there.
    final number = int.tryParse(id);
    if (number == null) return null;
    try {
      final record = await _remote.fetchById(number);
      if (record != null) await _saveQuietly(() => _cache.put(record, _now()));
      return record?.toEntity();
    } on ApiException {
      final saved = await _cache.readOne(id);
      if (saved == null) rethrow;
      return saved.toEntity();
    }
  }

  static List<Exercise> _entities(List<WgerExerciseInfo> records) => [
    for (final r in records) ?r.toEntity(), // skips non-English records
  ];

  /// A full disk must not hide an answer the server already gave.
  static Future<void> _saveQuietly(Future<void> Function() save) async {
    try {
      await save();
    } on Exception {
      // The next successful request saves again.
    }
  }
}
