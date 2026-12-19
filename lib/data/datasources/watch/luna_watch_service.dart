/// The Zero Luna over Bluetooth LE, through flutter_blue_plus. The phone
/// pairs with the watch in the Zero Health app; this app finds that paired
/// watch and opens its own connection beside Zero Health's, so both work.
library;

import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../domain/services/watch_service.dart';
import 'moyoung_client.dart';
import 'moyoung_protocol.dart';

class LunaWatchService implements WatchService {
  final _changes = StreamController<WatchStatus>.broadcast();
  WatchStatus _status = const WatchStatus(WatchLink.disconnected);
  BluetoothDevice? _device;
  MoyoungClient? _client;
  StreamSubscription<BluetoothConnectionState>? _link;

  @override
  WatchStatus get status => _status;

  @override
  Stream<WatchStatus> statusChanges() => _changes.stream;

  void _set(WatchStatus status) {
    _status = status;
    _changes.add(status);
  }

  @override
  Future<void> connect() async {
    if (_status.link == WatchLink.connecting || _status.connected) return;
    if (await FlutterBluePlus.adapterState.first != BluetoothAdapterState.on) {
      _set(const WatchStatus(WatchLink.bluetoothOff));
      return;
    }
    _set(const WatchStatus(WatchLink.connecting));
    try {
      final device = await _findWatch();
      // mtu: null leaves the link as Zero Health set it up.
      await device.connect(
        license: License.nonprofit,
        mtu: null,
        timeout: const Duration(seconds: 25),
      );
      final services = await device.discoverServices();
      BluetoothCharacteristic? find(String uuid) {
        for (final s in services) {
          for (final c in s.characteristics) {
            if (c.uuid.str.toLowerCase() == uuid) return c;
          }
        }
        return null;
      }

      final out = find(Moyoung.dataOut), into = find(Moyoung.dataIn);
      if (out == null || into == null) {
        await device.disconnect();
        throw const WatchException(
          'This watch does not speak the Zero Health protocol.',
        );
      }
      final heart = find('2a37'), battery = find('2a19');
      // The client listens before notifications are switched on.
      _client = MoyoungClient(
        dataIn: into.onValueReceived,
        write: (packet) =>
            out.write(packet, withoutResponse: !out.properties.write),
        standardHeartRate: heart?.onValueReceived,
      );
      await into.setNotifyValue(true);
      try {
        await heart?.setNotifyValue(true);
      } catch (_) {
        // Optional: the custom heart-rate replies work without it.
      }
      int? percent;
      try {
        percent = (await battery?.read())?.firstOrNull;
      } catch (_) {
        // The battery level is a nice-to-have.
      }
      _device = device;
      _link = device.connectionState.listen((s) {
        if (s == BluetoothConnectionState.disconnected) _dropped();
      });
      _set(
        WatchStatus(
          WatchLink.connected,
          name: device.platformName.isEmpty ? 'Zero Luna' : device.platformName,
          battery: percent,
        ),
      );
    } on WatchException {
      _dropped();
      rethrow;
    } catch (e) {
      _dropped();
      throw _explain(e);
    }
  }

  /// The watch connected to the phone now (Zero Health keeps it connected),
  /// or else any paired one. The first call shows Android's "Nearby
  /// devices" permission prompt.
  Future<BluetoothDevice> _findWatch() async {
    final candidates = [
      ...await FlutterBluePlus.systemDevices(const []),
      ...await FlutterBluePlus.bondedDevices,
    ];
    for (final d in candidates) {
      if (d.platformName.toUpperCase().contains('LUNA')) return d;
    }
    throw const WatchException(
      'No Zero Luna is paired with this phone. Pair it in the Zero Health '
      'app, then try again.',
    );
  }

  static WatchException _explain(Object e) {
    final text = '$e';
    if (text.contains('BLUETOOTH_CONNECT') || text.contains('ermission')) {
      return const WatchException(
        'Allow "Nearby devices" for this app to reach the watch.',
        needsSettings: true,
      );
    }
    return const WatchException(
      'Could not connect. Keep the watch near the phone and try again.',
    );
  }

  /// Forgets the connection, whether the app or the watch ended it.
  void _dropped() {
    _link?.cancel();
    _link = null;
    _client?.close();
    _client = null;
    _device = null;
    _set(const WatchStatus(WatchLink.disconnected));
  }

  @override
  Future<void> disconnect() async {
    final device = _device;
    _dropped();
    await device?.disconnect(); // Zero Health's own connection stays.
  }

  @override
  Future<void> turnOnBluetooth() async {
    try {
      await FlutterBluePlus.turnOn();
    } catch (_) {
      return; // The user said no; the status stays bluetoothOff.
    }
    _set(const WatchStatus(WatchLink.disconnected));
  }

  MoyoungClient get _connected =>
      _client ?? (throw const WatchException('Connect the watch first.'));

  @override
  Future<int> measureHeartRate() async => _connected.measureHeartRate();

  @override
  Future<BloodPressure> measureBloodPressure() async =>
      _connected.measureBloodPressure();

  @override
  Stream<int> liveHeartRate() =>
      _client?.liveHeartRate() ?? const Stream.empty();
}
