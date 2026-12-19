import 'package:fitness_habit_tracker/data/datasources/watch/moyoung_protocol.dart';
import 'package:flutter_test/flutter_test.dart';

/// The byte strings below were recorded from the Zero Luna on 20 Dec 2026.
void main() {
  test('Commands are built in the 20-byte packet format', () {
    expect(Moyoung.start(Moyoung.heartRate), [
      0xFE,
      0xEA,
      0x10,
      0x06,
      0x6D,
      0x00,
    ]);
    expect(Moyoung.stop(Moyoung.heartRate).last, 0xFF);
    expect(Moyoung.start(Moyoung.bloodPressure), [
      0xFE,
      0xEA,
      0x10,
      0x08,
      0x69,
      0x00,
      0x00,
      0x00,
    ]);
  });

  test('The Luna heart-rate reply: FE EA 20 06 6D 44 is 68 bpm', () {
    final p = MoyoungAssembler().add([0xFE, 0xEA, 0x20, 0x06, 0x6D, 0x44]);
    expect(p?.command, Moyoung.heartRate);
    expect(heartRateFrom(p!), 68);
  });

  test('The Luna blood-pressure reply: 00 75 4D is 117/77', () {
    final p = MoyoungAssembler().add([
      0xFE,
      0xEA,
      0x20,
      0x08,
      0x69,
      0x00,
      0x75,
      0x4D,
    ]);
    expect(bloodPressureFrom(p!), (systolic: 117, diastolic: 77));
  });

  test('"Still measuring" replies give no value', () {
    final a = MoyoungAssembler();
    expect(heartRateFrom(a.add([0xFE, 0xEA, 0x20, 0x06, 0x6D, 0xFF])!), isNull);
    final bp = a.add([0xFE, 0xEA, 0x20, 0x08, 0x69, 0x00, 0xFF, 0xFF])!;
    expect(bloodPressureFrom(bp), isNull);
    expect(heartRateFrom(bp), isNull); // a different command
  });

  test('A packet split over two notifications is joined', () {
    final a = MoyoungAssembler();
    expect(a.add([0xFE, 0xEA, 0x10, 0x0A, 0x33, 1, 2, 3]), isNull);
    final p = a.add([4, 5]);
    expect(p?.command, 0x33);
    expect(p?.payload, [1, 2, 3, 4, 5]);
  });

  test('A bad header is skipped and the next packet still parses', () {
    final a = MoyoungAssembler();
    expect(a.add([0x01, 0x02, 0x03]), isNull);
    expect(a.add([0xFE, 0xEA, 0x20, 0x06, 0x6D, 0x44])?.payload, [0x44]);
  });

  test('The standard heart-rate characteristic (2A37)', () {
    expect(standardHeartRate([0x06, 0x41]), 65); // what the Luna streams
    expect(standardHeartRate([0x07, 0x2C, 0x01]), 300); // 16-bit form
    expect(standardHeartRate([0x06, 0x00]), isNull);
    expect(standardHeartRate([0x06]), isNull);
  });

  test('hex() prints bytes the way the probe log shows them', () {
    expect(hex([0xFE, 0xEA, 0x10]), 'FE EA 10');
  });
}
