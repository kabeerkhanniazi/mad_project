import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_habit_tracker/presentation/providers/workouts_providers.dart';
import 'package:fitness_habit_tracker/presentation/providers/summary_providers.dart';
import '../support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  testWidgets(
    'Add, open by ID, edit, favourite, confirm deletion, undo, and swipe',
    (t) async {
      final a = await LabApp.open(t, '/home', width: 360);
      final oldWeek = a.state.read(weekSummaryProvider(0)).workouts;
      await a.textTap('Log past workout');
      await a.key('save-workout');
      expect(find.text('Please enter a title'), findsOneWidget);
      await a.type(a.field('Workout title'), '  Campus run  ');
      await a.textTap('Timed activity');
      await a.key('save-workout');
      expect(find.text('Enter 1 to 1,440 minutes'), findsOneWidget);
      await a.type(a.field('Duration (minutes)'), '25');
      await a.key('save-workout');
      expect(find.text('Saved'), findsOneWidget);
      final added = a.state.read(workoutsProvider).requireValue.first;
      expect(added.title, 'Campus run');
      expect(a.state.read(weekSummaryProvider(0)).workouts, oldWeek + 1);
      await a.textTap('Campus run');
      expect(find.text('25 minutes · Timed activity'), findsOneWidget);
      await a.textTap('Mark favourite');
      await a.tip('Edit workout');
      await a.type(a.field('Workout title'), 'Track intervals');
      await a.key('save-workout');
      expect(find.text('Track intervals'), findsOneWidget);
      expect(a.state.read(workoutsProvider).requireValue.first.id, added.id);
      expect(
        a.state.read(workoutsProvider).requireValue.first.favourite,
        isTrue,
      );
      await a.tip('Delete workout');
      await a.textTap('Cancel');
      expect(find.text('Workout detail'), findsOneWidget);
      await a.tip('Delete workout');
      await a.textTap('Delete');
      expect(
        a.state
            .read(workoutsProvider)
            .requireValue
            .any((w) => w.id == added.id),
        isFalse,
      );
      expect(a.state.read(weekSummaryProvider(0)).workouts, oldWeek);
      await a.textTap('Undo');
      expect(a.state.read(workoutsProvider).requireValue.first.id, added.id);

      final card = find.byKey(ValueKey('swipe-${added.id}'));
      for (final answer in ['Cancel', 'Delete']) {
        await a.see(card);
        await t.drag(card, const Offset(-300, 0));
        await t.pumpAndSettle();
        await a.textTap(answer);
      }
      expect(find.text('Track intervals'), findsNothing);
      await a.textTap('Undo');
      await a.textTap('View all workouts');
      await a.textTap('Favourites');
      expect(find.text('Track intervals'), findsOneWidget);
      expect(find.text('Push day'), findsNothing);
      await a.type(find.byKey(const Key('workout-search')), 'absent');
      expect(find.text('No matching workouts'), findsOneWidget);
      await a.type(find.byKey(const Key('workout-search')), 'TRACK');
      await a.tip('Remove favourite');
      expect(find.text('No matching workouts'), findsOneWidget);
      await a.textTap('Favourites');
      await a.type(find.byKey(const Key('workout-search')), 'Evening');
      await a.textTap('Evening run');
      expect(find.text('30 minutes · Timed activity'), findsOneWidget);
      await a.go('/workouts/unknown');
      expect(find.text('Workout not found'), findsOneWidget);
      await a.textTap('Back to Home');
      expect(find.text('Track intervals'), findsOneWidget);
    },
  );

  testWidgets(
    'Start, pause, change modes, pick date/time, exercise catalogue and manual sets',
    (t) async {
      final a = await LabApp.open(t, '/home');
      await a.textTap('Start workout');
      await a.textTap('Pause');
      await a.textTap('Resume');
      await a.textTap('Past workout');
      await a.textTap('Today');
      await a.textTap('OK');
      await a.tap(find.byIcon(Icons.schedule));
      await a.textTap('OK');
      await a.textTap('Live session');
      await a.type(a.field('Workout title'), 'Strength practice');
      await a.key('add-exercise');
      await a.type(find.byKey(const Key('exercise-search')), 'bench press');
      await a.textTap('Bench press');
      await a.textTap('View source');
      await a.textTap('Close');
      await a.key('add-to-workout');
      await a.key('save-workout');
      expect(find.text('Enter reps'), findsOneWidget);
      await a.type(a.field('Reps'), '8');
      await a.type(a.field('kg (optional)'), 'oops');
      await a.key('save-workout');
      expect(find.text('Enter a weight ≥ 0'), findsOneWidget);
      await a.type(a.field('kg (optional)'), '12,5');
      await a.tap(find.byType(Checkbox));
      await a.textTap('Add set');
      await a.tap(find.byTooltip('Remove set').last);
      await a.key('add-exercise');
      await a.key('manual-exercise');
      await a.textTap('Add to workout');
      expect(find.text('Enter an exercise name'), findsOneWidget);
      await a.type(
        find.byKey(const Key('manual-exercise-name')),
        'Wall slides',
      );
      await a.textTap('Add to workout');
      await a.type(a.field('Reps').last, '6');
      await a.tip(
        'Remove exercise',
      ); // remove the first exercise, leave the manual one
      await a.key('save-workout');
      final w = a.state.read(workoutsProvider).requireValue.first;
      expect(w.exercises.single.name, 'Wall slides');
      expect(w.exercises.single.sets.single.reps, 6);
      await a.textTap('Strength practice');
      expect(find.text('Wall slides'), findsOneWidget);
      await a.tip('Edit workout');
      await a.tip('Discard changes');
      await a.textTap('Cancel');
      await a.tip('Discard changes');
      await a.textTap('Discard');
      expect(find.text('Workout detail'), findsOneWidget);
    },
  );

  testWidgets('Catalogue lists, filters, grid and browse-to-log navigation', (
    t,
  ) async {
    final a = await LabApp.open(t, '/workouts', width: 360);
    await a.tip('Browse exercises');
    await a.tip('Equipment');
    await a.textTap('Barbell');
    await a.tip('Category');
    await a.textTap('Chest');
    await a.type(find.byKey(const Key('exercise-search')), 'NONE');
    expect(find.text('No exercises found'), findsOneWidget);
    await a.type(find.byKey(const Key('exercise-search')), 'bench');
    await a.key('toggle-grid');
    await a.key('toggle-grid');
    await a.tip('Equipment');
    await a.tap(find.widgetWithText(PopupMenuItem<String>, 'Any'));
    await a.tip('Category');
    await a.tap(find.widgetWithText(PopupMenuItem<String>, 'Any'));
    await a.textTap('Bench press');
    await a.key('add-to-workout');
    expect(find.text('Workout log'), findsOneWidget);
    expect(find.text('Bench press'), findsOneWidget);
    await a.key('add-exercise');
    await a.key('manual-exercise');
    await a.textTap('Cancel');
    await a.back();
    await a.tip('Discard changes');
    await a.textTap('Discard');
    expect(a.state.read(workoutsProvider).requireValue.length, 10);
  });
}
