import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/presentation/providers/activities_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart';

String _location(LabApp a) =>
    a.router.routerDelegate.currentConfiguration.uri.toString();

/// A GPS fix [north] metres north of the start, [s] seconds in.
TrackPoint _fix(double north, int s, {double acc = 5}) => TrackPoint(
  33.6844 + north / 111195,
  73.0479,
  DateTime(2026, 12, 20, 7).add(Duration(seconds: s)),
  accuracy: acc,
);

Future<void> _push(LabApp a, TrackPoint p) async {
  a.location.fixes.add(p);
  await a.tester.pump();
}

Activity _sampleWalk() {
  final start = DateTime.now().subtract(const Duration(hours: 1));
  return Activity(
    id: 'a-Campus walk',
    type: ActivityType.walk,
    title: 'Campus walk',
    startedAt: start,
    movingSeconds: 1500,
    distanceMeters: 2400,
    route: [
      TrackPoint(33.6844, 73.0479, start),
      TrackPoint(33.6890, 73.0479, start.add(const Duration(minutes: 25))),
    ],
    createdAt: start,
  );
}

final _kudos = find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('kudos-'),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // No loadFonts(): it reads files from the laptop. The APK has the fonts.

  testWidgets('Signed out: create account redirects to Summary', (t) async {
    final a = await LabApp.open(t, '/home', signedIn: false, deviceView: true);
    expect(_location(a), '/login?from=%2Fhome');
    expect(find.byKey(const Key('login-submit')), findsOneWidget);

    await a.textTap('Create account');
    await a.type(find.byKey(const Key('login-name')), 'Ali Khan');
    await a.type(find.byKey(const Key('login-email')), 'ali@example.com');
    await a.type(find.byKey(const Key('login-password')), 'secret12');
    await a.type(find.byKey(const Key('login-confirm')), 'secret12');
    await a.key('login-submit');

    expect(_location(a), '/home');
    expect(a.auth.currentUser?.email, 'ali@example.com');
    expect(find.text('Activity'), findsOneWidget);
  });

  testWidgets('Record a walk with GPS fixes, pause, resume and save', (
    t,
  ) async {
    final a = await LabApp.open(t, '/record', deviceView: true);
    expect(find.text('Ready'), findsOneWidget);
    await a.textTap('Walk');
    await a.key('record-start');
    expect(find.text('Recording'), findsOneWidget);

    await _push(a, _fix(0, 0));
    await _push(a, _fix(50, 30));
    await _push(a, _fix(100, 60));
    await _push(a, _fix(400, 61)); // GPS jump: rejected
    final rec = a.state.read(recordingProvider);
    expect(rec.route.length, 3);
    expect(rec.distanceMeters, closeTo(100, 1));
    expect(find.text('0.10 km'), findsOneWidget);

    await a.key('record-pause');
    expect(find.text('Paused'), findsOneWidget);
    await _push(a, _fix(300, 120)); // ignored while paused
    await a.key('record-resume');
    await _push(a, _fix(310, 130));
    await _push(a, _fix(360, 160));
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
    expect(find.text('Campus walk'), findsWidgets);
    expect(find.text('0.15 km'), findsOneWidget);
    expect(a.state.read(recordingProvider).phase, RecordingPhase.idle);
  });

  testWidgets('Share an activity post on Community and give kudos', (t) async {
    final a = await LabApp.open(t, '/home', deviceView: true);
    await t.runAsync(
      () => a.state.read(activitiesRepositoryProvider).save(_sampleWalk()),
    );
    await t.pumpAndSettle();

    await a.go('/community');
    expect(find.text('No posts yet'), findsOneWidget);

    await a.key('new-post');
    await t.enterText(
      find.byKey(const Key('post-text')),
      'Morning campus walk',
    );
    await a.key('post-attach');
    await a.key('post-share');

    expect(find.text('Morning campus walk'), findsOneWidget);
    expect(find.text('Campus walk'), findsOneWidget);
    expect(find.text('2.40 km'), findsOneWidget);

    await a.tap(_kudos);
    expect(find.text('1 kudos'), findsOneWidget);
  });
}
