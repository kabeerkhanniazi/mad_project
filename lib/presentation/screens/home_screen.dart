import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/format.dart';
import '../../app/spacing.dart';
import '../providers/habits_providers.dart';
import '../providers/settings_providers.dart';
import '../providers/summary_providers.dart';
import '../providers/workouts_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/app_shell.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/section_title.dart';
import '../widgets/status_view.dart';
import '../widgets/workout_card.dart';
import '../../domain/entities/entities.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(workoutsProvider); // AsyncValue<List<Workout>>
    final week = ref.watch(weekSummaryProvider(0));
    final settings = ref.watch(settingsProvider);
    final habits = ref.watch(habitsProvider).valueOrNull ?? emptyHabitLog;
    final due = habits.habits.where((h) => habits.due(h, 0));
    final done = due.where((h) => habits.isDone(h.id, 0)).length;
    final steps = settings.stepsOnDay(0);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AppPage(
      wide: true,
      appBar: AppBar(
        title: const Text('Today'),
        actions: const [SettingsAction()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
          Material(
            color: colors.primary,
            borderRadius: BorderRadius.circular(Gap.m),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/summary'),
              child: Padding(
                padding: const EdgeInsets.all(Gap.l),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weekly workout target',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                          Text(
                            '${week.workouts} of ${week.workoutTarget} sessions',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                          const SizedBox(height: Gap.s),
                          Text(
                            'View weekly summary',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward, color: colors.onPrimary),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: Gap.m),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Start workout',
                  onPressed: () => context.push('/workouts/log?mode=live'),
                ),
              ),
              const SizedBox(width: Gap.s),
              Expanded(
                child: SecondaryButton(
                  label: 'Log past workout',
                  icon: Icons.add,
                  onPressed: () => context.push('/workouts/log?mode=past'),
                ),
              ),
            ],
          ),
          const SectionTitle('Recent workouts'),
          // The three states of real data: loading, error, data (or empty).
          workouts.when(
            loading: () => const LoadingView(label: 'Loading workouts'),
            error: (e, _) => LoadErrorView(
              what: 'workouts',
              error: e,
              onRetry: () => ref.invalidate(workoutsProvider),
            ),
            data: (items) => items.isEmpty
                ? const StatusView(
                    icon: Icons.fitness_center,
                    title: 'No workouts yet',
                    message: 'Use Log past workout to add your first entry.',
                  )
                : ResponsiveCards(
                    children: [
                      for (final w in items.take(3))
                        WorkoutCard(
                          key: ValueKey(w.id),
                          workout: w,
                          source: 'home',
                        ),
                    ],
                  ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.go('/workouts'),
              child: const Text('View all workouts'),
            ),
          ),
          const SectionTitle('Daily progress'),
          ResponsiveCards(
            children: [
              AppCard(
                icon: Icons.directions_walk,
                title: steps == null
                    ? 'Steps: no reading'
                    : '${formatCount(steps)} steps',
                subtitle: 'Daily goal · ${formatCount(settings.stepGoal)}',
                footer: steps == null
                    ? null
                    : LinearProgressIndicator(
                        value: (steps / settings.stepGoal).clamp(0.0, 1.0),
                      ),
                onTap: () => context.push('/steps'),
              ),
              AppCard(
                icon: Icons.check_circle_outline,
                title: 'Habits: $done of ${due.length}',
                subtitle: 'Scheduled for today',
                onTap: () => context.go('/habits'),
              ),
            ],
          ),
          if (settings.dailyReminder)
            Padding(
              padding: const EdgeInsets.only(top: Gap.s),
              child: Text(
                'Daily reminder · ${formatMinutes(settings.reminderMinutes)}',
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
