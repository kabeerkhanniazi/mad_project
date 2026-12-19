import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/domain/services/location_service.dart';
import 'package:fitness_habit_tracker/presentation/providers/activities_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

/// A fix [north] metres north of the start, [s] seconds in.
TrackPoint fix(double north, int s, {double acc = 5}) => TrackPoint(
  33.6844 + north / 111195,
  73.0479,
  DateTime(2026, 12, 20, 7).add(Duration(seconds: s)),
  accuracy: acc,
);

Future<void> push(LabApp a, TrackPoint p) async {
  a.location.fixes.add(p);
  await a.tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('Record a walk: start, pause, resume, finish and save', (
    t,
  ) async {
    final a = await LabApp.open(t, '/record', width: 360, height: 820);
    expect(find.text('Ready'), findsOneWidget);
    await a.textTap('Walk');
    await a.key('record-start');
    expect(find.text('Recording'), findsOneWidget);

    await push(a, fix(0, 0));
    await push(a, fix(50, 30));
    await push(a, fix(100, 60));
    await push(a, fix(400, 61)); // a GPS jump: left out
    await t.pump(const Duration(seconds: 3));
    final rec = a.state.read(recordingProvider);
    expect(rec.route.length, 3);
    expect(rec.distanceMeters, closeTo(100, 1));
    expect(find.text('0.10 km'), findsOneWidget);
    expect(rec.elapsed.inSeconds, greaterThanOrEqualTo(3));

    await a.key('record-pause');
    expect(find.text('Paused'), findsOneWidget);
    await push(a, fix(300, 120)); // walked while paused: not counted
    await a.key('record-resume');
    await push(a, fix(310, 130)); // starts a new piece of the route
    await push(a, fix(360, 160));
    expect(a.state.read(recordingProvider).distanceMeters, closeTo(150, 1));

    await a.key('record-pause');
    await a.key('record-finish');
    await t.enterText(find.byKey(const Key('activity-title')), 'Campus walk');
    await a.key('record-save');
    final saved = (await t.runAsync(
      () => a.state.read(activitiesRepositoryProvider).watchAll().first,
    ))!.single;
    expect(saved.title, 'Campus walk');
    expect(saved.type, ActivityType.walk);
    expect(saved.route.length, 5);
    expect(find.text('Campus walk'), findsWidgets); // the detail screen
    expect(find.text('0.15 km'), findsOneWidget);
    expect(a.state.read(recordingProvider).phase, RecordingPhase.idle);
  });

  testWidgets('No permission yet: Allow location asks, then Start shows', (
    t,
  ) async {
    final a = await LabApp.open(t, '/home');
    a.location.access = LocationAccess.denied;
    await a.go('/record');
    expect(find.text('Location needed'), findsOneWidget);
    expect(find.byKey(const Key('record-start')), findsNothing);
    await a.key('record-access');
    expect(a.location.requests, 1);
    expect(find.byKey(const Key('record-start')), findsOneWidget);
  });

  testWidgets('Blocked or switched off: the panel says what to do', (t) async {
    final a = await LabApp.open(t, '/home');
    a.location.access = LocationAccess.deniedForever;
    await a.go('/record');
    expect(find.text('Open settings'), findsOneWidget);
    await a.go('/home');
    a.location.access = LocationAccess.serviceOff;
    await a.go('/record');
    expect(find.text('Turn on location'), findsOneWidget);
    expect(find.text('Location off'), findsOneWidget); // the GPS pill
  });

  testWidgets('Discard asks first and keeps nothing', (t) async {
    final a = await LabApp.open(t, '/record');
    await a.key('record-start');
    await push(a, fix(0, 0));
    await push(a, fix(40, 20));
    await a.key('record-pause');
    await a.key('record-finish');
    await a.textTap('Discard');
    // The confirmation: the dialog's button, not the sheet's one under it.
    await a.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Discard'),
      ),
    );
    expect(
      await t.runAsync(
        () => a.state.read(activitiesRepositoryProvider).watchAll().first,
      ),
      isEmpty,
    );
    expect(find.text('Ready'), findsOneWidget);
  });

  testWidgets('The Record tab opens the recorder over the tabs', (t) async {
    final a = await LabApp.open(t, '/home');
    await a.textTap('Record');
    expect(find.byKey(const Key('record-start')), findsOneWidget);
    await a.tip('Close');
    expect(find.byKey(const Key('large-title')), findsOneWidget);
  });
}
