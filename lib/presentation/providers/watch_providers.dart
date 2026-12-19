import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/vitals_repository.dart';
import '../../domain/services/watch_service.dart';

final watchServiceProvider = Provider<WatchService>(
  (ref) => getIt<WatchService>(),
);

/// The connection to the watch: the state now, then every change.
final watchStatusProvider = StreamProvider<WatchStatus>((ref) async* {
  final watch = ref.watch(watchServiceProvider);
  yield watch.status;
  yield* watch.statusChanges();
});

final vitalsRepositoryProvider = Provider<VitalsRepository>(
  (ref) => getIt<VitalsRepository>(),
);

/// Every reading from the watch, newest first.
final vitalsProvider = StreamProvider<List<Vital>>(
  (ref) => ref.watch(vitalsRepositoryProvider).watchAll(),
);

/// The newest reading of one kind, or null before the first one.
final latestVitalProvider = Provider.family<Vital?, VitalKind>(
  (ref, kind) => ref
      .watch(vitalsProvider)
      .valueOrNull
      ?.where((v) => v.kind == kind)
      .firstOrNull,
);

class WatchTask {
  const WatchTask({this.measuring, this.error});

  /// What the watch is measuring right now, or null.
  final VitalKind? measuring;

  /// Why the last action failed, or null.
  final WatchException? error;
}

/// Connects and measures for the watch screen. It outlives the screen, so
/// a reading is still saved if the user leaves while the watch measures.
class WatchTaskNotifier extends Notifier<WatchTask> {
  @override
  WatchTask build() => const WatchTask();

  WatchService get _watch => ref.read(watchServiceProvider);

  Future<void> connect() => _run(_watch.connect);

  Future<void> disconnect() => _run(_watch.disconnect);

  /// Bluetooth on, then straight on to connecting.
  Future<void> turnOnBluetooth() => _run(() async {
    await _watch.turnOnBluetooth();
    if (_watch.status.link != WatchLink.bluetoothOff) await _watch.connect();
  });

  /// Measures and saves the reading. One measurement at a time.
  Future<void> measure(VitalKind kind) async {
    if (state.measuring != null) return;
    await _run(measuring: kind, () async {
      final Vital vital;
      if (kind == VitalKind.heartRate) {
        final bpm = await _watch.measureHeartRate();
        vital = Vital.heartRate(DateTime.now(), bpm);
      } else {
        final bp = await _watch.measureBloodPressure();
        vital = Vital.bloodPressure(DateTime.now(), bp.systolic, bp.diastolic);
      }
      await ref.read(vitalsRepositoryProvider).add(vital);
    });
  }

  Future<void> _run(
    Future<void> Function() action, {
    VitalKind? measuring,
  }) async {
    state = WatchTask(measuring: measuring); // clears the last error
    try {
      await action();
      state = const WatchTask();
    } on WatchException catch (e) {
      state = WatchTask(error: e);
    } catch (e) {
      state = WatchTask(error: WatchException('Something went wrong: $e'));
    }
  }
}

final watchTaskProvider = NotifierProvider<WatchTaskNotifier, WatchTask>(
  WatchTaskNotifier.new,
);
