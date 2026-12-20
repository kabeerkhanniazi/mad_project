/// Record (mockup 4): a full-screen map, the GPS signal, and the controls
/// for a run, walk or ride. Recording goes on if the user leaves the screen.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/entities.dart';
import '../../domain/services/location_service.dart';
import '../providers/activities_providers.dart';
import '../providers/reminders_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/route_map.dart';

class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({super.key});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen>
    with WidgetsBindingObserver {
  LocationAccess? _access;
  StreamSubscription<TrackPoint>? _preview;
  TrackPoint? _previewFix;

  LocationService get _location => ref.read(locationServiceProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _preview?.cancel();
    super.dispose();
  }

  /// Back from Settings: the user may have allowed location there.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check({bool ask = false}) async {
    final access = ask ? await _location.request() : await _location.check();
    if (!mounted) return;
    setState(() => _access = access);
    final idle = ref.read(recordingProvider).phase == RecordingPhase.idle;
    if (access == LocationAccess.granted && idle) {
      _startPreview();
    } else {
      _stopPreview();
    }
  }

  void _startPreview() {
    if (_preview != null) return;
    _location.lastKnown().then((fix) {
      if (mounted && fix != null && _previewFix == null) {
        setState(() => _previewFix = fix);
      }
    });
    _preview = _location.preview().listen(
      (fix) => mounted ? setState(() => _previewFix = fix) : null,
      onError: (Object _) {},
    );
  }

  void _stopPreview() {
    _preview?.cancel();
    _preview = null;
  }

  Future<void> _start() async {
    _stopPreview(); // the recording stream takes over
    // So the "Recording your activity" notification can show (Android
    // 13+). Recording starts either way.
    await ref.read(notificationServiceProvider).requestPermission();
    if (mounted) ref.read(recordingProvider.notifier).start();
  }

  Future<void> _finish() async {
    final rec = ref.read(recordingProvider);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _SaveSheet(recording: rec),
    );
    if (!mounted || saved == null) return;
    if (saved) {
      final title = _SaveSheet.lastTitle;
      final activity = await ref.read(recordingProvider.notifier).save(title);
      if (mounted) context.pushReplacement('/activities/${activity.id}');
    } else {
      ref.read(recordingProvider.notifier).discard();
      _startPreview();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rec = ref.watch(recordingProvider);
    final idle = rec.phase == RecordingPhase.idle;
    final fix = idle
        ? (_previewFix ?? rec.lastFix)
        : (rec.lastFix ?? _previewFix);
    return Scaffold(
      // The Save sheet makes room for the keyboard itself; the map and the
      // controls behind it stay as they are.
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: RouteMap(route: rec.route, current: fix, follow: true),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _RoundButton(
                    icon: Icons.keyboard_arrow_down,
                    tooltip: 'Close',
                    onPressed: () => backOr(context, '/home'),
                  ),
                  Expanded(
                    child: Center(
                      child: _GpsPill(access: _access, fix: fix),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(0, 0, 12, 8),
                  child: MapCredit(),
                ),
                _ControlSheet(
                  recording: rec,
                  access: _access,
                  onAllow: () => _check(ask: true),
                  onStart: _start,
                  onFinish: _finish,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: p.card,
        foregroundColor: p.label,
        side: BorderSide(color: p.separator, width: 0.5),
      ),
      icon: Icon(icon),
    );
  }
}

