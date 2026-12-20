/// Heart rate without the watch: a fingertip over the back camera, with
/// the flash on, for 15 seconds. Opened from the watch screen.
library;

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../providers/activities_providers.dart' show locationServiceProvider;
import '../providers/pulse_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/screen_body.dart';

class CameraHeartScreen extends ConsumerStatefulWidget {
  const CameraHeartScreen({super.key});

  @override
  ConsumerState<CameraHeartScreen> createState() => _CameraHeartScreenState();
}

class _CameraHeartScreenState extends ConsumerState<CameraHeartScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Leaving the app gives the camera back to Android: stop measuring.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final busy = ref.read(cameraPulseProvider).phase;
    if (state == AppLifecycleState.paused &&
        (busy == PulsePhase.measuring || busy == PulsePhase.starting)) {
      ref.read(cameraPulseProvider.notifier).cancel();
    }
  }

  Future<void> _save() async {
    await ref.read(cameraPulseProvider.notifier).save();
    if (!mounted) return;
    showSnack(context, 'Heart rate saved');
    backOr(context, '/watch');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final s = ref.watch(cameraPulseProvider);
    final pulse = ref.read(cameraPulseProvider.notifier);
    final error = s.error;

    final Widget body = switch (s.phase) {
      PulsePhase.idle => FilledButton.icon(
        key: const Key('pulse-start'),
        onPressed: pulse.start,
        icon: const Icon(Icons.flashlight_on_outlined),
        label: const Text('Start'),
      ),
      PulsePhase.starting => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ),
      PulsePhase.measuring => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.fingerOn
                ? 'Measuring. Keep still.'
                : 'Cover the camera and the flash with your fingertip.',
            key: const Key('pulse-status'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: s.progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: p.heart,
          ),
          const SizedBox(height: 12),
          PulseLine(values: s.wave, color: p.heart),
          TextButton(onPressed: pulse.cancel, child: const Text('Cancel')),
        ],
      ),
      PulsePhase.done => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: '${s.bpm}',
              style: theme.textTheme.displayMedium?.copyWith(color: p.heart),
              children: [
                TextSpan(text: ' bpm', style: theme.textTheme.titleMedium),
              ],
            ),
            key: const Key('pulse-result'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          PulseLine(values: s.wave, color: p.heart),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('pulse-save'),
            onPressed: _save,
            child: const Text('Save reading'),
          ),
          TextButton(
            onPressed: pulse.start,
            child: const Text('Measure again'),
          ),
        ],
      ),
      PulsePhase.failed => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              error?.message ?? 'The measurement failed.',
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 12),
          if (error?.needsSettings ?? false)
            FilledButton(
              onPressed: ref.read(locationServiceProvider).openAppSettings,
              child: const Text('Open settings'),
            )
          else
            FilledButton(
              key: const Key('pulse-retry'),
              onPressed: pulse.start,
              child: const Text('Try again'),
            ),
        ],
      ),
    };

    return AppPage(
      appBar: AppBar(title: const Text('Heart rate with the camera')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.touch_app, size: 40, color: p.heart),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Rest a fingertip lightly over the back camera and the '
                      'flash. Keep still for 15 seconds: each heartbeat makes '
                      'the fingertip a little darker, and the app counts them.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          body,
          const SizedBox(height: 24),
          Text(
            'An estimate for fitness, not a medical measurement. The camera '
            'pictures are never stored.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// The pulse as a moving line, like a heart monitor.
class PulseLine extends StatelessWidget {
  const PulseLine({super.key, required this.values, required this.color});
  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 80,
      width: double.infinity,
      child: CustomPaint(painter: _PulsePainter(values, color)),
    ),
  );
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.values, this.color);
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final low = values.reduce(math.min), high = values.reduce(math.max);
    final span = math.max(high - low, 1e-6);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      // Darker means more blood, so the beat points up.
      final y = size.height * (values[i] - low) / span;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.values != values;
}
