import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';
import '../../domain/repositories/activities_repository.dart';
import '../datasources/local/app_database.dart';

class DriftActivitiesRepository implements ActivitiesRepository {
  DriftActivitiesRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Activity>> watchAll() =>
      (_db.select(_db.activityRows)
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
          .watch()
          .map((rows) => [for (final r in rows) _toActivity(r)]);

  @override
  Future<void> save(Activity a) => _db
      .into(_db.activityRows)
      .insertOnConflictUpdate(
        ActivityRowsCompanion.insert(
          id: a.id,
          type: a.type,
          title: a.title,
          startedAt: a.startedAt,
          movingSeconds: a.movingSeconds,
          distanceMeters: a.distanceMeters,
          route: a.route,
          createdAt: a.createdAt,
          averageHeartRate: Value(a.averageHeartRate),
          maxHeartRate: Value(a.maxHeartRate),
        ),
      );

  @override
  Future<void> remove(String id) =>
      (_db.delete(_db.activityRows)..where((t) => t.id.equals(id))).go();

  static Activity _toActivity(ActivityRow r) => Activity(
    id: r.id,
    type: r.type,
    title: r.title,
    startedAt: r.startedAt,
    movingSeconds: r.movingSeconds,
    distanceMeters: r.distanceMeters,
    route: r.route,
    createdAt: r.createdAt,
    averageHeartRate: r.averageHeartRate,
    maxHeartRate: r.maxHeartRate,
  );
}
