import 'dart:io';

import 'package:fitness_habit_tracker/core/utils/format.dart';
import 'package:fitness_habit_tracker/presentation/providers/habits_providers.dart';
import 'package:fitness_habit_tracker/presentation/providers/settings_providers.dart';
import 'package:fitness_habit_tracker/presentation/widgets/design/activity_rings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  test('A ring fills towards its goal and stays full past it', () {
    const steps = RingValue(
      label: 'Steps',
      value: 6300,
      goal: 8000,
      color: Colors.green,
    );
    expect(steps.fraction, closeTo(0.7875, 1e-9));
    expect(steps.closed, isFalse);
    expect(steps.spoken, 'Steps 6,300 of 8,000');
    const over = RingValue(
      label: 'Move',
      value: 40,
      goal: 30,
      color: Colors.red,
    );
    expect(over.fraction, 1.0);
    expect(over.closed, isTrue);
    const none = RingValue(
      label: 'Habits',
      value: 2,
      goal: 0,
      color: Colors.cyan,
    );
    expect(none.fraction, 0.0);
  });

  test('Names become initials and dates read in full', () {
    expect(initials('Kabeer Khan'), 'KK');
    expect(initials('muzaffar'), 'M');
    expect(initials('Rafia  Naeem Khan'), 'RN');
    expect(initials('   '), '');
    expect(longDate(DateTime(2026, 12, 19)), 'Saturday 19 December');
  });

  testWidgets('Summary: the rings say their numbers; a habit ticks in place', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    final a = await LabApp.open(t, '/home', width: 360, height: 820);
    expect(
      find.bySemanticsLabel(
        RegExp(
          r'Active minutes \d+ of 30 minutes, Steps 6,300 of 8,000, '
          r'Habits \d+ of \d+ done',
        ),
      ),
      findsOneWidget,
    );
    final log = a.state.read(habitsProvider).requireValue;
    final habit = log.habits.firstWhere((h) => log.due(h, 0));
    final before = log.isDone(habit.id, 0);
    await a.key('summary-habit-${habit.id}');
    expect(
      a.state.read(habitsProvider).requireValue.isDone(habit.id, 0),
      !before,
    );
    semantics.dispose();
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Summary passes the accessibility checks in ${mode.name}', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      // Tall enough that the whole page shows: nothing clipped or under the tab bar.
      final a = await LabApp.open(t, '/home', width: 360, height: 1800);
      await a.state.read(settingsRepositoryProvider).update(theme: mode);
      // Let the stream deliver the setting and the theme animation finish.
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.pumpAndSettle();
      // Contrast is measured on the drawn pixels. Linux (the CI runner)
      // draws text with FreeType, a little differently from Windows,
      // where the colours were measured; so this check runs on Windows.
      if (Platform.isWindows) {
        await expectLater(t, meetsGuideline(textContrastGuideline));
      }
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  }
}
