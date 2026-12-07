import 'package:material_ui/material_ui.dart';

import '../../app/spacing.dart';

class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.color,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Color? color;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Gap.m),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 40,
          color: color ?? Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: Gap.s),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        if (message != null) Text(message!, textAlign: TextAlign.center),
        if (actionLabel != null) ...[
          const SizedBox(height: Gap.s),
          FilledButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ],
    ),
  );
}

/// The loading state of a list that comes from the database or the API.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Gap.m),
    child: Center(child: CircularProgressIndicator(semanticsLabel: label)),
  );
}

/// The error state: a readable message and a Retry button, never a red
/// screen or a raw stack trace.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({
    super.key,
    required this.what,
    required this.error,
    required this.onRetry,
  });
  final String what;
  final Object error;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => StatusView(
    icon: Icons.error_outline,
    color: Theme.of(context).colorScheme.error,
    title: 'Could not load $what',
    message: '$error',
    actionLabel: 'Retry',
    onAction: onRetry,
  );
}
