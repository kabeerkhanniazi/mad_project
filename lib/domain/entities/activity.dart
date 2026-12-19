/// A run, walk or ride recorded with the phone's GPS.
library;

import 'dart:math' as math;

import '../../core/utils/format.dart';

enum ActivityType {
  run('Run'),
  walk('Walk'),
  ride('Ride');

  const ActivityType(this.label);
  final String label;

  /// Faster than this between two fixes (metres per second) is a GPS jump,
  /// not real movement: 32 km/h running, 14 km/h walking, 90 km/h riding.
  double get maxSpeed => switch (this) {
    run => 9,
    walk => 4,
    ride => 25,
  };
}

/// One GPS fix on a route.
class TrackPoint {
  const TrackPoint(this.lat, this.lng, this.time, {this.accuracy = 0});
  final double lat, lng;
  final DateTime time;

  /// Metres: the true position is within this radius most of the time.
  final double accuracy;
}

class Activity {
  const Activity({
    required this.id,
    required this.type,
    required this.title,
    required this.startedAt,
    required this.movingSeconds,
    required this.distanceMeters,
    required this.route,
    required this.createdAt,
    this.averageHeartRate,
    this.maxHeartRate,
  });

  final String id;
  final ActivityType type;
  final String title;
  final DateTime startedAt;

  /// Time spent recording, without the paused parts.
  final int movingSeconds;
  final double distanceMeters;
  final List<TrackPoint> route;
  final DateTime createdAt;
  final int? averageHeartRate, maxHeartRate;

  int get daysAgo => calendarDaysAgo(startedAt);
  int get minutes => (movingSeconds / 60).round();
  int? get paceSeconds => paceFor(distanceMeters, movingSeconds);
}

/// Great-circle distance in metres between two points (haversine).
double distanceBetween(double lat1, double lng1, double lat2, double lng2) {
  const earth = 6371000.0;
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earth * math.asin(math.sqrt(a));
}

/// Seconds per kilometre, or null for the first 10 metres.
int? paceFor(double meters, int seconds) =>
    meters < 10 || seconds <= 0 ? null : (seconds * 1000 / meters).round();

/// Whether a new fix may extend the route: it must be accurate to
/// [maxAccuracy] metres and not imply an impossible speed since [last].
bool acceptFix(
  TrackPoint? last,
  TrackPoint next,
  ActivityType type, {
  double maxAccuracy = 30,
}) {
  if (next.accuracy > maxAccuracy) return false;
  if (last == null) return true;
  final seconds = next.time.difference(last.time).inMilliseconds / 1000;
  if (seconds <= 0) return false;
  final meters = distanceBetween(last.lat, last.lng, next.lat, next.lng);
  return meters / seconds <= type.maxSpeed;
}

/// "Morning run", "Evening walk" and so on, from the start time.
String defaultActivityTitle(ActivityType type, DateTime start) {
  final part = switch (start.hour) {
    >= 5 && < 12 => 'Morning',
    >= 12 && < 17 => 'Afternoon',
    >= 17 && < 21 => 'Evening',
    _ => 'Night',
  };
  return '$part ${type.label.toLowerCase()}';
}
