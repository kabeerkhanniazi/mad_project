/// The Community tab: posts with kudos and comments, events to join, and
/// contests with a leaderboard.
library;

import 'activity.dart';

/// A recorded activity as shared in a post: its numbers and a light copy
/// of the route (60 points at most), enough to draw the shape.
class SharedActivity {
  const SharedActivity({
    required this.type,
    required this.title,
    required this.distanceMeters,
    required this.movingSeconds,
    this.route = const [],
  });

  factory SharedActivity.of(Activity a) => SharedActivity(
    type: a.type,
    title: a.title,
    distanceMeters: a.distanceMeters,
    movingSeconds: a.movingSeconds,
    route: thinRoute(a.route, 60),
  );

  final ActivityType type;
  final String title;
  final double distanceMeters;
  final int movingSeconds;
  final List<TrackPoint> route;

  int? get paceSeconds => paceFor(distanceMeters, movingSeconds);
}

/// Evenly spaced points, at most [max], keeping the first and the last.
List<TrackPoint> thinRoute(List<TrackPoint> route, int max) {
  if (route.length <= max) return route;
  final step = (route.length - 1) / (max - 1);
  return [for (var i = 0; i < max; i++) route[(i * step).round()]];
}

class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.kudos = const {},
    this.commentCount = 0,
    this.activity,
  });

  final String id, authorId, authorName, text;
  final DateTime createdAt;

  /// The ids of the users who gave kudos (Strava's word for a like).
  final Set<String> kudos;
  final int commentCount;
  final SharedActivity? activity;
}

class Comment {
  const Comment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
  });

  final String id, authorId, authorName, text;
  final DateTime createdAt;
}

enum EventKind { event, contest }

/// A meet-up (an event) or a distance challenge with a leaderboard (a
/// contest).
class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.place,
    required this.organizer,
    required this.startsAt,
    required this.endsAt,
    this.goalMeters,
    this.activityType,
    this.participantIds = const {},
  });

  final String id;
  final EventKind kind;
  final String title, description, place, organizer;
  final DateTime startsAt, endsAt;

  /// Contests: the distance to reach, and the activity that counts (null
  /// for any).
  final double? goalMeters;
  final ActivityType? activityType;
  final Set<String> participantIds;
}

class Participant {
  const Participant({
    required this.uid,
    required this.name,
    required this.progressMeters,
  });

  final String uid, name;

  /// Contests: the distance done so far.
  final double progressMeters;
}

/// Use case: the metres that count for [contest]: the user's activities of
/// its type, started between its start and its end.
double contestProgress(CommunityEvent contest, List<Activity> activities) =>
    activities
        .where(
          (a) =>
              (contest.activityType == null ||
                  a.type == contest.activityType) &&
              !a.startedAt.isBefore(contest.startsAt) &&
              a.startedAt.isBefore(contest.endsAt),
        )
        .fold(0.0, (sum, a) => sum + a.distanceMeters);
