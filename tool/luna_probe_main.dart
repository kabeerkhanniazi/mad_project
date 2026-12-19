// A one-off check that the app can talk to the Zero Luna watch.
// Build it in place of the app, run it on the phone and read the log:
//   flutter build apk --debug -t tool/luna_probe_main.dart
//   adb install -r build/app/outputs/flutter-apk/app-debug.apk
//   adb shell pm grant edu.cs442.fitness_habit_tracker android.permission.BLUETOOTH_CONNECT
//   adb logcat -s flutter
// It connects by the watch's address, lists the GATT services, reads the
// battery, then asks for one heart-rate and one blood-pressure reading.
import 'dart:async';

import 'package:fitness_habit_tracker/data/datasources/watch/moyoung_protocol.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:material_ui/material_ui.dart';

const watchAddress = String.fromEnvironment(
  'WATCH',
  defaultValue: 'D2:8B:63:FC:F3:CF',
);

final lines = ValueNotifier<List<String>>([]);

void say(String text) {
  debugPrint('LUNA: $text');
  lines.value = [...lines.value, text];
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Luna probe')),
        body: ValueListenableBuilder(
          valueListenable: lines,
          builder: (context, value, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [for (final l in value) Text(l)],
          ),
        ),
      ),
    ),
  );
  try {
    await probe();
  } catch (e, s) {
    say('FAILED: $e');
    debugPrint('$s');
  }
  say('done');
}

Future<void> probe() async {
  say('adapter: ${await FlutterBluePlus.adapterState.first}');
  final bonded = await FlutterBluePlus.bondedDevices;
  say(
    'bonded: ${bonded.map((d) => '${d.platformName} ${d.remoteId}').join(', ')}',
  );
  final device = BluetoothDevice.fromId(watchAddress);
  // mtu: null leaves the link as Zero Health set it up.
  await device.connect(
    license: License.nonprofit,
    mtu: null,
    timeout: const Duration(seconds: 25),
  );
  say('connected to ${device.platformName} (${device.remoteId})');
  final services = await device.discoverServices();
  BluetoothCharacteristic? find(String uuid) {
    for (final s in services) {
      for (final c in s.characteristics) {
        if (c.uuid.str.toLowerCase() == uuid) return c;
      }
    }
    return null;
  }

  for (final s in services) {
    say(
      'service ${s.uuid.str}: ${s.characteristics.map((c) {
        final p = c.properties;
        final flags = [if (p.read) 'R', if (p.write) 'W', if (p.writeWithoutResponse) 'w', if (p.notify) 'N', if (p.indicate) 'I'].join();
        return '${c.uuid.str}[$flags]';
      }).join(' ')}',
    );
  }
  final battery = find('2a19');
  if (battery != null) say('battery: ${(await battery.read()).first} %');

  final out = find(Moyoung.dataOut), into = find(Moyoung.dataIn);
  if (out == null || into == null) {
    say('no FEE2/FEE3: not the MoYoung protocol');
    await device.disconnect();
    return;
  }
  final assembler = MoyoungAssembler();
  final packets = StreamController<MoyoungPacket>.broadcast();
  final sub = into.onValueReceived.listen((v) {
    say('FEE3 <- ${hex(v)}');
    final p = assembler.add(v);
    if (p != null) packets.add(p);
  });
  await into.setNotifyValue(true);
  final standard = find('2a37');
  StreamSubscription<List<int>>? hrSub;
  if (standard != null) {
    hrSub = standard.onValueReceived.listen(
      (v) => say('2A37 (standard heart rate) <- ${hex(v)}'),
    );
    await standard.setNotifyValue(true);
  }

  Future<List<int>?> measure(String name, int command) async {
    final reply = packets.stream
        .firstWhere(
          (p) =>
              p.command == command &&
              p.payload.isNotEmpty &&
              p.payload.any((b) => b != 0 && b != 0xFF),
        )
        .timeout(const Duration(seconds: 70));
    final start = Moyoung.start(command);
    await out.write(start, withoutResponse: !out.properties.write);
    say('$name: sent ${hex(start)}, keep the watch on your wrist');
    try {
      final p = await reply;
      say('$name RESULT: ${hex(p.payload)}');
      return p.payload;
    } on TimeoutException {
      say('$name: no reply in 70 s');
      return null;
    } finally {
      await out.write(
        Moyoung.stop(command),
        withoutResponse: !out.properties.write,
      );
    }
  }

  final hr = await measure('heart rate', Moyoung.heartRate);
  if (hr != null) say('==> heart rate ${hr[0]} bpm');
  final bp = await measure('blood pressure', Moyoung.bloodPressure);
  if (bp != null && bp.length >= 3) say('==> blood pressure ${bp[1]}/${bp[2]}');

  await sub.cancel();
  await hrSub?.cancel();
  await device.disconnect();
  say('disconnected');
}
