import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';
import '../../domain/repositories/vitals_repository.dart';
import '../datasources/local/app_database.dart';

class DriftVitalsRepository implements VitalsRepository {
  DriftVitalsRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Vital>> watchAll() =>
      (_db.select(_db.vitalRows)..orderBy([
            (t) => OrderingTerm.desc(t.measuredAt),
            (t) => OrderingTerm.desc(t.id), // same second: the later insert
          ]))
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                Vital(
                  kind: r.kind,
                  measuredAt: r.measuredAt,
                  value: r.value,
                  diastolic: r.diastolic,
                  source: r.source,
                ),
            ],
          );

  @override
  Future<void> add(Vital v) => _db
      .into(_db.vitalRows)
      .insert(
        VitalRowsCompanion.insert(
          kind: v.kind,
          measuredAt: v.measuredAt,
          value: v.value,
          diastolic: Value(v.diastolic),
          source: Value(v.source),
        ),
      );
}
