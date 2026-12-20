import '../entities/entities.dart';

/// Shared with every user of the app (Firestore). Writes return at once:
/// the phone keeps them and sends them when it can, so the app also works
/// offline. A write the server refuses comes out of [failures].
abstract class CommunityRepository {
  /// The signed-in user's id, to tell your own posts and kudos.
  String? get myId;

  /// Why a write failed, in words for the user.
  Stream<String> failures();

  /// The latest 50 posts, newest first.
  Stream<List<Post>> watchFeed();

  Future<void> addPost(String text, {SharedActivity? activity});

  Future<void> deletePost(String postId);

  /// Gives kudos, or takes them back.
  Future<void> toggleKudos(Post post);

  /// Oldest first, like a conversation.
  Stream<List<Comment>> watchComments(String postId);

  Future<void> addComment(String postId, String text);

  /// Events and contests, soonest first.
  Stream<List<CommunityEvent>> watchEvents();

  /// For contests, the furthest first.
  Stream<List<Participant>> watchParticipants(String eventId);

  Future<void> join(CommunityEvent event, {double progressMeters = 0});

  Future<void> leave(CommunityEvent event);

  Future<void> updateProgress(String eventId, double meters);

  /// Two events and two contests around [now], for a new community.
  Future<void> addSampleEvents(DateTime now);
}
