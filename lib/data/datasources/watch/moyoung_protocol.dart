/// The MoYoung ("Da Fit") watch protocol. The Zero Luna and the Zero Health
/// app speak it; the Gadgetbridge project documents it
/// (nodomain/freeyourgadget/gadgetbridge/devices/moyoung).
///
/// The phone writes a packet to characteristic FEE2 of service FEEA, and the
/// watch answers by notifying on FEE3:
///   FE EA | 0x10 | total length | command | payload...
/// Long answers arrive in several notifications; [MoyoungAssembler] joins them.
library;

abstract final class Moyoung {
  static const service = 'feea';
  static const dataOut = 'fee2';
  static const dataIn = 'fee3';

  /// Measurements the watch takes on request.
  static const heartRate = 0x6D; // {0} start, {FF} stop -> {bpm}
  static const bloodPressure =
      0x69; // {0,0,0} start -> {?, systolic, diastolic}
  static const bloodOxygen = 0x6B; // {0} start -> {percent}

  /// One packet in the 20-byte format (third byte 0x10).
  static List<int> packet(int command, [List<int> payload = const []]) => [
    0xFE,
    0xEA,
    0x10,
    payload.length + 5,
    command,
    ...payload,
  ];

  static List<int> start(int command) =>
      packet(command, command == bloodPressure ? [0, 0, 0] : [0]);

  static List<int> stop(int command) =>
      packet(command, command == bloodPressure ? [0xFF, 0xFF, 0xFF] : [0xFF]);
}

/// One whole packet from the watch.
class MoyoungPacket {
  const MoyoungPacket(this.command, this.payload);
  final int command;
  final List<int> payload;

  @override
  String toString() =>
      'MoyoungPacket(0x${command.toRadixString(16)}, ${hex(payload)})';
}

/// Joins notification fragments into packets. Returns a packet when one is
/// complete, null while more fragments are expected or for a bad header.
class MoyoungAssembler {
  List<int>? _buffer;
  int _expected = 0;

  MoyoungPacket? add(List<int> fragment) {
    if (_buffer == null) {
      if (fragment.length < 5 || fragment[0] != 0xFE || fragment[1] != 0xEA) {
        return null; // not the start of a packet
      }
      final high = fragment[2] == 0x10 ? 0 : fragment[2] - 32;
      if (high < 0) return null;
      _expected = (high << 8) | fragment[3];
      _buffer = [];
    }
    _buffer!.addAll(fragment);
    if (_buffer!.length < _expected) return null;
    final whole = _buffer!.sublist(0, _expected);
    _buffer = null;
    if (whole.length < 5) return null;
    return MoyoungPacket(whole[4], whole.sublist(5));
  }
}

/// Beats per minute from a heart-rate reply, or null while the watch is
/// still measuring (it sends 0 or FF then).
int? heartRateFrom(MoyoungPacket p) {
  if (p.command != Moyoung.heartRate || p.payload.isEmpty) return null;
  final bpm = p.payload[0];
  return bpm == 0 || bpm == 0xFF ? null : bpm;
}

/// Systolic and diastolic from a blood-pressure reply {?, sys, dia}.
({int systolic, int diastolic})? bloodPressureFrom(MoyoungPacket p) {
  if (p.command != Moyoung.bloodPressure || p.payload.length < 3) return null;
  final (sys, dia) = (p.payload[1], p.payload[2]);
  if (sys == 0 || dia == 0 || sys == 0xFF || dia == 0xFF) return null;
  return (systolic: sys, diastolic: dia);
}

/// The standard Heart Rate Measurement (0x2A37): a flags byte, then the
/// rate as one byte, or two bytes (little endian) when bit 0 is set.
int? standardHeartRate(List<int> value) {
  if (value.length < 2) return null;
  final wide = value[0] & 0x01 == 1;
  if (wide && value.length < 3) return null;
  final bpm = wide ? value[1] | (value[2] << 8) : value[1];
  return bpm == 0 ? null : bpm;
}

String hex(List<int> bytes) => bytes
    .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(' ');
