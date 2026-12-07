/// S07 Habits (template: LIST). Tick off scheduled habits and see each
/// habit's streak. Completion is shared with Home and Progress.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/format.dart';
import '../../app/spacing.dart';
import '../../data/habits.dart';
import '../widgets/app_shell.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/section_title.dart';
import '../widgets/status_view.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  /// Days before today being shown. 0 is today.
  var _daysBack = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = dateDaysAgo(_daysBack);
    final log = ref.watch(habitsProvider);
    final active = log.habits.where((h) => log.activeOn(h, _daysBack));
    final due = [
      for (final h in active)
        if (h.isScheduledOn(date)) h,
    ];
    final notDue = [
      for (final h in active)
        if (!h.isScheduledOn(date)) h,
    ];
    final doneCount = due.where((h) => log.isDone(h.id, _daysBack)).length;

    return AppPage(
      appBar: AppBar(
        title: const Text('Habits'),
        actions: const [SettingsAction()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous day',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() => _daysBack++),
              ),
              Expanded(
                child: Text(
                  dayLabel(_daysBack),
                  key: const Key('habits-day'),
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: 'Next day',
                icon: const Icon(Icons.chevron_right),
                // Habits cannot be ticked for days that have not happened.
                onPressed: _daysBack == 0
                    ? null
                    : () => setState(() => _daysBack--),
              ),
            ],
          ),
          const SizedBox(height: Gap.s),
          PrimaryButton(
            key: const Key('add-habit'),
            label: 'Add habit',
            onPressed: () => context.push('/habits/edit'),
          ),
          const SizedBox(height: Gap.s),
          if (active.isEmpty)
            const StatusView(
              icon: Icons.check_circle_outline,
              title: 'No habits yet',
              message:
                  'Add a habit to start a streak. '
                  'You can write your own or pick a fitness template.',
            )
          else if (due.isEmpty)
            const StatusView(
              icon: Icons.event_available,
              title: 'Nothing scheduled for this day',
              message: 'Days without a scheduled habit do not affect streaks.',
            )
          else ...[
            for (final h in due)
              Card(
                key: ValueKey(h.id),
                child: CheckboxListTile(
                  key: Key('habit-check-${h.id}'),
                  controlAffinity: ListTileControlAffinity.leading,
                  value: log.isDone(h.id, _daysBack),
                  onChanged: (v) =>
                      ref.read(habitsProvider.notifier).toggle(h, _daysBack),
                  title: Text(h.name),
                  subtitle: Text(
                    '${log.streak(h, _daysBack)}-day streak | ${scheduleLabel(h.weekdays)}',
                  ),
                  secondary: h.archived
                      ? null
                      : TextButton(
                          onPressed: () =>
                              context.push('/habits/edit?id=${h.id}'),
                          child: const Text('Edit'),
                        ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '$doneCount of ${due.length} scheduled habits complete',
                key: const Key('habits-count'),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
          if (notDue.isNotEmpty) ...[
            const SectionTitle('Not scheduled for this day'),
            for (final h in notDue)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                title: Text(h.name),
                subtitle: Text(scheduleLabel(h.weekdays)),
                trailing: h.archived
                    ? null
                    : TextButton(
                        onPressed: () =>
                            context.push('/habits/edit?id=${h.id}'),
                        child: const Text('Edit'),
                      ),
              ),
          ],
        ],
      ),
    );
  }
}
