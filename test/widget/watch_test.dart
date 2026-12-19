import 'dart:async';

import 'package:fitness_habit_tracker/domain/services/watch_service.dart';
import 'package:fitness_habit_tracker/presentation/providers/activities_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

Finder inTile(String key, String text) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

VoidCallback? onPressed(WidgetTester t, String key) =>
    t.widget<TextButton>(find.byKey(Key(key))).onPressed;

/// A live reading from the watch: one pump delivers it, the next draws it.
Future<void> beat(LabApp a, int bpm) async {
  a.watch.live.add(bpm);
  await a.tester.pump();
  await a.tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('From Summary: connect the Luna, measure, and the tiles update', (
    t,
  ) async {
    final a = await LabApp.open(t, '/home', width: 360, height: 820);
    await a.see(find.byKey(const Key('summary-heart')));
    expect(inTile('summary-heart', 'No reading'), findsOneWidget);
    await a.key('summary-heart');
    expect(find.text('Not connected'), findsOneWidget);
    expect(onPressed(t, 'measure-heartRate'), isNull); // no watch yet

    await a.key('watch-connect');
    expect(find.text('LUNA'), findsOneWidget);
    expect(find.text('Connected · Battery 49%'), findsOneWidget);

    a.watch.pendingHeartRate = Completer<int>();
    await t.tap(find.byKey(const Key('measure-heartRate')));
    await t.pump();
    expect(find.text('Measuring…'), findsOneWidget);
    expect(find.textContaining('up to a minute'), findsOneWidget);
    expect(onPressed(t, 'measure-bloodPressure'), isNull); // one at a time

    a.watch.pendingHeartRate!.complete(68);
    await t.pumpAndSettle();
    expect(find.text('68 bpm · just now'), findsOneWidget);
    expect(find.text('68 bpm'), findsOneWidget); // the history row

    await a.key('measure-bloodPressure');
    expect(find.text('117/77 mmHg'), findsOneWidget);

    await a.back();
    await a.see(find.byKey(const Key('summary-heart')));
    expect(inTile('summary-heart', '68 bpm'), findsOneWidget);
    expect(inTile('summary-pressure', '117/77 mmHg'), findsOneWidget);
    expect(find.textContaining('Watch estimate'), findsOneWidget);
  });

  testWidgets('Bluetooth off, not on the wrist, permission refused', (t) async {
    final a = await LabApp.open(t, '/watch');
    a.watch.bluetoothOn = false;
    await a.key('watch-connect');
    expect(find.text('Bluetooth is off'), findsOneWidget);
    await a.key('watch-bluetooth');
    expect(find.text('LUNA'), findsOneWidget); // turned on, then connected

    a.watch.measureError = const WatchException(
      'No reading. Put the watch on your wrist, keep still, then try again.',
    );
    await a.key('measure-heartRate');
    expect(find.textContaining('Put the watch on your wrist'), findsOneWidget);
    expect(find.text('No reading yet'), findsNWidgets(2)); // nothing saved

    await a.key('watch-disconnect');
    a.watch.connectError = const WatchException(
      'Allow "Nearby devices" for this app to reach the watch.',
      needsSettings: true,
    );
    await a.key('watch-connect');
    expect(find.textContaining('Nearby devices'), findsOneWidget);
    expect(find.textContaining('Put the watch'), findsNothing); // old error
    await a.textTap('Open settings');
    expect(a.location.settingsOpened, 1);
  });

  testWidgets('Recording with the watch: live heart rate, average and max', (
    t,
  ) async {
    final a = await LabApp.open(t, '/record', width: 360, height: 820);
    await a.watch.connect();
    await a.key('record-start');
    expect(find.text('-- bpm'), findsOneWidget);
    await beat(a, 120);
    expect(find.text('120 bpm'), findsOneWidget);
    await beat(a, 140);

    await a.watch.disconnect(); // out of range: no stale number
    await t.pump();
    expect(find.text('-- bpm'), findsOneWidget);
    await a.watch.connect(); // back again: live again
    await t.pump();
    await beat(a, 130);
    expect(find.text('130 bpm'), findsOneWidget);

    await a.key('record-pause');
    await beat(a, 90); // shown while paused, not counted
    expect(find.text('90 bpm'), findsOneWidget);
    await a.key('record-finish');
    await a.key('record-save');
    final saved = (await t.runAsync(
      () => a.state.read(activitiesRepositoryProvider).watchAll().first,
    ))!.single;
    expect(saved.averageHeartRate, 130); // (120 + 140 + 130) / 3
    expect(saved.maxHeartRate, 140);
    expect(find.text('Average, max 140'), findsOneWidget);
  });
}
