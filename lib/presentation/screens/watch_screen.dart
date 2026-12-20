/// The Zero Luna: connect over Bluetooth, measure heart rate and blood
/// pressure, and every reading so far. Summary's Health tiles open it.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/entities.dart';
import '../../domain/services/watch_service.dart';
import '../providers/activities_providers.dart';
import '../providers/watch_providers.dart';
import '../widgets/design/inset_group.dart';
import '../widgets/screen_body.dart';

IconData vitalIcon(VitalKind kind) =>
    kind == VitalKind.heartRate ? Icons.favorite : Icons.bloodtype;

Color vitalColor(AppPalette p, VitalKind kind) =>
    kind == VitalKind.heartRate ? p.heart : p.pressure;

class WatchScreen extends ConsumerWidget {
  const WatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final status =
        ref.watch(watchStatusProvider).valueOrNull ??
        ref.read(watchServiceProvider).status;
    final task = ref.watch(watchTaskProvider);
    final actions = ref.read(watchTaskProvider.notifier);
    final vitals = ref.watch(vitalsProvider).valueOrNull ?? const <Vital>[];
    final error = task.error;

    return AppPage(
      appBar: AppBar(title: const Text('Zero Luna')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _LinkCard(
            status: status,
            onConnect: actions.connect,
            onDisconnect: actions.disconnect,
            onTurnOn: actions.turnOnBluetooth,
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            _Problem(
              error: error,
              onSettings: ref.read(locationServiceProvider).openAppSettings,
            ),
          ],
          const GroupHeader('Measure'),
          InsetGroup(
            indent: 56,
            children: [
              for (final kind in VitalKind.values)
                _MeasureRow(
                  kind: kind,
                  latest: vitals.where((v) => v.kind == kind).firstOrNull,
                  measuring: task.measuring,
                  connected: status.connected,
                  onMeasure: () => actions.measure(kind),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              task.measuring != null
                  ? 'Keep the watch on your wrist and stay still. '
                        'It takes up to a minute.'
                  : status.connected
                  ? 'The watch measures when you tap Measure.'
                  : 'Connect the watch to measure.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          const GroupHeader('Without the watch'),
          InsetGroup(
            indent: 56,
            children: [
              ListTile(
                key: const Key('camera-heart'),
                leading: Icon(Icons.photo_camera_outlined, color: p.heart),
                title: const Text('Heart rate with the phone camera'),
                subtitle: const Text('A fingertip over the camera and flash'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/heart/camera'),
              ),
            ],
          ),
          const GroupHeader('History'),
          if (vitals.isEmpty)
            Text('No readings yet.', style: theme.textTheme.bodyMedium)
          else
            InsetGroup(
              indent: 56,
              children: [for (final v in vitals.take(20)) _HistoryRow(v)],
            ),
          const SizedBox(height: 16),
          Text(
            'Readings come from the optical sensor on the watch. Blood '
            'pressure from a wrist watch is an estimate, not a medical '
            'measurement.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// The watch, its connection and the one button that moves it forward.
class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.status,
    required this.onConnect,
    required this.onDisconnect,
    required this.onTurnOn,
  });
  final WatchStatus status;
  final VoidCallback onConnect, onDisconnect, onTurnOn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final battery = status.battery;
    final (icon, title, detail) = switch (status.link) {
      WatchLink.connected => (
        Icons.watch,
        status.name ?? 'Zero Luna',
        battery == null ? 'Connected' : 'Connected · Battery $battery%',
      ),
      WatchLink.connecting => (
        Icons.watch,
        'Connecting',
        'Looking for the watch paired with this phone',
      ),
      WatchLink.bluetoothOff => (
        Icons.bluetooth_disabled,
        'Bluetooth is off',
        'Turn it on to reach the watch.',
      ),
      WatchLink.disconnected => (
        Icons.watch_off_outlined,
        'Not connected',
        'Pair the Luna in Zero Health first. This app connects beside it.',
      ),
    };
    final Widget action = switch (status.link) {
      WatchLink.connected => TextButton(
        key: const Key('watch-disconnect'),
        onPressed: onDisconnect,
        child: const Text('Disconnect'),
      ),
      WatchLink.connecting => const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
      WatchLink.bluetoothOff => FilledButton(
        key: const Key('watch-bluetooth'),
        onPressed: onTurnOn,
        child: const Text('Turn on'),
      ),
      WatchLink.disconnected => FilledButton(
        key: const Key('watch-connect'),
        onPressed: onConnect,
        child: const Text('Connect'),
      ),
    };
    // Small actions sit on the right; Connect and Turn on get a full row.
    final small = status.connected || status.link == WatchLink.connecting;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: p.fill,
                  foregroundColor: status.connected ? p.good : p.secondaryLabel,
                  child: Icon(icon),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        Text(
                          detail,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: p.secondaryLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (small) ...[const SizedBox(width: 8), action],
              ],
            ),
            if (!small) ...[const SizedBox(height: 12), action],
          ],
        ),
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.error, required this.onSettings});
  final WatchException error;
  final Future<void> Function() onSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(error.message, style: theme.textTheme.bodyMedium),
              ),
            ),
            if (error.needsSettings)
              TextButton(
                onPressed: onSettings,
                child: const Text('Open settings'),
              ),
          ],
        ),
      ),
    );
  }
}

class _MeasureRow extends StatelessWidget {
  const _MeasureRow({
    required this.kind,
    required this.latest,
    required this.measuring,
    required this.connected,
    required this.onMeasure,
  });
  final VitalKind kind;
  final Vital? latest;
  final VitalKind? measuring;
  final bool connected;
  final VoidCallback onMeasure;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final v = latest;
    final busy = measuring == kind;
    return ListTile(
      leading: Icon(vitalIcon(kind), color: vitalColor(p, kind)),
      title: Text(kind.label),
      subtitle: Text(
        busy
            ? 'Measuring…'
            : v == null
            ? 'No reading yet'
            : '${v.reading} ${kind.unit} · ${timeAgo(v.measuredAt)}',
      ),
      trailing: busy
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 3),
            )
          : TextButton(
              key: Key('measure-${kind.name}'),
              // One measurement at a time, and only with a watch.
              onPressed: connected && measuring == null ? onMeasure : null,
              child: const Text('Measure'),
            ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow(this.vital);
  final Vital vital;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final v = vital, t = vital.measuredAt;
    return ListTile(
      leading: Icon(vitalIcon(v.kind), color: vitalColor(p, v.kind)),
      title: Text('${v.reading} ${v.kind.unit}'),
      subtitle: Text(
        '${dayLabel(calendarDaysAgo(t))} at '
        '${formatMinutes(t.hour * 60 + t.minute)} · ${v.source.label}',
      ),
    );
  }
}
