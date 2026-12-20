import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/format.dart';
import '../providers/community_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/design/inset_group.dart';
import '../widgets/post_card.dart';
import '../widgets/screen_body.dart';
import '../widgets/status_view.dart';

/// One post with its comments, and a field to add one.
class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _comment = TextEditingController();

  @override
  void initState() {
    super.initState();
    // A message from the feed ("Shared to Community") would cover the
    // comment box at the bottom.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    });
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _send() {
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    ref.read(communityRepositoryProvider).addComment(widget.id, text);
    _comment.clear();
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: 'Delete post?',
      message: 'It disappears from everyone\'s feed.',
      action: 'Delete',
    );
    if (!ok || !mounted) return;
    final repository = ref.read(communityRepositoryProvider);
    backOr(context, '/community');
    await repository.deletePost(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final feed = ref.watch(feedProvider);
    final post = feed.valueOrNull?.where((p) => p.id == widget.id).firstOrNull;
    final repository = ref.read(communityRepositoryProvider);
    if (post == null) {
      return AppPage(
        appBar: AppBar(title: const Text('Post')),
        body: feed.isLoading
            ? const LoadingView(label: 'Loading the post')
            : StatusView(
                icon: Icons.forum_outlined,
                title: 'Post not found',
                message: 'It may have been deleted.',
                actionLabel: 'Back to Community',
                onAction: () => backOr(context, '/community'),
              ),
      );
    }
    final comments = ref.watch(commentsProvider(widget.id));
    return AppPage(
      appBar: AppBar(
        title: const Text('Post'),
        actions: [
          if (post.authorId == repository.myId)
            IconButton(
              tooltip: 'Delete post',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PostCard(post: post, openable: false),
                const GroupHeader('Comments'),
                comments.when(
                  loading: () => const LoadingView(label: 'Loading comments'),
                  error: (e, _) => Text('Comments did not load: $e'),
                  data: (list) => list.isEmpty
                      ? Text(
                          'No comments yet. Say well done!',
                          style: theme.textTheme.bodyMedium,
                        )
                      : InsetGroup(
                          indent: 72,
                          children: [
                            for (final c in list)
                              ListTile(
                                leading: Avatar(name: c.authorName),
                                title: Text(c.authorName),
                                subtitle: Text(c.text),
                                trailing: Text(
                                  timeAgo(c.createdAt),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('comment-text'),
                      controller: _comment,
                      maxLength: 300,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Add a comment',
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('comment-send'),
                    tooltip: 'Send comment',
                    icon: const Icon(Icons.send),
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
