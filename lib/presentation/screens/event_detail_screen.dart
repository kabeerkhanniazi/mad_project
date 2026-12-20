import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/entities.dart';
import '../providers/activities_providers.dart';
import '../providers/community_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/design/inset_group.dart';
import '../widgets/post_card.dart';
import '../widgets/screen_body.dart';
import '../widgets/status_view.dart';
import 'community_screen.dart';

/// An event and who is going, or a contest and its leaderboard.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  /// The progress last sent, so it is sent once per change.
  double? _sent;

  /// A contest's distance comes from the activities on this phone. When it
  /// differs from the leaderboard, the leaderboard is brought up to date.
  void _syncProgress(CommunityEvent e, double done, List<Participant> people) {
    final me = ref.read(communityRepositoryProvider).myId;
    final mine = people.where((p) => p.uid == me).firstOrNull;
    if (mine == null || (mine.progressMeters - done).abs() < 1) return;
    if (_sent == done) return;
    _sent = done;
    ref.read(communityRepositoryProvider).updateProgress(e.id, done);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final events = ref.watch(eventsProvider);
    final e = events.valueOrNull?.where((x) => x.id == widget.id).firstOrNull;
    if (e == null) {
      return AppPage(
        appBar: AppBar(title: const Text('Event')),
        body: events.isLoading
            ? const LoadingView(label: 'Loading the event')
            : StatusView(
                icon: Icons.event_busy,
                title: 'Event not found',
                message: 'It may have been removed.',
                actionLabel: 'Back to Community',
                onAction: () => backOr(context, '/community'),
              ),
      );
    }
    final contest = e.kind == EventKind.contest;
    final me = ref.read(communityRepositoryProvider).myId;
    final joined = e.participantIds.contains(me);
    final activities = ref.watch(activitiesProvider).valueOrNull ?? const [];
    final done = contest ? contestProgress(e, activities) : 0.0;
    final goal = e.goalMeters ?? 0;
    final people =
        ref.watch(participantsProvider(e.id)).valueOrNull ??
        const <Participant>[];
    if (contest && joined) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? _syncProgress(e, done, people) : null,
      );
    }
    return AppPage(
      appBar: AppBar(title: Text(contest ? 'Contest' : 'Event')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(e.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(eventWhen(e), style: theme.textTheme.titleSmall),
          Text(
            contest ? contestGoal(e) : e.place,
            style: theme.textTheme.bodyMedium,
          ),
          if (e.organizer.isNotEmpty)
            Text(
              'Organised by ${e.organizer}',
              style: theme.textTheme.bodySmall,
            ),
          const SizedBox(height: 12),
          Text(e.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: JoinButton(event: e, joined: joined, progressMeters: done),
          ),
          GroupHeader(
            contest ? 'Leaderboard' : 'Going',
            trailing: Text(
              contest
                  ? plural(people.length, 'participant')
                  : '${people.length} going',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          if (people.isEmpty)
            Text('Nobody yet. Be the first.', style: theme.textTheme.bodyMedium)
          else
            InsetGroup(
              indent: 72,
              children: [
                for (final (i, person) in people.indexed)
                  ListTile(
                    leading: contest
                        ? CircleAvatar(
                            backgroundColor: i == 0 ? p.gold : p.fill,
                            foregroundColor: i == 0 ? Colors.black : p.label,
                            child: Text('${i + 1}'),
                          )
                        : Avatar(name: person.name),
                    title: Text(
                      person.uid == me ? '${person.name} (you)' : person.name,
                    ),
                    subtitle: contest && goal > 0
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: LinearProgressIndicator(
                              value: (person.progressMeters / goal).clamp(
                                0.0,
                                1.0,
                              ),
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                              color: p.gold,
                            ),
                          )
                        : null,
                    trailing: contest
                        ? Text(
                            '${formatKm(person.progressMeters)} km',
                            style: theme.textTheme.titleSmall,
                          )
                        : null,
                  ),
              ],
            ),
          if (contest) ...[
            const SizedBox(height: 12),
            Text(
              'Your distance comes from the activities you record. It updates '
              'here when you open the contest.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
