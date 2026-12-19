import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/activities_repository.dart';
import '../../domain/services/location_service.dart';
import '../../domain/services/watch_service.dart';
import 'watch_providers.dart';

final activitiesRepositoryProvider = Provider<ActivitiesRepository>(
  (ref) => getIt<ActivitiesRepository>(),
);

/// Every recorded activity, newest first.
final activitiesProvider = StreamProvider<List<Activity>>(
  (ref) => ref.watch(activitiesRepositoryProvider).watchAll(),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => getIt<LocationService>(),
);

/// Map tiles come from OpenStreetMap; tests switch them off (no network).
final mapTilesProvider = Provider<bool>((ref) => true);

enum RecordingPhase { idle, recording, paused }

class RecordingState {
  const RecordingState({
    this.phase = RecordingPhase.idle,
    this.type = ActivityType.run,
    this.route = const [],
    this.distanceMeters = 0,
    this.elapsed = Duration.zero,
    this.startedAt,
    this.lastFix,
    this.heartRate,
  });

  final RecordingPhase phase;
  final ActivityType type;

  /// Accepted fixes only: inaccurate fixes and GPS jumps are left out.
  final List<TrackPoint> route;
  final double distanceMeters;

  /// Recording time without the pauses.
  final Duration elapsed;
  final DateTime? startedAt;

  /// The newest fix, accepted or not: the blue dot and the GPS signal.
  final TrackPoint? lastFix;

  /// The newest reading from the watch, or null without a watch.
  final int? heartRate;

  int? get paceSeconds => paceFor(distanceMeters, elapsed.inSeconds);

  RecordingState copyWith({
    RecordingPhase? phase,
    ActivityType? type,
    List<TrackPoint>? route,
    double? distanceMeters,
    Duration? elapsed,
    TrackPoint? lastFix,
    int? heartRate,
    bool noHeartRate = false,
  }) => RecordingState(
    phase: phase ?? this.phase,
    type: type ?? this.type,
    route: route ?? this.route,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    elapsed: elapsed ?? this.elapsed,
    startedAt: startedAt,
    lastFix: lastFix ?? this.lastFix,
    heartRate: noHeartRate ? null : heartRate ?? this.heartRate,
  );
}

/// Records one activity: Start, Pause, Resume, then Save or Discard.
/// It lives as long as the app, so recording goes on on other screens.
class RecordingNotifier extends Notifier<RecordingState> {
  StreamSubscription<TrackPoint>? _fixes;
  Timer? _ticker;
  final Stopwatch _watch = clock.stopwatch();

  /// After a pause, the next fix starts a new piece of the route: the
  /// distance walked while paused does not count.
  bool _newSegment = false;

  /// Live heart rate from the watch, while it is connected.
  StreamSubscription<int>? _heart;
  StreamSubscription<WatchStatus>? _watchLink;
  int _heartSum = 0, _heartCount = 0, _heartMax = 0;

  @override
  RecordingState build() {
    ref.onDispose(_stop);
    return const RecordingState();
  }

  void chooseType(ActivityType type) {
    if (state.phase == RecordingPhase.idle) {
      state = state.copyWith(type: type);
    }
  }

  void start() {
    if (state.phase != RecordingPhase.idle) return;
    _watch
      ..reset()
      ..start();
    _newSegment = false;
    state = RecordingState(
      phase: RecordingPhase.recording,
      type: state.type,
      startedAt: DateTime.now(),
      lastFix: state.lastFix,
    );
    _fixes = ref.read(locationServiceProvider).track().listen(_onFix);
    _heartSum = _heartCount = _heartMax = 0;
    final watch = ref.read(watchServiceProvider);
    _watchLink = watch.statusChanges().listen((s) => _followWatch(s.connected));
    _followWatch(watch.status.connected);
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => state = state.copyWith(elapsed: _watch.elapsed),
    );
  }

  void _onFix(TrackPoint fix) {
    if (state.phase != RecordingPhase.recording) {
      state = state.copyWith(lastFix: fix);
      return;
    }
    final last = state.route.isEmpty ? null : state.route.last;
    final restart = _newSegment;
    if (!restart && !acceptFix(last, fix, state.type)) {
      state = state.copyWith(lastFix: fix);
      return;
    }
    if (restart && fix.accuracy > 30) {
      state = state.copyWith(lastFix: fix);
      return;
    }
    _newSegment = false;
    final added = last == null || restart
        ? 0.0
        : distanceBetween(last.lat, last.lng, fix.lat, fix.lng);
    state = state.copyWith(
      route: [...state.route, fix],
      distanceMeters: state.distanceMeters + added,
      elapsed: _watch.elapsed,
      lastFix: fix,
    );
  }

  /// Heart rate comes while the watch is connected, and stops (showing
  /// "--") when it disconnects. It starts again if the watch comes back.
  void _followWatch(bool connected) {
    if (connected && _heart == null) {
      _heart = ref
          .read(watchServiceProvider)
          .liveHeartRate()
          .listen(_onHeartRate, onError: (Object _) {});
    } else if (!connected && _heart != null) {
      _heart?.cancel();
      _heart = null;
      state = state.copyWith(noHeartRate: true);
    }
  }

  /// Shown always; counted for the average and max only while recording.
  void _onHeartRate(int bpm) {
    if (state.phase == RecordingPhase.recording) {
      _heartSum += bpm;
      _heartCount++;
      _heartMax = math.max(_heartMax, bpm);
    }
    state = state.copyWith(heartRate: bpm);
  }

  void pause() {
    if (state.phase != RecordingPhase.recording) return;
    _watch.stop();
    state = state.copyWith(
      phase: RecordingPhase.paused,
      elapsed: _watch.elapsed,
    );
  }

  void resume() {
    if (state.phase != RecordingPhase.paused) return;
    _watch.start();
    _newSegment = true;
    state = state.copyWith(phase: RecordingPhase.recording);
  }

  /// Saves the recording and gets ready for the next one.
  Future<Activity> save(String title) async {
    _stop();
    final s = state;
    final now = DateTime.now();
    final activity = Activity(
      id: 'a${now.microsecondsSinceEpoch}',
      type: s.type,
      title: title.trim().isEmpty
          ? defaultActivityTitle(s.type, s.startedAt ?? now)
          : title.trim(),
      startedAt: s.startedAt ?? now,
      movingSeconds: _watch.elapsed.inSeconds,
      distanceMeters: s.distanceMeters,
      route: s.route,
      createdAt: now,
      averageHeartRate: _heartCount == 0
          ? null
          : (_heartSum / _heartCount).round(),
      maxHeartRate: _heartCount == 0 ? null : _heartMax,
    );
    await ref.read(activitiesRepositoryProvider).save(activity);
    state = RecordingState(type: s.type, lastFix: s.lastFix);
    return activity;
  }

  void discard() {
    _stop();
    state = RecordingState(type: state.type, lastFix: state.lastFix);
  }

  void _stop() {
    _fixes?.cancel();
    _fixes = null;
    _ticker?.cancel();
    _ticker = null;
    _heart?.cancel();
    _heart = null;
    _watchLink?.cancel();
    _watchLink = null;
    _watch.stop();
  }
}

final recordingProvider = NotifierProvider<RecordingNotifier, RecordingState>(
  RecordingNotifier.new,
);
