import 'package:material_ui/material_ui.dart';

import '../../app/spacing.dart';
import '../../core/utils/format.dart';

/// Says the list is the copy saved on the phone, and offers Retry.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.what,
    required this.savedAt,
    required this.onRetry,
  });

  /// What the list holds, such as "exercises".
  final String what;
  final DateTime savedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: const Key('offline-banner'),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.s, Gap.s),
        child: Row(
          children: [
            Icon(Icons.cloud_off, color: scheme.onSecondaryContainer),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Text(
                'Offline · showing $what saved ${timeAgo(savedAt)}',
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
