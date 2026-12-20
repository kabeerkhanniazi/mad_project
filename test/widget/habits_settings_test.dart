import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/presentation/providers/habits_providers.dart';
import 'package:fitness_habit_tracker/presentation/providers/settings_providers.dart';
import 'package:fitness_habit_tracker/presentation/providers/summary_providers.dart';
import 'package:fitness_habit_tracker/presentation/providers/workouts_providers.dart';
import '../support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  testWidgets('Create an account, validate login and ask for a reset link', (
    t,
  ) async {
    final a = await LabApp.open(t, '/', signedIn: false);
    await a.textTap('Get started');
    await a.key('login-submit');
    expect(find.text('Enter a name to show in the app'), findsOneWidget);
    await a.type(find.byKey(const Key('login-name')), 'Lab user');
    await a.type(find.byKey(const Key('login-email')), 'bad');
    await a.type(find.byKey(const Key('login-password')), '123');
    await a.type(find.byKey(const Key('login-confirm')), '456');
    await a.key('login-submit');
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
    await a.type(find.byKey(const Key('login-email')), 'runner@example.com');
    await a.type(find.byKey(const Key('login-password')), 'runner1');
    await a.type(find.byKey(const Key('login-confirm')), 'runner1');
    await a.key('login-submit');
    expect(find.text('Today'), findsOneWidget);
    expect(a.state.read(settingsProvider).name, 'Lab user');
    await a.tip('Settings');
    await a.key('sign-out');
    await a.textTap('I already have an account');
    await a.textTap('Forgot password?');
    await a.textTap('Cancel');
    await a.textTap('Forgot password?');
    await a.textTap('Send reset link');
    expect(find.text('Enter your email'), findsOneWidget);
    await a.type(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'runner@example.com',
    );
    await a.textTap('Send reset link');
    expect(find.textContaining('a reset link is on its way'), findsOneWidget);
    expect(a.auth.resetRequests, ['runner@example.com']);
    await a.textTap('Create account');
    await a.tap(find.text('Sign in').first);
    await a.type(find.byKey(const Key('login-email')), 'runner@example.com');
    await a.type(find.byKey(const Key('login-password')), 'runner1');
    await a.key('login-submit');
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('Create, validate, edit, schedule, complete and archive a habit', (
    t,
  ) async {
    final a = await LabApp.open(t, '/habits');
    await a.tip('Previous day');
    expect(find.text('Yesterday'), findsOneWidget);
    await a.tip('Next day');
    final old = a.state.read(weekSummaryProvider(0)).habitsDone;
    final ticked = a.state.read(habitsProvider).requireValue.isDone('h1', 0);
    await a.key('habit-check-h1');
    expect(
      a.state.read(weekSummaryProvider(0)).habitsDone,
      old + (ticked ? -1 : 1),
    );
    await a.key('add-habit');
    await a.key('save-habit');
    expect(find.text('Give the habit a name'), findsOneWidget);
    for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      await a.tip(day);
    }
    await a.key('save-habit');
    expect(find.text('Choose at least one day'), findsOneWidget);
    await a.textTap('Fitness template');
    await a.textTap('Drink water with every meal');
    await a.textTap('Custom');
    await a.type(find.byKey(const Key('habit-name')), 'Read for class');
    await a.textTap('Remind me');
    await a.tap(find.textContaining('Reminder time:'));
    await a.textTap('OK');
    await a.key('save-habit');
    final h = a.state.read(habitsProvider).requireValue.habits.first;
    expect(h.name, 'Read for class');
    expect(h.reminderMinutes, isNotNull);
    await a.key('habit-check-${h.id}');
    final card = find.byKey(ValueKey(h.id));
    await a.tap(find.descendant(of: card, matching: find.text('Edit')));
    expect(a.state.read(habitsProvider).requireValue.isDone(h.id, 0), isTrue);
    await a.type(find.byKey(const Key('habit-name')), 'Read one chapter');
    await a.key('save-habit');
    await a.tap(find.descendant(of: card, matching: find.text('Edit')));
    await a.textTap('Archive habit');
    await a.textTap('Cancel');
    await a.textTap('Archive habit');
    await a.textTap('Archive');
    expect(find.text('Read one chapter'), findsNothing);
    expect(
      a.state.read(habitsProvider).requireValue.habits.first.archived,
      isTrue,
    );
    // Archive a seeded habit to check visibility and its old ticks on a past day.
    await a.tap(
      find.descendant(
        of: find.byKey(const ValueKey('h1')),
        matching: find.text('Edit'),
      ),
    );
    await a.textTap('Archive habit');
    await a.textTap('Archive');
    await a.tip('Previous day');
    expect(find.text('Drink water with every meal'), findsOneWidget);
    expect(a.state.read(habitsProvider).requireValue.isDone('h1', 1), isTrue);
  });

  testWidgets(
    'Preferences, simulated steps, progress, week navigation and results',
    (t) async {
      final a = await LabApp.open(t, '/home');
      await a.textTap('This week');
      await a.tip('Later week');
      expect(find.text('This week so far'), findsOneWidget);
      for (int i = 0; i < 3; i++) {
        await a.tip('Earlier week');
      }
      expect(find.text('Comparison not available yet'), findsOneWidget);
      await a.back();
      await a.tip('Settings');
      await a.textTap('Display name');
      await a.type(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        '',
      );
      await a.textTap('Save');
      expect(find.text('Enter a display name'), findsOneWidget);
      await a.type(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Taylor',
      );
      await a.textTap('Save');
      await a.textTap('Weekly workout target');
      await a.textTap('5 sessions');
      expect(a.state.read(weekSummaryProvider(0)).workoutTarget, 5);
      await a.textTap('Daily step goal');
      await a.type(find.byKey(const Key('step-goal')), '5');
      await a.textTap('Save goal');
      expect(find.textContaining('Enter a goal between'), findsOneWidget);
      await a.type(find.byKey(const Key('step-goal')), '6500');
      await a.textTap('Save goal');
      expect(a.state.read(settingsProvider).stepGoal, 6500);
      await a.textTap('Turn off step tracking');
      expect(find.text('Step tracking is off'), findsOneWidget);
      await a.textTap('Continue without tracking');
      // Further down the Settings list since the Devices section.
      await a.see(find.text('Step tracking: off'));
      expect(find.text('Step tracking: off'), findsOneWidget);
      await a.textTap('Step tracking: off');
      await a.key('enable-steps');
      await a.back();
      expect(find.text('Step tracking: on'), findsOneWidget);
      await a.key('settings-reminder');
      expect(find.text('Reminder time'), findsNothing);
      await a.key('settings-reminder');
      await a.textTap('Reminder time');
      await a.textTap('OK');
      await a.textTap('Theme');
      await a.textTap('Dark');
      expect(
        Theme.of(t.element(find.byType(AppBar).last)).brightness,
        Brightness.dark,
      );
      await a.textTap('Theme');
      await a.textTap('Light');
      await a.textTap('Theme');
      await a.textTap('Same as the phone');
      for (final name in ['Success screen', 'Empty screen', 'Error screen']) {
        await a.textTap(name);
        await a.textTap('Back to Home');
        await a.tip('Settings');
      }
      await a.back();
      await a.tap(find.byType(NavigationDestination).at(4));
      await a.textTap('This month');
      await a.textTap('This week');
      await a.textTap('Open weekly summary');
      await a.back();
      await a.tap(find.textContaining('Habits:').first);
      expect(find.text('Add habit'), findsOneWidget);
      await a.tap(find.byType(NavigationDestination).at(4));
      await a.tap(find.textContaining('Workouts:').first);
      expect(find.text('History'), findsOneWidget);
      await a.tap(find.textContaining('Weekly target:'));
      expect(find.text('Settings & profile'), findsOneWidget);
    },
  );

  testWidgets(
    'Clear demo data validates, shows empty screens, and a new launch restores seeds',
    (t) async {
      final a = await LabApp.open(t, '/settings');
      await a.textTap('Clear demo data');
      await a.textTap('Cancel');
      await a.textTap('Clear demo data');
      await a.textTap('Delete everything');
      expect(find.text('Type DELETE to confirm'), findsOneWidget);
      await a.type(a.field('Confirmation'), 'DELETE');
      await a.textTap('Delete everything');
      expect(find.text('Get started'), findsOneWidget);
      await a.go('/home');
      expect(find.text('No workouts yet'), findsOneWidget);
      await a.go('/workouts');
      expect(find.text('No workouts yet'), findsOneWidget);
      await a.go('/habits');
      expect(find.text('No habits yet'), findsOneWidget);
      await a.go('/summary');
      expect(find.text('Nothing recorded in this week'), findsOneWidget);
      await a.go('/progress');
      await a.textTap('Set up step tracking');
      await a.key('enable-steps');
      expect(find.text('No steps recorded yet'), findsOneWidget);
      final fresh = await LabApp.open(t, '/home');
      expect(fresh.state.read(workoutsProvider).requireValue.length, 10);
      expect(fresh.state.read(habitsProvider).requireValue.habits.length, 6);
      expect(fresh.state.read(settingsProvider).stepGoal, 8000);
    },
  );
}
