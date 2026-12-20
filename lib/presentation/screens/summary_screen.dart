/// The Summary tab (mockup 1): today's rings, today's habits with ticks,
/// steps, the weekly target and the latest workouts.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/palette.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/entities.dart';
import '../providers/activities_providers.dart';
import '../providers/habits_providers.dart';
import '../providers/settings_providers.dart';
import '../providers/steps_providers.dart';
import '../providers/summary_providers.dart';
import '../providers/watch_providers.dart';
import '../providers/workouts_providers.dart';
import 'watch_screen.dart' show vitalIcon;
import '../widgets/activity_card.dart';
import '../widgets/app_shell.dart';
import '../widgets/design/activity_rings.dart';
import '../widgets/design/inset_group.dart';
import '../widgets/design/large_title_page.dart';
import '../widgets/design/metric_tile.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/status_view.dart';
import '../widgets/workout_card.dart';

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final workouts = ref.watch(workoutsProvider); // AsyncValue<List<Workout>>
    final week = ref.watch(weekSummaryProvider(0));
    final settings = ref.watch(settingsProvider);
    final log = ref.watch(habitsProvider).valueOrNull ?? emptyHabitLog;
    final due = [
      for (final h in log.habits)
        if (log.due(h, 0)) h,
    ];
    final done = due.where((h) => log.isDone(h.id, 0)).length;
    final steps = ref.watch(stepsOnDayProvider)(0);
    final activities =
        ref.watch(activitiesProvider).valueOrNull ?? const <Activity>[];
    final heart = ref.watch(latestVitalProvider(VitalKind.heartRate));
    final pressure = ref.watch(latestVitalProvider(VitalKind.bloodPressure));
    // Workouts and GPS activities both count towards the Active ring.
    final minutes =
        (workouts.valueOrNull ?? const <Workout>[])
            .where((w) => w.daysAgo == 0)
            .fold<int>(0, (total, w) => total + w.minutes) +
        activities
            .where((a) => a.daysAgo == 0)
            .fold<int>(0, (total, a) => total + a.minutes);

    return LargeTitlePage(
      overline: longDate(today()).toUpperCase(),
      title: 'Summary',
      trailing: _ProfileButton(name: settings.name),
      children: [
        _ActivityCard(
          rings: [
            RingValue(
              label: 'Active minutes',
              value: minutes,
              goal: settings.activeMinutesGoal,
              color: p.active,
              unit: 'minutes',
            ),
            RingValue(
              label: 'Steps',
              value: steps ?? 0,
              goal: settings.stepGoal,
              color: p.steps,
            ),
            RingValue(
              label: 'Habits',
              value: done,
              goal: due.length,
              color: p.habits,
              unit: 'done',
            ),
          ],
          stepsKnown: steps != null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: 'Start workout',
                onPressed: () => context.push('/workouts/log?mode=live'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              // Shrinks to one line on narrow phones instead of wrapping.
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.push('/workouts/log?mode=past'),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Log past workout'),
                  ),
                ),
              ),
            ),
          ],
        ),
        GroupHeader(
          'Habits',
          trailing: Text(
            '$done of ${due.length} done',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: p.secondaryLabel,
            ),
          ),
        ),
        InsetGroup(
          indent: 56,
          children: [
            if (due.isEmpty)
              const ListTile(title: Text('Nothing scheduled today')),
            for (final h in due.take(3))
              _HabitTick(
                habit: h,
                done: log.isDone(h.id, 0),
                streak: log.streak(h, 0),
              ),
            ListTile(
              title: Text(
                'Show all habits',
                // Semibold: thin blue text measured below 4.5:1 once anti-aliased.
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: p.tint,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // Tinted like the text: a grey chevron failed the contrast check.
              trailing: Icon(Icons.chevron_right, color: p.tint),
              onTap: () => context.go('/habits'),
            ),
          ],
        ),
        GroupHeader(
          'Today',
          trailing: TextButton(
            onPressed: () => context.push('/progress'),
            child: const Text('Progress'),
          ),
        ),
        // Both tiles as tall as the taller one.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: MetricTile(
                  icon: Icons.directions_walk,
                  color: p.steps,
                  title: 'Steps',
                  value: steps == null ? 'No reading' : formatCount(steps),
                  unit: steps == null ? null : 'steps',
                  caption: 'Goal ${formatCount(settings.stepGoal)}',
                  onTap: () => context.push('/steps'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  icon: Icons.flag_outlined,
                  color: p.active,
                  title: 'This week',
                  value: '${week.workouts}',
                  unit: week.workouts == 1 ? 'workout' : 'workouts',
                  caption: 'Target ${week.workoutTarget} a week',
                  onTap: () => context.push('/summary'),
                ),
              ),
            ],
          ),
        ),
        // The latest Zero Luna readings; a tap opens the watch screen.
        const GroupHeader('Health'),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: MetricTile(
                  key: const Key('summary-heart'),
                  icon: vitalIcon(VitalKind.heartRate),
                  color: p.heart,
                  title: 'Heart rate',
                  value: heart?.reading ?? 'No reading',
                  unit: heart == null ? null : 'bpm',
                  caption: heart == null
                      ? 'Tap to measure'
                      : timeAgo(heart.measuredAt),
                  onTap: () => context.push('/watch'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  key: const Key('summary-pressure'),
                  icon: vitalIcon(VitalKind.bloodPressure),
                  color: p.pressure,
                  title: 'Blood pressure',
                  value: pressure?.reading ?? 'No reading',
                  unit: pressure == null ? null : 'mmHg',
                  caption: pressure == null
                      ? 'Tap to measure'
                      : 'Watch estimate · ${timeAgo(pressure.measuredAt)}',
                  onTap: () => context.push('/watch'),
                ),
              ),
            ],
          ),
        ),
        if (activities.isNotEmpty) ...[
          const GroupHeader('Recent activities'),
          for (final a in activities.take(2)) ActivityCard(activity: a),
        ],
        GroupHeader(
          'Recent workouts',
          trailing: TextButton(
            onPressed: () => context.go('/workouts'),
            child: const Text('See all'),
          ),
        ),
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
        if (settings.dailyReminder)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Daily reminder · ${formatMinutes(settings.reminderMinutes)}',
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// The initials at the top right. Opens Settings until the You tab exists.
class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final letters = initials(name);
    return IconButton(
      tooltip: 'Settings',
      onPressed: () => context.push('/settings'),
      icon: CircleAvatar(
        radius: 18,
        backgroundColor: p.tintFill,
        foregroundColor: Colors.white,
        child: letters.isEmpty
            ? const Icon(Icons.person, size: 20)
            : Text(
                letters,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.rings, required this.stepsKnown});
  final List<RingValue> rings;
  final bool stepsKnown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final colors = [p.activeText, p.stepsText, p.habitsText];
    final units = ['MIN', '', 'DONE'];
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/summary'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Activity', style: theme.textTheme.titleMedium),
                  ),
                  Icon(Icons.chevron_right, color: p.tertiaryLabel),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, box) {
                  final size = (box.maxWidth * 0.42).clamp(96.0, 140.0);
                  return Row(
                    children: [
                      ActivityRings(rings: rings, size: size, stroke: size / 9),
                      const SizedBox(width: 20),
                      Expanded(
                        child: ExcludeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < rings.length; i++)
                                _RingStat(
                                  label: rings[i].label,
                                  value: i == 1 && !stepsKnown
                                      ? 'No reading'
                                      : '${formatCount(rings[i].value)}/'
                                            '${formatCount(rings[i].goal)}',
                                  unit: units[i],
                                  color: colors[i],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingStat extends StatelessWidget {
  const _RingStat({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });
  final String label, value, unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: p.secondaryLabel,
              fontWeight: FontWeight.w500,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
                children: [
                  if (unit.isNotEmpty)
                    TextSpan(
                      text: ' $unit',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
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

/// One habit on Summary: tap the circle (or the row) to tick it.
class _HabitTick extends ConsumerWidget {
  const _HabitTick({
    required this.habit,
    required this.done,
    required this.streak,
  });
  final Habit habit;
  final bool done;
  final int streak;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(habitsRepositoryProvider).toggle(habit.id, 0);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final reminder = habit.reminderMinutes;
    final note = streak > 0
        ? '$streak-day streak'
        : reminder != null
        ? 'Reminder at ${formatMinutes(reminder)}'
        : scheduleLabel(habit.weekdays);
    return Semantics(
      key: Key('summary-habit-${habit.id}'),
      checked: done,
      button: true,
      child: InkWell(
        onTap: () => _toggle(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? p.habits : Colors.transparent,
                  border: done
                      ? null
                      : Border.all(color: p.tertiaryLabel, width: 2),
                ),
                child: done
                    ? Icon(Icons.check, size: 16, color: p.onHabits)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.name, style: theme.textTheme.bodyLarge),
                    Text(note, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kept for screens that still show the old settings gear.
typedef SummarySettingsAction = SettingsAction;
