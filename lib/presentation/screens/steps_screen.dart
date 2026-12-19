/// S09 Steps and daily goal (template: DETAIL). Recorded steps, the goal
/// streak and the daily target. The step sensor and the activity permission
/// plug in during the hardware session.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format.dart';
import '../../app/spacing.dart';
import '../providers/settings_providers.dart';
import '../providers/summary_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/app_shell.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/section_title.dart';

const minStepGoal = 1000;
const maxStepGoal = 100000;

class StepsScreen extends ConsumerStatefulWidget {
  const StepsScreen({super.key});

  @override
  ConsumerState<StepsScreen> createState() => _StepsScreenState();
}

class _StepsScreenState extends ConsumerState<StepsScreen> {
  late final _goalText = TextEditingController(
    text: '${ref.read(settingsProvider).stepGoal}',
  );
  String? _goalError;

  @override
  void dispose() {
    _goalText.dispose();
    super.dispose();
  }

  /// Settings writes from this screen; a failure shows a message.
  Future<bool> _write(Future<void> write) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await write;
      return true;
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
      return false;
    }
  }

  Future<void> _saveGoal() async {
    final goal = int.tryParse(_goalText.text);
    if (goal == null || goal < minStepGoal || goal > maxStepGoal) {
      setState(
        () => _goalError =
            'Enter a goal between '
            '${formatCount(minStepGoal)} and ${formatCount(maxStepGoal)}',
      );
      return;
    }
    setState(() {
      _goalError = null;
    });
    final repo = ref.read(settingsRepositoryProvider);
    if (await _write(repo.update(stepGoal: goal)) && mounted) {
      showSnack(context, 'Daily goal saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final goal = settings.stepGoal;
    final steps = settings.stepsOnDay(0);
    final streak = stepStreak(settings);

    return AppPage(
      appBar: AppBar(title: const Text('Steps & goal')),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
          Text('Today', style: theme.textTheme.titleMedium),
          const SizedBox(height: Gap.s),
          if (steps != null) ...[
            Text(
              '${formatCount(steps)} / ${formatCount(goal)}',
              key: const Key('steps-today'),
              style: theme.textTheme.displaySmall,
            ),
            const SizedBox(height: Gap.m),
            LinearProgressIndicator(
              value: (steps / goal).clamp(0.0, 1.0),
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: Gap.m),
            Text(
              streak == 0 ? 'No goal streak yet' : '$streak-day goal streak',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: Gap.s),
            Text(
              steps >= goal
                  ? 'Goal reached today.'
                  : 'Today is still in progress.',
            ),
          ] else
            Text(
              settings.tracking
                  ? 'No steps recorded yet'
                  : 'Step tracking is off',
              key: const Key('steps-off'),
              style: theme.textTheme.headlineSmall,
            ),
          const SizedBox(height: Gap.l),
          TextField(
            key: const Key('step-goal'),
            controller: _goalText,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: InputDecoration(
              labelText: 'Daily step goal',
              errorText: _goalError,
            ),
          ),
          const SizedBox(height: Gap.s),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              onPressed: _saveGoal,
              child: const Text('Save goal'),
            ),
          ),
          const SectionTitle('Step tracking'),
          if (settings.tracking) ...[
            const AppCard(
              icon: Icons.sensors,
              title: 'Tracking: on',
              subtitle: 'Showing sample readings for this lab.',
            ),
            const SizedBox(height: Gap.s),
            SecondaryButton(
              label: 'Turn off step tracking',
              onPressed: () => _write(
                ref.read(settingsRepositoryProvider).update(tracking: false),
              ),
            ),
          ] else ...[
            const AppCard(
              icon: Icons.sensors_off,
              title: 'Tracking: off',
              subtitle:
                  'Enable sample readings, or continue using workouts and habits.',
            ),
            const SizedBox(height: Gap.s),
            PrimaryButton(
              key: const Key('enable-steps'),
              label: 'Enable step tracking',
              onPressed: () => _write(
                ref.read(settingsRepositoryProvider).update(tracking: true),
              ),
            ),
            TextButton(
              onPressed: () => backOr(context, '/home'),
              child: const Text('Continue without tracking'),
            ),
          ],
          const SizedBox(height: Gap.m),
          Text(
            'Counts may be incomplete if tracking stops.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
