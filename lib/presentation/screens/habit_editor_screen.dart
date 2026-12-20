/// S08 Habit editor (template: FORM). Create a custom habit, start from a
/// fitness template, or edit an existing habit. A reminder time becomes a
/// phone notification on the habit's days (see reminderPlanProvider).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/format.dart';
import '../../app/spacing.dart';
import '../providers/habits_providers.dart';
import '../providers/reminders_providers.dart';
import '../../domain/entities/entities.dart';
import '../widgets/app_shell.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/section_title.dart';
import '../widgets/status_view.dart';

class HabitEditorScreen extends ConsumerStatefulWidget {
  const HabitEditorScreen({super.key, this.habitId});

  /// Null creates a new habit.
  final String? habitId;

  @override
  ConsumerState<HabitEditorScreen> createState() => _HabitEditorScreenState();
}

class _HabitEditorScreenState extends ConsumerState<HabitEditorScreen> {
  final _name = TextEditingController();
  var _weekdays = <int>{1, 2, 3, 4, 5, 6, 7};
  var _remind = false;
  var _reminderMinutes = 19 * 60;
  var _fromTemplate = false;
  Habit? _existing;
  String? _nameError;
  String? _daysError;

  @override
  void initState() {
    super.initState();
    final h = widget.habitId == null
        ? null
        // Opened from the Habits list, so the habits are already loaded.
        : (ref.read(habitsProvider).valueOrNull ?? emptyHabitLog).habits
              .where((h) => h.id == widget.habitId && !h.archived)
              .firstOrNull;
    if (h != null) {
      _existing = h;
      _name.text = h.name;
      _weekdays = {...h.weekdays};
      _remind = h.reminderMinutes != null;
      _reminderMinutes = h.reminderMinutes ?? _reminderMinutes;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _useTemplate(({String name, Set<int> weekdays}) template) =>
      setState(() {
        _name.text = template.name;
        _weekdays = {...template.weekdays};
        _nameError = null;
        _daysError = null;
      });

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _reminderMinutes ~/ 60,
        minute: _reminderMinutes % 60,
      ),
    );
    if (time != null && mounted) {
      setState(() => _reminderMinutes = time.hour * 60 + time.minute);
    }
  }

  Future<void> _save() async {
    setState(() {
      _nameError = _name.text.trim().isEmpty ? 'Give the habit a name' : null;
      _daysError = _weekdays.isEmpty ? 'Choose at least one day' : null;
    });
    if (_nameError != null || _daysError != null) return;
    try {
      await ref
          .read(habitsRepositoryProvider)
          .save(
            id: widget.habitId,
            name: _name.text.trim(),
            weekdays: _weekdays,
            reminder: _remind ? _reminderMinutes : null,
          );
    } catch (e) {
      // Write failed: keep the form open with what the user typed.
      if (mounted) showSnack(context, 'Could not save: $e');
      return;
    }
    // A reminder needs the notification permission (Android 13+ asks).
    final allowed =
        !_remind ||
        await ref.read(notificationServiceProvider).requestPermission();
    if (!mounted) return;
    showSnack(
      context,
      allowed
          ? 'Habit saved'
          : 'Habit saved. Notifications are off, so its reminder will not show.',
    );
    backOr(context, '/habits');
  }

  Future<void> _archive() async {
    final ok = await confirm(
      context,
      title: 'Archive habit?',
      message:
          'It leaves your list from today. Past completions are kept '
          'in your history and summaries.',
      action: 'Archive',
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(habitsRepositoryProvider).archive(widget.habitId!);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e');
      return;
    }
    if (!mounted) return;
    showSnack(context, 'Habit archived');
    backOr(context, '/habits');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = _existing != null;
    if (widget.habitId != null && !editing) {
      return AppPage(
        appBar: AppBar(title: const Text('Edit habit')),
        body: Center(
          child: StatusView(
            icon: Icons.search_off,
            title: 'Habit not found',
            actionLabel: 'Back to habits',
            onAction: () => backOr(context, '/habits'),
          ),
        ),
      );
    }
    return AppPage(
      appBar: AppBar(title: Text(editing ? 'Edit habit' : 'Create habit')),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
          if (!editing) ...[
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Custom')),
                ButtonSegment(value: true, label: Text('Fitness template')),
              ],
              selected: {_fromTemplate},
              showSelectedIcon: false,
              onSelectionChanged: (s) =>
                  setState(() => _fromTemplate = s.first),
            ),
            const SizedBox(height: Gap.m),
          ],
          if (_fromTemplate && !editing) ...[
            Text(
              'Pick a template, then change anything you like.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Gap.s),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in fitnessHabitTemplates)
                  ActionChip(
                    label: Text(t.name),
                    onPressed: () => _useTemplate(t),
                  ),
              ],
            ),
            const SizedBox(height: Gap.m),
          ],
          TextField(
            key: const Key('habit-name'),
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'Read 10 pages',
              errorText: _nameError,
            ),
          ),
          const SectionTitle('Repeat on'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var day = 1; day <= 7; day++)
                FilterChip(
                  tooltip: weekdayShort[day - 1],
                  label: Text(weekdayShort[day - 1]),
                  selected: _weekdays.contains(day),
                  showCheckmark: false,
                  onSelected: (v) => setState(() {
                    if (v) {
                      _weekdays.add(day);
                    } else {
                      _weekdays.remove(day);
                    }
                    _daysError = null;
                  }),
                ),
            ],
          ),
          if (_daysError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _daysError!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: Gap.m),
          Text(
            'Completion: one check per scheduled day',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: Gap.m),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Remind me'),
            value: _remind,
            onChanged: (v) => setState(() => _remind = v ?? false),
          ),
          if (_remind)
            SecondaryButton(
              icon: Icons.schedule,
              label: 'Reminder time: ${formatMinutes(_reminderMinutes)}',
              onPressed: _pickTime,
            ),
          const SizedBox(height: Gap.l),
          PrimaryButton(
            key: const Key('save-habit'),
            label: 'Save habit',
            onPressed: _save,
          ),
          if (editing) ...[
            const SizedBox(height: Gap.s),
            SecondaryButton(label: 'Archive habit', onPressed: _archive),
          ],
        ],
      ),
    );
  }
}
