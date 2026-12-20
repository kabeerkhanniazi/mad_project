/// The Community in Cloud Firestore:
///   posts/{postId}                  text, author, kudos (user ids), shared activity
///   posts/{postId}/comments/{id}    the conversation under a post
///   events/{eventId}                events and contests, participantIds
///   events/{eventId}/participants/{uid}   name and contest progress
/// firestore.rules decides who may write what.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/community_repository.dart';

typedef Json = Map<String, dynamic>;

class FirestoreCommunityRepository implements CommunityRepository {
  FirestoreCommunityRepository(this._db, this._auth);
  final FirebaseFirestore _db;
  final AuthRepository _auth;
  final _failures = StreamController<String>.broadcast();

  CollectionReference<Json> get _posts => _db.collection('posts');
  CollectionReference<Json> get _events => _db.collection('events');

  AppUser get _me =>
      _auth.currentUser ?? (throw StateError('Signed out')); // guarded route

  /// The name others see: the account name, else the start of the email.
  static String _name(AppUser u) => u.displayName.trim().isNotEmpty
      ? u.displayName.trim()
      : u.email.split('@').first;

  @override
  String? get myId => _auth.currentUser?.uid;

  @override
  Stream<String> failures() => _failures.stream;

  /// Firestore keeps a write on the phone and sends it when it can. Its
  /// Future only ends when the server answers, which never happens
  /// offline, so nobody waits for it; a refusal is reported instead.
  void _send(Future<void> write, String what) => unawaited(
    write.catchError((Object e) {
      final denied = e is FirebaseException && e.code == 'permission-denied';
      _failures.add(
        denied
            ? 'Could not $what: the server refused it. Are the Firestore rules '
                  'published?'
            : 'Could not $what: $e',
      );
    }),
  );

  // ===================================================================== posts

