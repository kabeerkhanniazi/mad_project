/// A post in the Community feed, and the sheet for writing one.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/entities.dart';
import '../providers/activities_providers.dart';
import '../providers/community_providers.dart';
import 'activity_card.dart';

class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post, this.openable = true});
  final Post post;

  /// False on the post's own screen.
  final bool openable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final repository = ref.read(communityRepositoryProvider);
    final mine = post.kudos.contains(repository.myId);
    final kudos = post.kudos.length;
    void open() => context.push('/community/posts/${post.id}');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: openable ? open : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Avatar(name: post.authorName),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.authorName,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          timeAgo(post.createdAt),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (post.text.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(post.text, style: theme.textTheme.bodyLarge),
              ],
              if (post.activity != null) ...[
                const SizedBox(height: 12),
                SharedActivityBlock(activity: post.activity!),
              ],
              const SizedBox(height: 4),
              Row(
                children: [
                  TextButton.icon(
                    key: Key('kudos-${post.id}'),
                    onPressed: () => repository.toggleKudos(post),
                    style: TextButton.styleFrom(
                      foregroundColor: mine ? p.active : p.secondaryLabel,
                    ),
                    icon: Icon(mine ? Icons.thumb_up : Icons.thumb_up_outlined),
                    label: Text(kudos == 0 ? 'Kudos' : '$kudos kudos'),
                  ),
                  TextButton.icon(
                    onPressed: openable ? open : null,
                    style: TextButton.styleFrom(
                      foregroundColor: p.secondaryLabel,
                    ),
                    icon: const Icon(Icons.mode_comment_outlined),
                    label: Text(
                      post.commentCount == 0
                          ? 'Comment'
                          : plural(post.commentCount, 'comment'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A person's initials in a circle.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.radius = 20});
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final letters = initials(name);
    return CircleAvatar(
      radius: radius,
      backgroundColor: p.tintFill,
      foregroundColor: Colors.white,
      child: Text(
        letters.isEmpty ? '?' : letters,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// A shared run, walk or ride: its numbers and the shape of the route.
class SharedActivityBlock extends StatelessWidget {
  const SharedActivityBlock({super.key, required this.activity});
  final SharedActivity activity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final a = activity;
    Widget stat(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: theme.textTheme.titleMedium),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(a.type.icon, color: p.community, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(a.title, style: theme.textTheme.titleSmall)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            stat('Distance', '${formatKm(a.distanceMeters)} km'),
            stat('Pace', '${formatPace(a.paceSeconds)} /km'),
            stat('Time', formatElapsed(Duration(seconds: a.movingSeconds))),
          ],
        ),
        if (a.route.length > 1) ...[
          const SizedBox(height: 8),
          RouteThumbnail(route: a.route, height: 120),
        ],
      ],
    );
  }
}

/// The sheet for a new post. [activity] arrives attached when sharing
/// from an activity's screen.
Future<void> showComposer(BuildContext context, {Activity? activity}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ComposeSheet(initial: activity),
    );

class _ComposeSheet extends ConsumerStatefulWidget {
  const _ComposeSheet({this.initial});
  final Activity? initial;

  @override
  ConsumerState<_ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends ConsumerState<_ComposeSheet> {
  final _text = TextEditingController();
  late Activity? _attached = widget.initial;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _share() {
    final text = _text.text.trim();
    if (text.isEmpty && _attached == null) {
      setState(() => _error = 'Write something or attach an activity');
      return;
    }
    final activity = _attached;
    ref
        .read(communityRepositoryProvider)
        .addPost(
          text,
          activity: activity == null ? null : SharedActivity.of(activity),
        );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('Shared to Community')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latest =
        widget.initial ??
        (ref.watch(activitiesProvider).valueOrNull ?? const []).firstOrNull;
    // Scrolls when the keyboard leaves little room (small phones, big fonts).
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New post', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            key: const Key('post-text'),
            controller: _text,
            autofocus: widget.initial == null,
            minLines: 2,
            maxLines: 5,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'How did it go?',
              errorText: _error,
            ),
          ),
          if (latest != null)
            CheckboxListTile(
              key: const Key('post-attach'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _attached != null,
              onChanged: (on) =>
                  setState(() => _attached = on == true ? latest : null),
              title: Text('Attach "${latest.title}"'),
              subtitle: Text(
                '${formatKm(latest.distanceMeters)} km · '
                '${formatElapsed(Duration(seconds: latest.movingSeconds))}',
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('post-share'),
            onPressed: _share,
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }
}
