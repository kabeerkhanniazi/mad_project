import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/community_repository.dart';

final communityRepositoryProvider = Provider<CommunityRepository>(
  (ref) => getIt<CommunityRepository>(),
);

/// The latest posts, newest first.
final feedProvider = StreamProvider<List<Post>>(
  (ref) => ref.watch(communityRepositoryProvider).watchFeed(),
);

/// Events and contests, soonest first.
final eventsProvider = StreamProvider<List<CommunityEvent>>(
  (ref) => ref.watch(communityRepositoryProvider).watchEvents(),
);

final commentsProvider = StreamProvider.autoDispose
    .family<List<Comment>, String>(
      (ref, postId) =>
          ref.watch(communityRepositoryProvider).watchComments(postId),
    );

final participantsProvider = StreamProvider.autoDispose
    .family<List<Participant>, String>(
      (ref, eventId) =>
          ref.watch(communityRepositoryProvider).watchParticipants(eventId),
    );
