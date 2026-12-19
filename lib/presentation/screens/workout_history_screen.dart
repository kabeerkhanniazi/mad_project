import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/spacing.dart';
import '../providers/summary_providers.dart';
import '../providers/workouts_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/app_shell.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/section_title.dart';
import '../widgets/status_view.dart';
import '../widgets/workout_card.dart';

class WorkoutHistoryScreen extends ConsumerStatefulWidget {
  const WorkoutHistoryScreen({super.key});
  @override
  ConsumerState<WorkoutHistoryScreen> createState() => _WorkoutHistoryState();
}

class _WorkoutHistoryState extends ConsumerState<WorkoutHistoryScreen> {
  String _query = '';
  bool _favouritesOnly = false;
  @override
  Widget build(BuildContext context) {
    final week = ref.watch(weekSummaryProvider(0));
    final async = ref.watch(workoutsProvider); // loading, error or data
    final workouts = async.valueOrNull ?? const [];
    final filtered = workouts
        .where(
          (w) =>
              (!_favouritesOnly || w.favourite) &&
              w.title.toLowerCase().contains(_query.trim().toLowerCase()),
        )
        .toList();
    return AppPage(
      wide: true,
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(
            tooltip: 'Browse exercises',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/exercises'),
          ),
          const SettingsAction(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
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
                  onPressed: () => context.push('/workouts/log?mode=past'),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.m),
          AppCard(
            icon: Icons.flag_outlined,
            title: 'Weekly target: ${week.workouts} / ${week.workoutTarget}',
            subtitle: 'Manage target in Settings',
            onTap: () => context.push('/settings'),
          ),
          const SectionTitle('History'),
          TextField(
            key: const Key('workout-search'),
            decoration: const InputDecoration(
              labelText: 'Search workouts',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: const Text('Favourites'),
              selected: _favouritesOnly,
              onSelected: (v) => setState(() => _favouritesOnly = v),
            ),
          ),
          if (async.hasError)
            LoadErrorView(
              what: 'workouts',
              error: async.error!,
              onRetry: () => ref.invalidate(workoutsProvider),
            )
          else if (!async.hasValue)
            const LoadingView(label: 'Loading workouts')
          else if (filtered.isEmpty)
            StatusView(
              icon: Icons.fitness_center,
              title: workouts.isEmpty
                  ? 'No workouts yet'
                  : 'No matching workouts',
              message: workouts.isEmpty
                  ? 'Log a workout to start your history.'
                  : 'Change the search or favourites filter.',
            )
          else
            ResponsiveCards(
              children: [
                for (final w in filtered)
                  WorkoutCard(
                    key: ValueKey(w.id),
                    workout: w,
                    source: 'workout_history',
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
