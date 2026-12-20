import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/presentation/providers/activities_providers.dart';
import 'package:fitness_habit_tracker/presentation/screens/community_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

Activity recorded(ActivityType type, String title, double meters) {
  final start = DateTime.now().subtract(const Duration(hours: 1));
  return Activity(
    id: 'a-$title',
    type: type,
    title: title,
    startedAt: start,
    movingSeconds: 1500,
    distanceMeters: meters,
    route: [
      TrackPoint(33.6844, 73.0479, start),
      TrackPoint(33.6890, 73.0479, start.add(const Duration(minutes: 25))),
    ],
    createdAt: start,
  );
}

Future<void> save(LabApp a, Activity activity) async {
  await a.tester.runAsync(
    () => a.state.read(activitiesRepositoryProvider).save(activity),
  );
  await a.tester.pumpAndSettle();
}

final kudos = find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('kudos-'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('Share a walk, give kudos, comment, then delete the post', (
    t,
  ) async {
    final a = await LabApp.open(t, '/home', width: 360, height: 820);
    await save(a, recorded(ActivityType.walk, 'Campus walk', 2400));
    await a.tap(find.byType(NavigationDestination).at(3)); // Community
    expect(find.text('No posts yet'), findsOneWidget);

    await a.key('new-post');
    await a.key('post-share'); // nothing to share yet
    expect(find.text('Write something or attach an activity'), findsOneWidget);
    await t.enterText(find.byKey(const Key('post-text')), 'First walk');
    await a.key('post-attach');
    await a.key('post-share');
    expect(find.text('Shared to Community'), findsOneWidget);
    expect(find.text('First walk'), findsOneWidget);
    expect(find.text('Campus walk'), findsOneWidget); // the activity inside
    expect(find.text('2.40 km'), findsOneWidget);

    await a.tap(kudos);
    expect(find.text('1 kudos'), findsOneWidget);
    await a.tap(kudos);
    expect(find.text('Kudos'), findsOneWidget);

    await a.textTap('Comment');
    expect(find.text('No comments yet. Say well done!'), findsOneWidget);
    await t.enterText(find.byKey(const Key('comment-text')), 'Well done');
    await a.key('comment-send');
    expect(find.text('Well done'), findsOneWidget);
    expect(find.text('1 comment'), findsOneWidget);

    await a.tip('Delete post');
    await a.textTap('Delete');
    expect(find.text('No posts yet'), findsOneWidget);
  });

  testWidgets('Share from an activity screen', (t) async {
    final a = await LabApp.open(t, '/home', width: 360, height: 820);
    final ride = recorded(ActivityType.ride, 'Evening ride', 12500);
    await save(a, ride);
    await a.go('/activities/${ride.id}');
    await a.tip('Share to Community');
    await a.key('post-share'); // the ride is attached already
    await a.go('/community');
    expect(find.text('Evening ride'), findsOneWidget);
    expect(find.text('12.50 km'), findsOneWidget);
  });

  testWidgets('Events and contests: join, then the leaderboard', (t) async {
    final a = await LabApp.open(t, '/community', width: 360, height: 820);
    await save(a, recorded(ActivityType.run, 'Lunch run', 5000));

    await a.textTap('Events');
    expect(find.text('No upcoming events'), findsOneWidget);
    await a.textTap('Add sample events');
    expect(find.text('Sunday morning run'), findsOneWidget);
    expect(find.text('F-9 Park, Islamabad'), findsOneWidget);
    final runCard = find.widgetWithText(EventCard, 'Sunday morning run');
    await a.tap(find.descendant(of: runCard, matching: find.text('Join')));
    expect(
      find.descendant(of: runCard, matching: find.text('1 going')),
      findsOneWidget,
    );
    await a.textTap('Sunday morning run');
    expect(find.text('Sara Ahmed (you)'), findsOneWidget);
    expect(find.text('Organised by Campus Run Club'), findsOneWidget);
    await a.back();

    await a.textTap('Contests');
    final contest = find.widgetWithText(EventCard, 'Run 20 km this month');
    expect(
      find.descendant(
        of: contest,
        matching: find.text('Goal 20.00 km of runs'),
      ),
      findsOneWidget,
    );
    await a.tap(find.descendant(of: contest, matching: find.text('Join')));
    expect(
      find.descendant(of: contest, matching: find.text('5.00 of 20.00 km')),
      findsOneWidget,
    );
    await a.textTap('Run 20 km this month');
    expect(find.text('Leaderboard'), findsOneWidget);
    expect(find.text('Sara Ahmed (you)'), findsOneWidget);
    expect(find.text('5.00 km'), findsOneWidget);

    // Another run: opening the contest brings the leaderboard up to date.
    await a.back();
    await save(a, recorded(ActivityType.run, 'Evening run', 3000));
    await a.textTap('Run 20 km this month');
    await t.pumpAndSettle();
    expect(find.text('8.00 km'), findsOneWidget);

    await a.tap(find.text('Joined'));
    expect(find.text('Nobody yet. Be the first.'), findsOneWidget);
  });
}
