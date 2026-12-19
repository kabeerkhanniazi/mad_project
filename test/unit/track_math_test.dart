import 'package:fitness_habit_tracker/core/utils/format.dart';
import 'package:fitness_habit_tracker/data/repositories/drift_activities_repository.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/presentation/widgets/activity_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

final t0 = DateTime(2026, 12, 20, 7, 0);
TrackPoint at(double lat, double lng, int s, {double acc = 5}) =>
    TrackPoint(lat, lng, t0.add(Duration(seconds: s)), accuracy: acc);

void main() {
  test('Haversine: 0.001 degrees of latitude is about 111 metres', () {
    expect(
      distanceBetween(33.6844, 73.0479, 33.6854, 73.0479),
      closeTo(111.2, 0.5),
    );
    // Faisal Mosque to the Pakistan Monument, about 6.6 km in a line.
    expect(
      distanceBetween(33.7295, 73.0372, 33.6934, 73.0686) / 1000,
      closeTo(4.9, 0.2),
    );
  });

  test('Inaccurate fixes and impossible jumps are left out', () {
    final a = at(33.6844, 73.0479, 0);
    expect(acceptFix(null, a, ActivityType.run), isTrue);
    expect(
      acceptFix(null, at(33.6844, 73.0479, 0, acc: 45), ActivityType.run),
      isFalse,
    );
    // 111 m in 20 s is 5.6 m/s: a run, but too fast for a walk.
    final b = at(33.6854, 73.0479, 20);
    expect(acceptFix(a, b, ActivityType.run), isTrue);
    expect(acceptFix(a, b, ActivityType.walk), isFalse);
    expect(acceptFix(a, at(33.6854, 73.0479, 40), ActivityType.walk), isTrue);
    // 111 m in 2 s is 55 m/s: a GPS jump even on a bike.
    expect(acceptFix(a, at(33.6854, 73.0479, 2), ActivityType.ride), isFalse);
    expect(acceptFix(a, at(33.6854, 73.0479, 0), ActivityType.run), isFalse);
  });

  test('Pace, distance and time are shown like Strava', () {
    expect(paceFor(2140, 768), 359);
    expect(formatPace(359), '5:59');
    expect(formatPace(paceFor(5, 60)), '--'); // under 10 m
    expect(formatKm(2140), '2.14');
    expect(formatElapsed(const Duration(seconds: 768)), '12:48');
    expect(
      formatElapsed(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
    expect(defaultActivityTitle(ActivityType.run, t0), 'Morning run');
    expect(
      defaultActivityTitle(ActivityType.walk, DateTime(2026, 1, 1, 18)),
      'Evening walk',
    );
    expect(
      defaultActivityTitle(ActivityType.ride, DateTime(2026, 1, 1, 23)),
      'Night ride',
    );
  });

  test('The thumbnail keeps the route inside its box', () {
    final route = [
      at(33.68, 73.04, 0),
      at(33.69, 73.05, 60),
      at(33.70, 73.04, 120),
    ];
    final points = RouteThumbnailPainter.fit(route, const Size(300, 120), 16);
    for (final o in points) {
      expect(o.dx, inInclusiveRange(16, 284));
      expect(o.dy, inInclusiveRange(16, 104));
    }
    expect(points.first.dy, greaterThan(points.last.dy)); // north is up
  });

  test('Drift keeps an activity and its route', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final repo = DriftActivitiesRepository(db);
    final route = [at(33.6844, 73.0479, 0), at(33.6854, 73.0479, 40)];
    await repo.save(
      Activity(
        id: 'a1',
        type: ActivityType.walk,
        title: 'Campus walk',
        startedAt: t0,
        movingSeconds: 40,
        distanceMeters: 111,
        route: route,
        createdAt: t0,
      ),
    );
    final saved = (await repo.watchAll().first).single;
    expect(saved.title, 'Campus walk');
    expect(saved.type, ActivityType.walk);
    expect(saved.route.length, 2);
    expect(saved.route.last.time, route.last.time);
    expect(saved.route.last.lat, 33.6854);
    await repo.remove('a1');
    expect(await repo.watchAll().first, isEmpty);
  });
}
