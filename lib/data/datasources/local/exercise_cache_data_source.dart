/// The offline copy of the wger catalogue, kept in Drift.
library;

import 'dart:convert';

import '../../models/wger_models.dart';
import 'app_database.dart';

/// What the phone saved last time, and when.
typedef SavedExercises = ({List<WgerExerciseInfo> items, DateTime savedAt});

class ExerciseCacheDataSource {
  ExerciseCacheDataSource(this._db);
  final AppDatabase _db;

  /// Replaces the saved catalogue with [items], in one transaction.
  Future<void> replaceAll(List<WgerExerciseInfo> items, DateTime savedAt) =>
      _db.transaction(() async {
        await _db.delete(_db.cachedExerciseRows).go();
        await _db.batch(
          (b) => b.insertAll(_db.cachedExerciseRows, [
            for (final e in items) _row(e, savedAt),
          ]),
        );
      });

  /// Saves or refreshes one record (opened on the detail screen).
  Future<void> put(WgerExerciseInfo item, DateTime savedAt) => _db
      .into(_db.cachedExerciseRows)
      .insertOnConflictUpdate(_row(item, savedAt));

  /// The saved catalogue, or null when nothing has been saved yet.
  Future<SavedExercises?> readAll() async {
    final rows = await _db.select(_db.cachedExerciseRows).get();
    if (rows.isEmpty) return null;
    final oldest = rows
        .map((r) => r.savedAt)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    return (items: [for (final r in rows) ?_parse(r.json)], savedAt: oldest);
  }

  /// One saved record, or null when it was never saved.
  Future<WgerExerciseInfo?> readOne(String id) async {
    final row = await (_db.select(
      _db.cachedExerciseRows,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _parse(row.json);
  }

  static CachedExerciseRowsCompanion _row(WgerExerciseInfo e, DateTime at) =>
      CachedExerciseRowsCompanion.insert(
        id: '${e.id}',
        json: jsonEncode(e.toJson()),
        savedAt: at,
      );

  /// A row an older app version wrote in another shape is skipped.
  static WgerExerciseInfo? _parse(String json) {
    try {
      return WgerExerciseInfo.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
