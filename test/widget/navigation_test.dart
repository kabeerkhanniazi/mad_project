import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/core/utils/format.dart';
import 'package:fitness_habit_tracker/presentation/providers/settings_providers.dart';
import 'package:fitness_habit_tracker/presentation/providers/workouts_providers.dart';
import '../support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  testWidgets(
    'Dashboard shortcuts, each settings icon, result fallback and missing records',
    (t) async {
      final a = await LabApp.open(t, '/home', width: 360);
      await a.textTap('6,300 steps');
      expect(find.text('Steps & goal'), findsOneWidget);
      await a.back();
      await a.tap(find.textContaining('Habits:'));
      expect(find.text('Add habit'), findsOneWidget);
      for (final i in [2, 3, 1, 0]) {
        await a.tap(find.byType(NavigationDestination).at(i));
        await a.tip('Settings');
        expect(find.text('Settings & profile'), findsOneWidget);
        if (i == 0) {
          await a.textTap('Display name');
          await a.textTap('Cancel');
          await a.textTap('Theme');
          await a.back();
          await a.key('settings-reminder');
        }
        await a.back();
      }
      expect(a.state.read(settingsProvider).dailyReminder, isFalse);
      expect(find.textContaining('Daily reminder ·'), findsNothing);
      await a.go('/workouts/log?id=missing');
      await a.textTap('Back to Home');
      await a.go('/habits/edit?id=missing');
      await a.textTap('Back to habits');
      expect(find.text('Add habit'), findsOneWidget);
      await a.go('/exercises/missing');
      await a.textTap('Back to exercises');
      expect(find.text('Find an exercise'), findsOneWidget);
      await a.go('/exercises/e4');
      await a.key('add-to-workout');
      expect(find.text('Pull-up'), findsOneWidget);
      await a.go('/result/unknown');
      await a.textTap('Back to Home');
      await a.textTap('Leg day');
      expect(find.text('Squat'), findsOneWidget);
      await a.textTap('Mark favourite');
      await a.textTap('Remove favourite');
      expect(
        a.state
            .read(workoutsProvider)
            .requireValue
            .firstWhere((w) => w.id == 'w3')
            .favourite,
        isFalse,
      );
    },
  );

  testWidgets(
    'The chosen calendar date and clock time are saved in the record',
    (t) async {
      final a = await LabApp.open(t, '/workouts/log?mode=past');
      await a.type(a.field('Workout title'), 'Afternoon walk');
      await a.textTap('Today');
      await a.textTap('Cancel');
      await a.textTap('Today');
      await a.tip('Switch to input');
      final day = dateDaysAgo(2);
      final input = find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(TextField),
      );
      await a.type(input, '${day.month}/${day.day}/${day.year}');
      await a.textTap('OK');
      expect(find.text(dayLabel(2)), findsOneWidget);
      await a.tap(find.byIcon(Icons.schedule));
      await a.textTap('Cancel');
      await a.tap(find.byIcon(Icons.schedule));
      await a.tip('Switch to text input mode');
      final timeFields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      await t.enterText(timeFields.at(0), '4');
      await t.enterText(timeFields.at(1), '35');
      await t.pump();
      await a.textTap('PM');
      await a.textTap('OK');
      await a.key('save-workout');
      final w = a.state.read(workoutsProvider).requireValue.first;
      expect(w.daysAgo, 2);
      expect(w.startMinutes, 16 * 60 + 35);
    },
  );
}
