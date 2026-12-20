import 'dart:async';

import 'package:fitness_habit_tracker/data/datasources/watch/moyoung_client.dart';
import 'package:fitness_habit_tracker/data/datasources/watch/moyoung_protocol.dart';
import 'package:fitness_habit_tracker/domain/services/watch_service.dart';
import 'package:flutter_test/flutter_test.dart';

// Replies recorded from the Zero Luna on 20 Dec 2026.
const hr68 = [0xFE, 0xEA, 0x20, 0x06, 0x6D, 0x44];
const hrNotWorn = [0xFE, 0xEA, 0x20, 0x06, 0x6D, 0xFF];
const hrStillMeasuring = [0xFE, 0xEA, 0x20, 0x06, 0x6D, 0x00];
const bp117over77 = [0xFE, 0xEA, 0x20, 0x08, 0x69, 0x00, 0x75, 0x4D];

/// A pretend Luna. [sent] keeps what the app wrote to FEE2; a start command
/// is answered on FEE3 with [replies] for that command, if there is one.
class FakeLuna {
  FakeLuna([this.replies = const {}]);
  final Map<int, List<int>> replies;
  final fee3 = StreamController<List<int>>.broadcast();
  final standard = StreamController<List<int>>.broadcast();
  final sent = <List<int>>[];
  bool broken = false;

  late final client = MoyoungClient(
    dataIn: fee3.stream,
    standardHeartRate: standard.stream,
    write: (packet) async {
      if (broken) throw StateError('disconnected');
      sent.add(packet);
      final reply = replies[packet[4]];
      final isStart = packet[5] == 0;
      if (isStart && reply != null) scheduleMicrotask(() => fee3.add(reply));
    },
    timeout: const Duration(milliseconds: 200),
    again: const Duration(milliseconds: 10),
  );
}

Matcher watchError(String text) =>
    throwsA(isA<WatchException>().having((e) => e.message, 'message', text));

void main() {
  test('Heart rate: start, the reply 68 bpm, then stop', () async {
    final luna = FakeLuna({Moyoung.heartRate: hr68});
    expect(await luna.client.measureHeartRate(), 68);
    expect(luna.sent, [
      Moyoung.start(Moyoung.heartRate),
      Moyoung.stop(Moyoung.heartRate),
    ]);
  });

  test('Blood pressure: the reply 00 75 4D is 117/77', () async {
    final luna = FakeLuna({Moyoung.bloodPressure: bp117over77});
    expect(await luna.client.measureBloodPressure(), (
      systolic: 117,
      diastolic: 77,
    ));
    expect(luna.sent.last, Moyoung.stop(Moyoung.bloodPressure));
  });

  test('FF means not on a wrist: the user is told, the watch stopped', () {
    final luna = FakeLuna({Moyoung.heartRate: hrNotWorn});
    expect(luna.client.measureHeartRate(), watchError(notWornMessage));
  });

  test('Zeros mean "still measuring": the app keeps waiting', () async {
    final luna = FakeLuna();
    final reading = luna.client.measureHeartRate();
    await pumpEventQueue();
    luna.fee3.add(hrStillMeasuring);
    luna.fee3.add([0xFE, 0xEA, 0x20, 0x06, 0x69, 0x50]); // another command
    luna.fee3.add(hr68);
    expect(await reading, 68);
  });

  test('No reply in time, or no watch: a message instead of a hang', () async {
    final silent = FakeLuna();
    await expectLater(
      silent.client.measureHeartRate(),
      watchError(noAnswerMessage),
    );
    expect(silent.sent.last, Moyoung.stop(Moyoung.heartRate));

    final gone = FakeLuna()..broken = true;
    await expectLater(gone.client.measureHeartRate(), watchError(lostMessage));
  });

  test('Closing the client while it waits ends the measurement', () async {
    final luna = FakeLuna();
    final reading = luna.client.measureHeartRate();
    await pumpEventQueue();
    await luna.client.close();
    await expectLater(reading, watchError(lostMessage));
  });

  test('Live heart rate: measures again after each reply, and 2A37 counts '
      'too', () async {
    final luna = FakeLuna({Moyoung.heartRate: hr68});
    final readings = <int>[];
    final sub = luna.client.liveHeartRate().listen(readings.add);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    luna.standard.add([0x06, 0x41]); // what the Luna streams: 65 bpm
    luna.standard.add([0x06, 0x00]); // no contact yet: skipped
    await pumpEventQueue();
    await sub.cancel();

    expect(readings.where((r) => r == 68).length, greaterThanOrEqualTo(2));
    expect(readings, contains(65));
    expect(readings, isNot(contains(0)));
    final starts = luna.sent.where((p) => p[5] == 0).length;
    expect(starts, greaterThanOrEqualTo(2)); // asked again after each reply
    expect(luna.sent.last, Moyoung.stop(Moyoung.heartRate));
  });
}
