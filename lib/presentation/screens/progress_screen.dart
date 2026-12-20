/// S10 Progress (template: LIST). Steps chart, workout and habit totals for
/// this week or this month.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/format.dart';
import '../../app/spacing.dart';
import '../providers/settings_providers.dart';
import '../providers/steps_providers.dart';
import '../providers/summary_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/app_shell.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/section_title.dart';
import '../widgets/status_view.dart';
import '../widgets/step_bar_chart.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  var _month = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final summary = _month
        ? ref.watch(monthSummaryProvider)
        : ref.watch(weekSummaryProvider(0));
    final stepsOn = ref.watch(stepsOnDayProvider);
    final bars = _month ? monthBars(stepsOn) : weekBars(stepsOn);
    final period = _month ? 'this month' : 'this week';
    final percent = summary.habitPercent;

    return AppPage(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: const [SettingsAction()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('This week')),
              ButtonSegment(value: true, label: Text('This month')),
            ],
            selected: {_month},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _month = s.first),
          ),
          const SectionTitle('Step history'),
          if (summary.trackedDays == 0)
            StatusView(
              icon: Icons.directions_walk,
              title: 'No steps recorded $period',
              message: 'Turn on step tracking to fill this chart.',
              actionLabel: 'Set up step tracking',
              onAction: () => context.push('/steps'),
            )
          else ...[
            StepBarChart(bars: bars, goal: settings.stepGoal),
            const SizedBox(height: Gap.s),
            Text(
              '${formatCount(summary.steps)} steps on '
              '${plural(summary.trackedDays, 'tracked day')}. '
              'Days without recording are left empty. '
              'The line marks your goal of ${formatCount(settings.stepGoal)}.',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: Gap.m),
          AppCard(
            icon: Icons.fitness_center,
            title: _month
                ? 'Workouts: ${summary.workouts}'
                : 'Workouts: ${summary.workouts} / ${summary.workoutTarget}',
            subtitle: '${plural(summary.minutes, 'minute')} logged $period',
            onTap: () => context.go('/workouts'),
          ),
          AppCard(
            icon: Icons.check_circle_outline,
            title: summary.habitsDue == 0
                ? 'Habits: none due yet'
                : 'Habits: ${summary.habitsDone} / ${summary.habitsDue} due',
            subtitle: percent == null
                ? 'Scheduled habits will be counted here'
                : '$percent% of scheduled entries completed',
            onTap: () => context.go('/habits'),
          ),
          const SizedBox(height: Gap.m),
          PrimaryButton(
            label: 'Open weekly summary',
            onPressed: () => context.push('/summary'),
          ),
        ],
      ),
    );
  }
}
