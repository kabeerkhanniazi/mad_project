/// The Community tab (mockup 5), like Strava's: a feed of posts with kudos
/// and comments, events to join, and contests with a leaderboard. Shared
/// with every user through Firestore; it also opens offline from the copy
/// Firestore keeps on the phone.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/entities.dart';
import '../providers/activities_providers.dart';
import '../providers/community_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/design/large_title_page.dart';
import '../widgets/post_card.dart';
import '../widgets/status_view.dart';

enum _Section { feed, events, contests }

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  var _section = _Section.feed;
  StreamSubscription<String>? _failures;

  @override
  void initState() {
    super.initState();
    // A write the server refused (for example, rules not published).
    _failures = ref
        .read(communityRepositoryProvider)
        .failures()
        .listen((message) => mounted ? showSnack(context, message) : null);
  }

  @override
  void dispose() {
    _failures?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LargeTitlePage(
    title: 'Community',
    trailing: const SettingsAction(),
    children: [
      SegmentedButton<_Section>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: _Section.feed, label: Text('Feed')),
          ButtonSegment(value: _Section.events, label: Text('Events')),
          ButtonSegment(value: _Section.contests, label: Text('Contests')),
        ],
        selected: {_section},
        onSelectionChanged: (s) => setState(() => _section = s.first),
      ),
      const SizedBox(height: 16),
      switch (_section) {
        _Section.feed => const _Feed(),
        _Section.events => const _EventList(kind: EventKind.event),
        _Section.contests => const _EventList(kind: EventKind.contest),
      },
    ],
  );
}

class _Feed extends ConsumerWidget {
  const _Feed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            key: const Key('new-post'),
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Share a run, a walk or a thought'),
            onTap: () => showComposer(context),
          ),
        ),
        feed.when(
          loading: () => const LoadingView(label: 'Loading the feed'),
          error: (e, _) => LoadErrorView(
            what: 'the feed',
            error: e,
            onRetry: () => ref.invalidate(feedProvider),
          ),
          data: (posts) => posts.isEmpty
              ? const StatusView(
                  icon: Icons.forum_outlined,
                  title: 'No posts yet',
                  message: 'Share your latest activity to start the feed.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final post in posts)
                      PostCard(key: ValueKey(post.id), post: post),
                  ],
                ),
        ),
      ],
    );
  }
}

class _EventList extends ConsumerWidget {
  const _EventList({required this.kind});
  final EventKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    final contest = kind == EventKind.contest;
    return events.when(
      loading: () => const LoadingView(label: 'Loading events'),
      error: (e, _) => LoadErrorView(
        what: 'events',
        error: e,
        onRetry: () => ref.invalidate(eventsProvider),
      ),
      data: (all) {
        final now = DateTime.now();
        final list = [
          for (final e in all)
            if (e.kind == kind && e.endsAt.isAfter(now)) e,
        ];
        if (list.isEmpty) {
          return StatusView(
            icon: contest ? Icons.emoji_events_outlined : Icons.event,
            title: contest ? 'No contests running' : 'No upcoming events',
            message: 'Add two sample events and two contests to try them.',
            actionLabel: 'Add sample events',
            onAction: () => ref
                .read(communityRepositoryProvider)
                .addSampleEvents(DateTime.now()),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final e in list) EventCard(key: ValueKey(e.id), event: e),
          ],
        );
      },
    );
  }
}

/// "Sun 27 Dec at 07:00", or "1 Dec to 31 Dec" for a contest.
String eventWhen(CommunityEvent e) {
  final s = e.startsAt;
  if (e.kind == EventKind.contest) {
    final last = e.endsAt.subtract(const Duration(minutes: 1));
    return '${shortDate(s)} to ${shortDate(last)}';
  }
  return '${weekdayShort[s.weekday - 1]} ${shortDate(s)} at '
      '${formatMinutes(s.hour * 60 + s.minute)}';
}

/// "Goal 20 km of runs".
String contestGoal(CommunityEvent e) {
  final kind = e.activityType == null
      ? 'any activity'
      : '${e.activityType!.label.toLowerCase()}s';
  return 'Goal ${formatKm(e.goalMeters ?? 0)} km of $kind';
}

class EventCard extends ConsumerWidget {
  const EventCard({super.key, required this.event});
  final CommunityEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final e = event;
    final contest = e.kind == EventKind.contest;
    final repository = ref.read(communityRepositoryProvider);
    final joined = e.participantIds.contains(repository.myId);
    final activities = ref.watch(activitiesProvider).valueOrNull ?? const [];
    final done = contest ? contestProgress(e, activities) : 0.0;
    final goal = e.goalMeters ?? 0;
    final count = e.participantIds.length;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/community/events/${e.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    contest ? Icons.emoji_events : Icons.event,
                    color: contest ? p.gold : p.community,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(e.title, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(eventWhen(e), style: theme.textTheme.bodyMedium),
              Text(
                contest ? contestGoal(e) : e.place,
                style: theme.textTheme.bodySmall,
              ),
              if (contest && joined && goal > 0) ...[
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: (done / goal).clamp(0.0, 1.0),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: p.gold,
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatKm(done)} of ${formatKm(goal)} km',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      contest ? plural(count, 'participant') : '$count going',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  JoinButton(event: e, joined: joined, progressMeters: done),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class JoinButton extends ConsumerWidget {
  const JoinButton({
    super.key,
    required this.event,
    required this.joined,
    required this.progressMeters,
  });
  final CommunityEvent event;
  final bool joined;
  final double progressMeters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.read(communityRepositoryProvider);
    return joined
        ? OutlinedButton.icon(
            key: Key('leave-${event.id}'),
            onPressed: () => repository.leave(event),
            icon: const Icon(Icons.check),
            label: Text(event.kind == EventKind.contest ? 'Joined' : 'Going'),
          )
        : FilledButton(
            key: Key('join-${event.id}'),
            onPressed: () =>
                repository.join(event, progressMeters: progressMeters),
            child: const Text('Join'),
          );
  }
}
