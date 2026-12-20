import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

List<String> titles(LabApp a) => [
  for (final r in a.notifications.scheduled) r.title,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('On start the phone gets the daily and habit reminders', (
    t,
  ) async {
    final a = await LabApp.open(t, '/home');
    // The sample data: the 19:00 daily reminder and three habits with times.
    expect(titles(a), [
      'Time to log today',
      'Stretch for 10 minutes',
      'Strength session',
      'Be in bed by 23:00',
    ]);
    final strength = a.notifications.scheduled[2];
    expect(strength.minutes, 18 * 60);
    expect(strength.weekdays, {1, 3, 5});
    expect(a.notifications.schedules, 1);

    // Ticking a habit changes nothing to schedule.
    await a.key('summary-habit-h2');
    expect(a.notifications.schedules, 1);
  });

  testWidgets('Settings: daily reminder off and on, and a test reminder', (
    t,
  ) async {
    final a = await LabApp.open(t, '/settings');
    await a.key('settings-reminder'); // off
    expect(titles(a), isNot(contains('Time to log today')));
    expect(a.notifications.requests, 0); // turning off asks nothing

    await a.key('settings-reminder'); // on again: asks first
    expect(a.notifications.requests, 1);
    expect(titles(a).first, 'Time to log today');

    await a.key('settings-test-reminder');
    expect(a.notifications.shown, ['Time to log today']);
  });

  testWidgets('Notifications refused: the user is told where to fix it', (
    t,
  ) async {
    final a = await LabApp.open(t, '/settings');
    a.notifications.allowed = false;
    await a.key('settings-test-reminder');
    expect(a.notifications.shown, isEmpty);
    expect(find.textContaining('Notifications are off'), findsOneWidget);
    await t.tap(find.text('Settings').last);
    await t.pumpAndSettle();
    expect(a.location.settingsOpened, 1);
  });

  testWidgets('A habit with a reminder asks for notifications', (t) async {
    final a = await LabApp.open(t, '/habits/edit');
    await a.type(find.byType(TextField), 'Evening walk');
    await a.textTap('Remind me');
    await a.key('save-habit');
    expect(a.notifications.requests, 1);
    expect(titles(a), contains('Evening walk'));
    expect(find.text('Habit saved'), findsOneWidget);
  });

  testWidgets('Starting a recording asks too, so its notification shows', (
    t,
  ) async {
    final a = await LabApp.open(t, '/record');
    a.notifications.allowed = false; // refused: recording starts anyway
    await a.key('record-start');
    expect(a.notifications.requests, 1);
    expect(find.text('Recording'), findsOneWidget);
  });
}
