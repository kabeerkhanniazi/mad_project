import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:fitness_habit_tracker/data/repositories/firestore_community_repository.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart' show FakeAuthRepository;

Activity walk({
  String id = 'a1',
  ActivityType type = ActivityType.walk,
  double meters = 2400,
  DateTime? at,
  int points = 200,
}) {
  final start = at ?? DateTime(2026, 12, 20, 7);
  return Activity(
    id: id,
    type: type,
    title: 'Campus walk',
    startedAt: start,
    movingSeconds: 1800,
    distanceMeters: meters,
    route: [
      for (var i = 0; i < points; i++)
        TrackPoint(33.68 + i / 10000, 73.04, start),
    ],
    createdAt: start,
  );
}

void main() {
  late FirestoreCommunityRepository repo;

  setUp(() {
    repo = FirestoreCommunityRepository(
      FakeFirebaseFirestore(),
      FakeAuthRepository(user: FakeAuthRepository.runner),
    );
  });

  Future<Post> onlyPost() async {
    await pumpEventQueue();
    return (await repo.watchFeed().first).single;
  }

  test('A post with an activity, kudos on and off, comments, delete', () async {
    expect(repo.myId, 'u-runner');
    await repo.addPost('  Good walk  ', activity: SharedActivity.of(walk()));
    var post = await onlyPost();
    expect(post.text, 'Good walk');
    expect(post.authorName, 'Sara Ahmed');
    expect(post.activity!.distanceMeters, 2400);
    expect(post.activity!.type, ActivityType.walk);
    expect(post.activity!.route, hasLength(60)); // thinned for sharing
    expect(post.activity!.route.last.lat, closeTo(33.68 + 199 / 10000, 1e-9));

    await repo.toggleKudos(post);
    post = await onlyPost();
    expect(post.kudos, {'u-runner'});
    await repo.toggleKudos(post);
    post = await onlyPost();
    expect(post.kudos, isEmpty);

    await repo.addComment(post.id, 'Nice one');
    await repo.addComment(post.id, 'Same time tomorrow?');
    await pumpEventQueue();
    final comments = await repo.watchComments(post.id).first;
    expect(comments.map((c) => c.text), ['Nice one', 'Same time tomorrow?']);
    expect((await onlyPost()).commentCount, 2);

    await repo.deletePost(post.id);
    await pumpEventQueue();
    expect(await repo.watchFeed().first, isEmpty);
  });

  test('The feed is newest first', () async {
    await repo.addPost('first');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repo.addPost('second');
    await pumpEventQueue();
    final feed = await repo.watchFeed().first;
    expect(feed.map((p) => p.text), ['second', 'first']);
  });

  test('Sample events and contests around a Sunday morning', () async {
    await repo.addSampleEvents(DateTime(2026, 12, 20, 10)); // Sunday 10:00
    await pumpEventQueue();
    final events = await repo.watchEvents().first;
    expect(events, hasLength(4));
    final run = events.firstWhere((e) => e.title == 'Sunday morning run');
    // Today's 07:00 is over: next Sunday.
    expect(run.startsAt, DateTime(2026, 12, 27, 7));
    expect(run.kind, EventKind.event);
    final hike = events.firstWhere((e) => e.title == 'Trail 3 hike');
    expect(hike.startsAt, DateTime(2026, 12, 26, 6, 30));
    final month = events.firstWhere((e) => e.title == 'Run 20 km this month');
    expect(month.kind, EventKind.contest);
    expect(
      (month.startsAt, month.endsAt),
      (DateTime(2026, 12), DateTime(2027, 1)),
    );
    expect(month.goalMeters, 20000);
    expect(month.activityType, ActivityType.run);
    final week = events.firstWhere((e) => e.title == 'Walk 15 km this week');
    expect(week.startsAt, DateTime(2026, 12, 14)); // that week's Monday
  });

  test('Join a contest, update the distance, leave again', () async {
    await repo.addSampleEvents(DateTime(2026, 12, 20, 10));
    await pumpEventQueue();
    final month = (await repo.watchEvents().first).firstWhere(
      (e) => e.kind == EventKind.contest && e.activityType == ActivityType.run,
    );
    await repo.join(month, progressMeters: 5000);
    await pumpEventQueue();
    var people = await repo.watchParticipants(month.id).first;
    expect(people.single.name, 'Sara Ahmed');
    expect(people.single.progressMeters, 5000);
    var joined = (await repo.watchEvents().first).firstWhere(
      (e) => e.id == month.id,
    );
    expect(joined.participantIds, {'u-runner'});

    await repo.updateProgress(month.id, 7500);
    await pumpEventQueue();
    people = await repo.watchParticipants(month.id).first;
    expect(people.single.progressMeters, 7500);

    await repo.leave(joined);
    await pumpEventQueue();
    expect(await repo.watchParticipants(month.id).first, isEmpty);
    joined = (await repo.watchEvents().first).firstWhere(
      (e) => e.id == month.id,
    );
    expect(joined.participantIds, isEmpty);
  });

  test('A refused write is reported, not lost', () async {
    final failures = <String>[];
    final sub = repo.failures().listen(failures.add);
    addTearDown(sub.cancel);
    final ghost = Post(
      id: 'deleted-already',
      authorId: 'x',
      authorName: 'X',
      text: '',
      createdAt: DateTime(2026),
    );
    await repo.toggleKudos(ghost);
    await pumpEventQueue();
    expect(failures.single, startsWith('Could not give kudos'));
  });

  test('Contest progress: its activity type, between its dates', () {
    final contest = CommunityEvent(
      id: 'c',
      kind: EventKind.contest,
      title: 'Run 20 km',
      description: '',
      place: '',
      organizer: '',
      startsAt: DateTime(2026, 12),
      endsAt: DateTime(2027, 1),
      goalMeters: 20000,
      activityType: ActivityType.run,
    );
    final activities = [
      walk(id: 'r1', type: ActivityType.run, meters: 5000),
      walk(id: 'r2', type: ActivityType.run, meters: 3000),
      walk(id: 'w', meters: 9000), // a walk: does not count
      walk(id: 'old', type: ActivityType.run, at: DateTime(2026, 11, 30)),
    ];
    expect(contestProgress(contest, activities), 8000);
    final any = CommunityEvent(
      id: 'a',
      kind: EventKind.contest,
      title: 'Move',
      description: '',
      place: '',
      organizer: '',
      startsAt: DateTime(2026, 12),
      endsAt: DateTime(2027, 1),
    );
    expect(contestProgress(any, activities), 17000);
  });

  test('A short route is shared whole', () {
    final short = walk(points: 10);
    expect(SharedActivity.of(short).route, hasLength(10));
    expect(SharedActivity.of(short).paceSeconds, isNotNull);
  });
}