  @override
  Stream<List<Post>> watchFeed() => _posts
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => [for (final d in s.docs) _post(d.id, d.data())]);

  @override
  Future<void> addPost(String text, {SharedActivity? activity}) async {
    final me = _me;
    _send(
      _posts.add({
        'authorId': me.uid,
        'authorName': _name(me),
        'text': text.trim(),
        // The phone's clock, so the post sorts at once, even offline.
        'createdAt': Timestamp.now(),
        'kudos': <String>[],
        'commentCount': 0,
        if (activity != null) 'activity': _activityJson(activity),
      }),
      'share the post',
    );
  }

  @override
  Future<void> deletePost(String postId) async =>
      _send(_posts.doc(postId).delete(), 'delete the post');

  @override
  Future<void> toggleKudos(Post post) async {
    final uid = _me.uid;
    _send(
      _posts.doc(post.id).update({
        'kudos': post.kudos.contains(uid)
            ? FieldValue.arrayRemove([uid])
            : FieldValue.arrayUnion([uid]),
      }),
      'give kudos',
    );
  }

  @override
  Stream<List<Comment>> watchComments(String postId) => _posts
      .doc(postId)
      .collection('comments')
      .orderBy('createdAt')
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            Comment(
              id: d.id,
              authorId: d['authorId'] as String,
              authorName: d['authorName'] as String,
              text: d['text'] as String,
              createdAt: _time(d.data()['createdAt']),
            ),
        ],
      );

  @override
  Future<void> addComment(String postId, String text) async {
    final me = _me;
    // Both or neither: the comment, and one more on the post's count.
    final batch = _db.batch()
      ..set(_posts.doc(postId).collection('comments').doc(), {
        'authorId': me.uid,
        'authorName': _name(me),
        'text': text.trim(),
        'createdAt': Timestamp.now(),
      })
      ..update(_posts.doc(postId), {'commentCount': FieldValue.increment(1)});
    _send(batch.commit(), 'add the comment');
  }

  // ==================================================== events and contests

  @override
  Stream<List<CommunityEvent>> watchEvents() => _events
      .orderBy('startsAt')
      .snapshots()
      .map((s) => [for (final d in s.docs) _event(d.id, d.data())]);

  @override
  Stream<List<Participant>> watchParticipants(String eventId) => _events
      .doc(eventId)
      .collection('participants')
      .orderBy('progressMeters', descending: true)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            Participant(
              uid: d.id,
              name: d['name'] as String,
              progressMeters: (d['progressMeters'] as num).toDouble(),
            ),
        ],
      );

  @override
  Future<void> join(CommunityEvent event, {double progressMeters = 0}) async {
    final me = _me;
    final batch = _db.batch()
      ..update(_events.doc(event.id), {
        'participantIds': FieldValue.arrayUnion([me.uid]),
      })
      ..set(_events.doc(event.id).collection('participants').doc(me.uid), {
        'name': _name(me),
        'progressMeters': progressMeters,
        'joinedAt': Timestamp.now(),
      });
    _send(batch.commit(), 'join');
  }

  @override
  Future<void> leave(CommunityEvent event) async {
    final uid = _me.uid;
    final batch = _db.batch()
      ..update(_events.doc(event.id), {
        'participantIds': FieldValue.arrayRemove([uid]),
      })
      ..delete(_events.doc(event.id).collection('participants').doc(uid));
    _send(batch.commit(), 'leave');
  }

  @override
  Future<void> updateProgress(String eventId, double meters) async => _send(
    _events.doc(eventId).collection('participants').doc(_me.uid).update({
      'progressMeters': meters,
    }),
    'update your progress',
  );

  @override
  Future<void> addSampleEvents(DateTime now) async {
    final uid = _me.uid;
    final day = DateTime(now.year, now.month, now.day);
    // The next [weekday] at [hour]:[minute] that is still ahead.
    DateTime next(int weekday, int hour, int minute) {
      for (var add = 0; ; add++) {
        final t = DateTime(day.year, day.month, day.day + add, hour, minute);
        if (t.weekday == weekday && t.isAfter(now)) return t;
      }
    }

    final monday = DateTime(day.year, day.month, day.day - day.weekday + 1);
    final sunday = next(DateTime.sunday, 7, 0);
    final saturday = next(DateTime.saturday, 6, 30);
    final samples = <Json>[
      {
        'kind': 'event',
        'title': 'Sunday morning run',
        'description': 'An easy 5 km at a talking pace. Every level welcome.',
        'place': 'F-9 Park, Islamabad',
        'startsAt': sunday,
        'endsAt': sunday.add(const Duration(minutes: 90)),
      },
      {
        'kind': 'event',
        'title': 'Trail 3 hike',
        'description':
            'Up to the viewpoint and back, about two hours. '
            'Bring water.',
        'place': 'Margalla Hills, Trail 3',
        'startsAt': saturday,
        'endsAt': saturday.add(const Duration(hours: 2, minutes: 30)),
      },
      {
        'kind': 'contest',
        'title': 'Run 20 km this month',
        'description': 'Every run you record this month counts.',
        'place': 'Anywhere',
        'startsAt': DateTime(now.year, now.month),
        'endsAt': DateTime(now.year, now.month + 1),
        'goalMeters': 20000,
        'activityType': ActivityType.run.name,
      },
      {
        'kind': 'contest',
        'title': 'Walk 15 km this week',
        'description': 'Walks from Monday to Sunday count.',
        'place': 'Anywhere',
        'startsAt': monday,
        'endsAt': monday.add(const Duration(days: 7)),
        'goalMeters': 15000,
        'activityType': ActivityType.walk.name,
      },
    ];
    final batch = _db.batch();
    for (final e in samples) {
      batch.set(_events.doc(), {
        ...e,
        'startsAt': Timestamp.fromDate(e['startsAt'] as DateTime),
        'endsAt': Timestamp.fromDate(e['endsAt'] as DateTime),
        'organizer': 'Campus Run Club',
        'createdBy': uid,
        'participantIds': <String>[],
      });
    }
    _send(batch.commit(), 'add the sample events');
  }

  // ================================================================ mapping

  static DateTime _time(Object? v) =>
      v is Timestamp ? v.toDate() : DateTime.now();

  static Post _post(String id, Json d) => Post(
    id: id,
    authorId: d['authorId'] as String,
    authorName: d['authorName'] as String,
    text: d['text'] as String? ?? '',
    createdAt: _time(d['createdAt']),
    kudos: {...(d['kudos'] as List? ?? const []).cast<String>()},
    commentCount: (d['commentCount'] as num?)?.toInt() ?? 0,
    activity: d['activity'] is Map
        ? _activity((d['activity'] as Map).cast<String, dynamic>())
        : null,
  );

  /// The route as one flat list of numbers: [lat, lng, lat, lng, ...].
  static Json _activityJson(SharedActivity a) => {
    'type': a.type.name,
    'title': a.title,
    'distanceMeters': a.distanceMeters,
    'movingSeconds': a.movingSeconds,
    'route': [
      for (final p in a.route) ...[p.lat, p.lng],
    ],
  };

  static SharedActivity _activity(Json d) {
    final flat = [
      for (final v in d['route'] as List? ?? const []) (v as num).toDouble(),
    ];
    final origin = DateTime.fromMillisecondsSinceEpoch(0);
    return SharedActivity(
      type: ActivityType.values.byName(d['type'] as String),
      title: d['title'] as String,
      distanceMeters: (d['distanceMeters'] as num).toDouble(),
      movingSeconds: (d['movingSeconds'] as num).toInt(),
      route: [
        for (var i = 0; i + 1 < flat.length; i += 2)
          TrackPoint(flat[i], flat[i + 1], origin),
      ],
    );
  }

  static CommunityEvent _event(String id, Json d) => CommunityEvent(
    id: id,
    kind: d['kind'] == 'contest' ? EventKind.contest : EventKind.event,
    title: d['title'] as String,
    description: d['description'] as String? ?? '',
    place: d['place'] as String? ?? '',
    organizer: d['organizer'] as String? ?? '',
    startsAt: _time(d['startsAt']),
    endsAt: _time(d['endsAt']),
    goalMeters: (d['goalMeters'] as num?)?.toDouble(),
    activityType: d['activityType'] == null
        ? null
        : ActivityType.values.byName(d['activityType'] as String),
    participantIds: {
      ...(d['participantIds'] as List? ?? const []).cast<String>(),
    },
  );
}
