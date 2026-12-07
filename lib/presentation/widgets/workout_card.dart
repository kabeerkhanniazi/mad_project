import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/spacing.dart';
import '../../data/sample_data.dart';
import '../../data/workouts.dart';
import 'app_card.dart';
import 'app_shell.dart';

Future<bool> confirmWorkoutDelete(BuildContext context, Workout workout) =>
    confirm(
      context,
      title: 'Delete workout?',
      message: 'Remove “${workout.title}” from your history and totals?',
      action: 'Delete',
    );

void removeWithUndo(
  ScaffoldMessengerState messenger,
  WorkoutsNotifier notifier,
  Workout workout,
) {
  final removed = notifier.remove(workout.id);
  if (removed == null) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('Deleted “${workout.title}”'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => notifier.restore(removed),
        ),
      ),
    );
}

class WorkoutCard extends ConsumerWidget {
  const WorkoutCard({super.key, required this.workout, required this.source});
  final Workout workout;
  final String source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('swipe-${workout.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.all(Gap.m),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      confirmDismiss: (_) => confirmWorkoutDelete(context, workout),
      onDismissed: (_) => removeWithUndo(
        ScaffoldMessenger.of(context),
        ref.read(workoutsProvider.notifier),
        workout,
      ),
      child: AppCard(
        icon: workout.type == WorkoutType.timed
            ? Icons.timer_outlined
            : Icons.fitness_center,
        heroTag: '$source-${workout.id}',
        title: workout.title,
        subtitle: workout.description,
        trailing: IconButton(
          tooltip: workout.favourite ? 'Remove favourite' : 'Mark favourite',
          icon: Icon(
            workout.favourite ? Icons.star : Icons.star_border,
            color: colors.primary,
          ),
          onPressed: () =>
              ref.read(workoutsProvider.notifier).toggleFavourite(workout.id),
        ),
        onTap: () => context.push(
          '/workouts/${workout.id}',
          extra: '$source-${workout.id}',
        ),
      ),
    );
  }
}