/// "GPS strong" when fixes are within 10 m, "fair" within 25 m.
class _GpsPill extends StatelessWidget {
  const _GpsPill({required this.access, required this.fix});
  final LocationAccess? access;
  final TrackPoint? fix;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final f = fix;
    final (text, color) = access != LocationAccess.granted
        ? ('Location off', p.active)
        : f == null
        ? ('Searching for GPS', p.gold)
        : f.accuracy <= 10
        ? ('GPS strong', p.good)
        : f.accuracy <= 25
        ? ('GPS fair', p.gold)
        : ('GPS weak', p.active);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.separator, width: 0.5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 10, color: color),
              const SizedBox(width: 8),
              Text(text, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

/// The card at the bottom: status, type, time, distance, pace and buttons.
class _ControlSheet extends ConsumerWidget {
  const _ControlSheet({
    required this.recording,
    required this.access,
    required this.onAllow,
    required this.onStart,
    required this.onFinish,
  });
  final RecordingState recording;
  final LocationAccess? access;
  final VoidCallback onAllow, onStart, onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final rec = recording;
    final notifier = ref.read(recordingProvider.notifier);
    final idle = rec.phase == RecordingPhase.idle;
    final location = ref.read(locationServiceProvider);
    final blocked = idle && access != LocationAccess.granted;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: p.separator, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (rec.phase == RecordingPhase.recording)
                    Icon(Icons.circle, size: 10, color: p.active),
                  if (rec.phase == RecordingPhase.recording)
                    const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      switch (rec.phase) {
                        RecordingPhase.idle => 'Ready',
                        RecordingPhase.recording => 'Recording',
                        RecordingPhase.paused => 'Paused',
                      },
                      key: const Key('record-status'),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (idle)
                    SegmentedButton<ActivityType>(
                      showSelectedIcon: false,
                      segments: [
                        for (final t in ActivityType.values)
                          ButtonSegment(value: t, label: Text(t.label)),
                      ],
                      selected: {rec.type},
                      onSelectionChanged: (s) => notifier.chooseType(s.first),
                    )
                  else
                    Chip(label: Text(rec.type.label)),
                ],
              ),
              const SizedBox(height: 12),
              if (blocked)
                _AccessPanel(
                  access: access,
                  onAllow: onAllow,
                  onSettings: location.openAppSettings,
                  onLocationSettings: location.openLocationSettings,
                )
              else ...[
                Text(
                  formatElapsed(rec.elapsed),
                  key: const Key('record-time'),
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontSize: 52,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text('Time', style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Figure(
                      key: const Key('record-distance'),
                      value: formatKm(rec.distanceMeters),
                      unit: 'km',
                      label: 'Distance',
                    ),
                    _Figure(
                      value: formatPace(rec.paceSeconds),
                      unit: '/km',
                      label: 'Pace',
                    ),
                    // Live from the Zero Luna while it is connected.
                    _Figure(
                      key: const Key('record-heart'),
                      value: rec.heartRate?.toString() ?? '--',
                      unit: 'bpm',
                      label: 'Heart rate',
                      color: p.heart,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Controls(
                  phase: rec.phase,
                  onStart: onStart,
                  onPause: notifier.pause,
                  onResume: notifier.resume,
                  onFinish: onFinish,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    super.key,
    required this.value,
    required this.unit,
    required this.label,
    this.color,
  });
  final String value, unit, label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                text: value,
                style: theme.textTheme.headlineSmall?.copyWith(color: color),
                children: [
                  TextSpan(
                    text: ' $unit',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: p.secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Start; then Pause; then Resume and Finish.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.phase,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onFinish,
  });
  final RecordingPhase phase;
  final VoidCallback onStart, onPause, onResume, onFinish;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget big(Key key, String tooltip, Widget child, VoidCallback onTap) =>
        Tooltip(
          message: tooltip,
          child: Semantics(
            button: true,
            label: tooltip,
            excludeSemantics: true,
            child: Material(
              key: key,
              color: p.community,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox.square(
                  dimension: 72,
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        );
    return switch (phase) {
      RecordingPhase.idle => big(
        const Key('record-start'),
        'Start recording',
        const Text(
          'Start',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        onStart,
      ),
      RecordingPhase.recording => big(
        const Key('record-pause'),
        'Pause',
        const Icon(Icons.pause, size: 36, color: Colors.white),
        onPause,
      ),
      RecordingPhase.paused => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          big(
            const Key('record-resume'),
            'Resume',
            const Icon(Icons.play_arrow, size: 36, color: Colors.white),
            onResume,
          ),
          const SizedBox(width: 32),
          Tooltip(
            message: 'Finish',
            child: IconButton.filled(
              key: const Key('record-finish'),
              onPressed: onFinish,
              iconSize: 30,
              style: IconButton.styleFrom(
                backgroundColor: p.label,
                foregroundColor: p.card,
                minimumSize: const Size(64, 64),
              ),
              icon: const Icon(Icons.flag),
            ),
          ),
        ],
      ),
    };
  }
}

/// Why recording cannot start yet, and the one button that fixes it.
class _AccessPanel extends StatelessWidget {
  const _AccessPanel({
    required this.access,
    required this.onAllow,
    required this.onSettings,
    required this.onLocationSettings,
  });
  final LocationAccess? access;
  final VoidCallback onAllow;
  final Future<void> Function() onSettings, onLocationSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (access == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: CircularProgressIndicator(),
      );
    }
    final (title, message, button, action) = switch (access!) {
      LocationAccess.serviceOff => (
        'Location is off',
        'Turn on location for this phone to draw your route.',
        'Turn on location',
        onLocationSettings,
      ),
      LocationAccess.deniedForever => (
        'Location is blocked',
        'Allow location for this app in Settings to record a route.',
        'Open settings',
        onSettings,
      ),
      _ => (
        'Location needed',
        'The app uses GPS only while you record, to measure distance and pace.',
        'Allow location',
        () async => onAllow(),
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Icon(
            Icons.location_off,
            size: 36,
            color: AppPalette.of(context).active,
          ),
          const SizedBox(height: 8),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('record-access'),
            onPressed: action,
            child: Text(button),
          ),
        ],
      ),
    );
  }
}

/// Name the activity, then Save, or Discard after a confirmation.
/// Pops true for Save (title in [lastTitle]) and false for Discard.
class _SaveSheet extends StatefulWidget {
  const _SaveSheet({required this.recording});
  final RecordingState recording;

  static String lastTitle = '';

  @override
  State<_SaveSheet> createState() => _SaveSheetState();
}

class _SaveSheetState extends State<_SaveSheet> {
  late final _title = TextEditingController(
    text: defaultActivityTitle(
      widget.recording.type,
      widget.recording.startedAt ?? DateTime.now(),
    ),
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _discard() async {
    final ok = await confirm(
      context,
      title: 'Discard this activity?',
      message: 'The route and time are deleted.',
      action: 'Discard',
    );
    if (ok && mounted) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = widget.recording;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Save activity', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${formatKm(r.distanceMeters)} km · ${formatElapsed(r.elapsed)}'
            ' · ${formatPace(r.paceSeconds)} /km',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('activity-title'),
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('record-save'),
            onPressed: () {
              _SaveSheet.lastTitle = _title.text;
              Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
          TextButton(onPressed: _discard, child: const Text('Discard')),
        ],
      ),
    );
  }
}
