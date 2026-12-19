import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/format.dart';
import '../../app/spacing.dart';
import '../../domain/entities/entities.dart';
import '../providers/workouts_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/section_title.dart';
import '../widgets/status_view.dart';
import '../widgets/workout_card.dart';

class WorkoutDetailScreen extends ConsumerWidget {
  const WorkoutDetailScreen({super.key, required this.id, this.heroTag});
  final String? heroTag;
  final String id;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Workout workout,
  ) async {
    if (!await confirmWorkoutDelete(context, workout) || !context.mounted) {
      return;
    }
    final repository = ref.read(workoutsRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    // Leave first, so Detail never tries to show a workout that has gone.
    backOr(context, '/home');
    await removeWithUndo(messenger, repository, workout);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Find the workout by id in the list that the provider holds.
    final async = ref.watch(workoutsProvider);
    final workout = (async.valueOrNull ?? const <Workout>[])
        .where((w) => w.id == id)
        .firstOrNull;
    if (workout == null && !async.hasValue) {
      return AppPage(
        appBar: AppBar(title: const Text('Workout detail')),
        body: async.hasError
            ? Center(
                child: LoadErrorView(
                  what: 'this workout',
                  error: async.error!,
                  onRetry: () => ref.invalidate(workoutsProvider),
                ),
              )
            : const LoadingView(label: 'Loading workout'),
      );
    }
    final theme = Theme.of(context);
    return AppPage(
      appBar: AppBar(
        title: const Text('Workout detail'),
        actions: [
          if (workout != null) ...[
            IconButton(
              tooltip: 'Edit workout',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/workouts/log?id=$id'),
            ),
            IconButton(
              tooltip: 'Delete workout',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref, workout),
            ),
          ],
        ],
      ),
      body: workout == null
          ? Center(
              child: StatusView(
                icon: Icons.search_off,
                title: 'Workout not found',
                message: 'This workout is no longer in the log.',
                actionLabel: 'Back to Home',
                onAction: () => context.go('/home'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(Gap.m),
              children: [
                if (heroTag != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Hero(
                      tag: heroTag!,
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.onPrimaryContainer,
                        child: Icon(
                          workout.type == WorkoutType.timed
                              ? Icons.timer_outlined
                              : Icons.fitness_center,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: Gap.s),
                Text(workout.title, style: theme.textTheme.headlineMedium),
                const SizedBox(height: Gap.s),
                Text(
                  '${dayLabel(workout.daysAgo)} at ${formatMinutes(workout.startMinutes)}',
                ),
                Text(
                  '${plural(workout.minutes, "minute")} · ${workout.type == WorkoutType.timed ? "Timed activity" : "Strength workout"}',
                ),
                const SizedBox(height: Gap.m),
                SecondaryButton(
                  icon: workout.favourite ? Icons.star : Icons.star_outline,
                  label: workout.favourite
                      ? 'Remove favourite'
                      : 'Mark favourite',
                  onPressed: () => toggleFavourite(context, ref, workout),
                ),
                if (workout.type == WorkoutType.strength) ...[
                  const SectionTitle('Exercises'),
                  if (workout.exercises.isEmpty)
                    const Text('No exercises recorded.'),
                  for (final exercise in workout.exercises)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(Gap.m),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exercise.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            for (final (i, set) in exercise.sets.indexed)
                              Padding(
                                padding: const EdgeInsets.only(top: Gap.s),
                                child: Text(
                                  'Set ${i + 1} · ${set.reps} reps${set.kg == null ? "" : " · ${set.kg} kg"} · ${set.done ? "Done" : "Planned"}',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}
