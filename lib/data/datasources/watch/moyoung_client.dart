/// Measurements over the MoYoung protocol, in plain Dart. It needs only the
/// watch's notifications and a way to write to it, so the tests drive it
/// with the packets recorded from the Luna instead of a real watch.
library;

import 'dart:async';

import '../../../domain/services/watch_service.dart';
import 'moyoung_protocol.dart';

const notWornMessage =
    'No reading. Put the watch on your wrist, keep still, then try again.';
const noAnswerMessage =
    'The watch did not answer. Keep it near the phone and try again.';
const lostMessage = 'Lost the watch. Connect it again.';

class MoyoungClient {
  MoyoungClient({
    required Stream<List<int>> dataIn,
    required this.write,
    Stream<List<int>>? standardHeartRate,
    this.timeout = const Duration(seconds: 70),
    this.again = const Duration(seconds: 2),
  }) : _standard = standardHeartRate {
    _in = dataIn.listen((fragment) {
      final packet = _assembler.add(fragment);
      if (packet != null) _packets.add(packet);
    });
  }

  /// Sends one packet to the watch (characteristic FEE2).
  final Future<void> Function(List<int> packet) write;

  /// How long one measurement may take before the app gives up.
  final Duration timeout;

  /// The pause between two readings of [liveHeartRate].
  final Duration again;

  final Stream<List<int>>? _standard;
  final _assembler = MoyoungAssembler();
  final _packets = StreamController<MoyoungPacket>.broadcast();
  late final StreamSubscription<List<int>> _in;

  Future<int> measureHeartRate() => _measure(Moyoung.heartRate, heartRateFrom);

  Future<BloodPressure> measureBloodPressure() =>
      _measure(Moyoung.bloodPressure, bloodPressureFrom);

  /// Starts [command], waits for the watch's one reply, then stops it.
  /// All zeros means "still measuring"; FF means it could not measure,
  /// which is what the Luna answers when it is not on a wrist.
  Future<T> _measure<T extends Object>(
    int command,
    T? Function(MoyoungPacket) read,
  ) async {
    // Listen before writing, so a quick reply is not missed.
    final reply = _packets.stream
        .where((p) => p.command == command && p.payload.any((b) => b != 0))
        .timeout(timeout)
        .first;
    try {
      await write(Moyoung.start(command));
    } catch (_) {
      reply.ignore();
      throw const WatchException(lostMessage);
    }
    try {
      final value = read(await reply);
      if (value == null) throw const WatchException(notWornMessage);
      return value;
    } on TimeoutException {
      throw const WatchException(noAnswerMessage);
    } on StateError {
      throw const WatchException(lostMessage); // closed while waiting
    } finally {
      try {
        await write(Moyoung.stop(command));
      } catch (_) {
        // The watch is gone; there is nothing left to stop.
      }
    }
  }

  /// Heart rate for as long as someone listens. After each reading the
  /// watch is asked to measure again (Gadgetbridge does the same), and
  /// values on the standard 2A37 characteristic come through as well.
  Stream<int> liveHeartRate() {
    late final StreamController<int> out;
    StreamSubscription<MoyoungPacket>? replies;
    StreamSubscription<List<int>>? standard;
    Timer? next;

    void measure() {
      // Ask again after [timeout] if this request gets no reply.
      next?.cancel();
      next = Timer(timeout, measure);
      write(Moyoung.start(Moyoung.heartRate)).catchError((Object _) {});
    }

    out = StreamController<int>(
      onListen: () {
        replies = _packets.stream
            .where(
              (p) =>
                  p.command == Moyoung.heartRate &&
                  p.payload.any((b) => b != 0),
            )
            .listen((p) {
              final bpm = heartRateFrom(p);
              if (bpm != null) out.add(bpm);
              next?.cancel();
              next = Timer(again, measure);
            });
        standard = _standard?.listen((value) {
          final bpm = standardHeartRate(value);
          if (bpm != null) out.add(bpm);
        });
        measure();
      },
      onCancel: () async {
        next?.cancel();
        await replies?.cancel();
        await standard?.cancel();
        try {
          await write(Moyoung.stop(Moyoung.heartRate));
        } catch (_) {
          // Disconnected already.
        }
      },
    );
    return out.stream;
  }

  Future<void> close() async {
    await _in.cancel();
    await _packets.close();
  }
}
