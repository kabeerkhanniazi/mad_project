import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/presentation/providers/settings_providers.dart';
import 'package:fitness_habit_tracker/presentation/widgets/workout_card.dart';
import '../support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  const routes = [
    '/',
    '/login',
    '/login?mode=create',
    '/home',
    '/workouts',
    '/workouts/w1',
    '/workouts/w2',
    '/workouts/missing',
    '/workouts/log?mode=past',
    '/workouts/log?mode=live',
    '/workouts/log?id=w1',
    '/workouts/log?id=missing',
    '/exercises',
    '/exercises?pick=true',
    '/exercises/e1',
    '/exercises/missing',
    '/habits',
    '/habits/edit',
    '/habits/edit?id=h2',
    '/habits/edit?id=missing',
    '/steps',
    '/watch',
    '/heart/camera',
    '/community',
    '/community/posts/missing',
    '/community/events/missing',
    '/progress',
    '/summary',
    '/settings',
    '/result/success',
    '/result/empty',
    '/result/error',
  ];
  for (final width in [360, 600, 1000]) {
    testWidgets('All 15 screens fit at $width logical pixels in both themes', (
      t,
    ) async {
      final a = await LabApp.open(t, '/', width: width.toDouble(), height: 800);
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await a.state.read(settingsRepositoryProvider).update(theme: mode);
        for (final path in routes) {
          await a.go(path);
          expect(t.takeException(), isNull, reason: '$path ($width, $mode)');
          final lists = find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          );
          if (lists.evaluate().isNotEmpty) {
            final pos = t.state<ScrollableState>(lists.first).position;
            for (double y = 0; y < pos.maxScrollExtent; y += 500) {
              pos.jumpTo(y);
              await t.pump();
              expect(t.takeException(), isNull, reason: '$path at $y');
            }
            pos.jumpTo(pos.maxScrollExtent);
            await t.pump();
            expect(t.takeException(), isNull, reason: '$path bottom');
            pos.jumpTo(0);
            await t.pump();
          }
          expect(find.byType(AppBar), findsOneWidget, reason: path);
          if (path == '/home') {
            final cards = find.byType(WorkoutCard);
            final first = t.getTopLeft(cards.at(0));
            final second = t.getTopLeft(cards.at(1));
            final third = t.getTopLeft(cards.at(2));
            if (width == 360) {
              expect(second.dy, greaterThan(first.dy));
            }
            if (width >= 600) {
              expect(second.dy, first.dy);
            }
            if (width == 600) {
              expect(third.dy, greaterThan(first.dy));
            }
            if (width == 1000) {
              expect(third.dy, first.dy);
            }
          }
        }
      }
    });
  }

  testWidgets('Phone forms scroll with the keyboard open', (t) async {
    final a = await LabApp.open(
      t,
      '/login?mode=create',
      width: 360,
      height: 700,
    );
    t.view.viewInsets = const FakeViewPadding(bottom: 285);
    addTearDown(t.view.resetViewInsets);
    for (final (path, lastField) in [
      ('/login?mode=create', 'Confirm password'),
      ('/workouts/log?mode=past', 'Duration (minutes, optional)'),
      ('/habits/edit', 'Habit name'),
      ('/steps', 'Daily step goal'),
    ]) {
      await a.go(path);
      final field = a.field(lastField);
      await a.see(field);
      await t.showKeyboard(field);
      await t.pumpAndSettle();
      expect(t.getRect(field).bottom, lessThanOrEqualTo(416), reason: path);
      expect(t.takeException(), isNull);
    }
  });
}
