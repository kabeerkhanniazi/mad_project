/// The phone's GPS through the geolocator plugin.
library;

import 'package:geolocator/geolocator.dart';

import '../../../domain/entities/entities.dart';
import '../../../domain/services/location_service.dart';

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationAccess> check() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    return _access(await Geolocator.checkPermission());
  }

  @override
  Future<LocationAccess> request() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return _access(permission);
  }

  @override
  Stream<TrackPoint> track() => Geolocator.getPositionStream(
    locationSettings: AndroidSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 3,
      intervalDuration: const Duration(seconds: 1),
      // A foreground service: recording goes on with the screen off.
      foregroundNotificationConfig: const ForegroundNotificationConfig(
        notificationTitle: 'Recording your activity',
        notificationText: 'Distance and time keep counting.',
        enableWakeLock: true,
        setOngoing: true,
      ),
    ),
  ).map(_point);

  @override
  Stream<TrackPoint> preview() => Geolocator.getPositionStream(
    locationSettings: AndroidSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 5,
      intervalDuration: const Duration(seconds: 2),
    ),
  ).map(_point);

  @override
  Future<TrackPoint?> lastKnown() async {
    final p = await Geolocator.getLastKnownPosition();
    return p == null ? null : _point(p);
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  static TrackPoint _point(Position p) =>
      TrackPoint(p.latitude, p.longitude, p.timestamp, accuracy: p.accuracy);

  static LocationAccess _access(LocationPermission p) => switch (p) {
    LocationPermission.always ||
    LocationPermission.whileInUse => LocationAccess.granted,
    LocationPermission.deniedForever => LocationAccess.deniedForever,
    _ => LocationAccess.denied,
  };
}
