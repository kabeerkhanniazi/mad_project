import 'dart:math' as math;

import 'package:fitness_habit_tracker/domain/services/pulse_sensor.dart';
import 'package:fitness_habit_tracker/domain/services/step_counter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

/// [seconds] of camera frames at 30 a second, starting at [from] seconds:
/// a fingertip with a [bpm] pulse, or a flat one.
void frames(
  LabApp a, {
  required double from,
  required double seconds,
  double bpm = 72,
  bool finger = true,
  bool flat = false,
}) {
  for (var i = 0; i < seconds * 30; i++) {
    final s = from + i / 30;
    final beat = flat ? 0.0 : 2 * math.sin(2 * math.pi * bpm / 60 * s);
    a.pulse.frames!.add(
      PulseFrame(
        Duration(microseconds: (s * 1e6).round()),
        120 + beat,
        fingerOn: finger,
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('Steps from the phone sensor replace the sample readings', (
    t,
  ) async {
    final a = await LabApp.open(t, '/steps', width: 360, height: 820);
    expect(find.text('6,300 / 8,000'), findsOneWidget); // the sample reading
    await a.key('count-steps');
    expect(a.steps.requests, 1);
    expect(find.text('Counting with this phone'), findsOneWidget);

    a.steps.totalsIn.add(50000); // the first reading: counting starts
    await t.pumpAndSettle();
    a.steps.totalsIn.add(50120);
    await t.pumpAndSettle();
    expect(find.text('120 / 8,000'), findsOneWidget);
    await a.go('/home');
    expect(find.text('120/8,000'), findsOneWidget); // the Steps ring

    // A phone without the sensor: the stream fails.
    a.steps.totalsIn.addError(StateError('StepCount not available'));
    await t.pumpAndSettle();
    await a.go('/steps');
    expect(find.text('No step sensor'), findsOneWidget);
  });

  testWidgets('Physical activity refused, then blocked', (t) async {
    final a = await LabApp.open(t, '/steps');
    a.steps.afterRequest = StepAccess.denied;
    await a.key('count-steps');
    expect(find.text('Tracking: on'), findsOneWidget); // still the samples
    a.steps.afterRequest = StepAccess.deniedForever;
    await a.key('count-steps');
    expect(find.text('Physical activity is blocked'), findsOneWidget);
    await a.textTap('Open settings');
    expect(a.location.settingsOpened, 1);
  });

  testWidgets('Camera heart rate: a fingertip gives a reading to save', (
    t,
  ) async {
    final a = await LabApp.open(t, '/watch', width: 360, height: 820);
    await a.key('camera-heart');
    await a.key('pulse-start');
    expect(
      find.text('Cover the camera and the flash with your fingertip.'),
      findsOneWidget,
    );
    frames(a, from: 0, seconds: 5);
    await t.pumpAndSettle();
    expect(find.text('Measuring. Keep still.'), findsOneWidget);
    frames(a, from: 5, seconds: 12);
    await t.pumpAndSettle();
    expect(find.text('72 bpm'), findsOneWidget);
    expect(a.pulse.stops, greaterThanOrEqualTo(1)); // camera and flash off

    await a.key('pulse-save');
    expect(find.text('Zero Luna'), findsOneWidget); // back on the watch screen
    expect(find.text('72 bpm'), findsOneWidget); // the new history row
    expect(find.textContaining('Phone camera'), findsOneWidget);
  });

  testWidgets('A lifted finger starts again; no pulse gives advice', (t) async {
    final a = await LabApp.open(t, '/heart/camera');
    await a.key('pulse-start');
    frames(a, from: 0, seconds: 6);
    await t.pumpAndSettle();
    double progress() => t
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;
    expect(progress(), greaterThan(0.2));
    frames(a, from: 6, seconds: 0.1, finger: false);
    await t.pumpAndSettle();
    expect(progress(), 0);

    frames(a, from: 7, seconds: 17, flat: true);
    await t.pumpAndSettle();
    expect(find.textContaining('No steady pulse'), findsOneWidget);
    await a.key('pulse-retry');
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await a.textTap('Cancel');
    expect(find.byKey(const Key('pulse-start')), findsOneWidget);
  });

  testWidgets('Camera refused for good: the way to Settings', (t) async {
    final a = await LabApp.open(t, '/heart/camera');
    a.pulse.startError = const PulseSensorException(
      'Allow the camera to measure your pulse with it.',
      needsSettings: true,
    );
    await a.key('pulse-start');
    expect(
      find.text('Allow the camera to measure your pulse with it.'),
      findsOneWidget,
    );
    await a.textTap('Open settings');
    expect(a.location.settingsOpened, 1);
  });
}
