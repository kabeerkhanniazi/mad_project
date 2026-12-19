import '../entities/entities.dart';

/// What the app may do with the phone's location right now.
enum LocationAccess {
  granted,

  /// Refused this time; the app may ask again.
  denied,

  /// Refused with "don't ask again": only Settings can change it.
  deniedForever,

  /// Location is switched off for the whole phone.
  serviceOff,
}

/// The phone's GPS, behind a contract so tests can feed fixes by hand.
abstract class LocationService {
  Future<LocationAccess> check();

  /// Shows the system permission dialog when Android still allows it.
  Future<LocationAccess> request();

  /// Fixes while recording. Keeps running with the screen off (Android
  /// shows a notification while it does).
  Stream<TrackPoint> track();

  /// Fixes while the Record screen waits for Start: for the GPS signal
  /// and the blue dot. Stops with the screen.
  Stream<TrackPoint> preview();

  /// The last fix any app got, to centre the map before recording.
  Future<TrackPoint?> lastKnown();

  Future<void> openAppSettings();

  Future<void> openLocationSettings();
}
