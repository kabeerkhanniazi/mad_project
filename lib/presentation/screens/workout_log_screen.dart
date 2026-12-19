import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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

enum LogMode { live, past, edit }

class _SetDraft {
  _SetDraft({this.reps = '', this.kg = '', this.done = false});
  String reps, kg;
  bool done;
  ExerciseSet freeze() => ExerciseSet(
    int.parse(reps),
    double.tryParse(kg.replaceAll(',', '.')),
    done,
  );
}

class _ExerciseDraft {
  _ExerciseDraft(this.id, this.name, this.sets);
  final String id, name;
  final List<_SetDraft> sets;
  factory _ExerciseDraft.from(WorkoutExercise e) =>
      _ExerciseDraft(e.exerciseId, e.name, [
        for (final s in e.sets)
          _SetDraft(
            reps: '${s.reps}',
            kg: s.kg?.toString() ?? '',
            done: s.done,
          ),
      ]);
  WorkoutExercise freeze() =>
      WorkoutExercise(id, name, [for (final s in sets) s.freeze()]);
}

class WorkoutLogScreen extends ConsumerStatefulWidget {
  const WorkoutLogScreen({
    super.key,
    this.mode,
    this.workoutId,
    this.addExerciseId,
    this.addExerciseName,
  });
  final String? mode, workoutId, addExerciseId, addExerciseName;
  @override
  ConsumerState<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends ConsumerState<WorkoutLogScreen> {
  final _form = GlobalKey<FormState>();
  final _titleKey = GlobalKey<FormFieldState<String>>();
  final _title = TextEditingController();
  final _duration = TextEditingController();
  final _clock = Stopwatch();
  final _exercises = <_ExerciseDraft>[];
  Timer? _ticker;
  late LogMode _mode;
  var _type = WorkoutType.strength;
  var _day = today();
  late int _start;
  bool _found = true;

  @override
  void initState() {
    super.initState();
    final now = TimeOfDay.now();
    _start = now.hour * 60 + now.minute;
    _mode = widget.workoutId != null
        ? LogMode.edit
        : widget.mode == 'past'
        ? LogMode.past
        : LogMode.live;
    if (_mode == LogMode.edit) {
      // The editor is opened from Detail, so the list is already loaded.
      final w = (ref.read(workoutsProvider).valueOrNull ?? const <Workout>[])
          .where((w) => w.id == widget.workoutId)
          .firstOrNull;
      _found = w != null;
      if (w != null) {
        _title.text = w.title;
        _duration.text = w.minutes > 0 ? '${w.minutes}' : '';
        _start = w.startMinutes;
        _type = w.type;
        _day = w.date;
        _exercises.addAll(w.exercises.map(_ExerciseDraft.from));
      }
    }
    // Started from an exercise: the route carries its id and name, so the
    // log does not need to ask the API again.
    final addId = widget.addExerciseId, addName = widget.addExerciseName;
    if (addId != null && addName != null && addName.trim().isNotEmpty) {
      _exercises.add(_ExerciseDraft(addId, addName.trim(), [_SetDraft()]));
    }
    if (_mode == LogMode.live) _clock.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _clock.isRunning) {
        setState(() {
          _elapsed = _clock.elapsed.inSeconds;
        });
      }
    });
  }

  int _elapsed = 0;
  void _append(Exercise e) =>
      _exercises.add(_ExerciseDraft(e.id, e.name, [_SetDraft()]));
  @override
  void dispose() {
    _ticker?.cancel();
    _clock.stop();
    _title.dispose();
    _duration.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final picked = await context.push<Exercise>('/exercises?pick=true');
    if (picked != null && mounted) setState(() => _append(picked));
  }

  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    if (!_form.currentState!.validate()) {
      final target = _titleKey.currentState?.hasError == true
          ? _titleKey.currentContext
          : null;
      if (target != null) Scrollable.ensureVisible(target);
      showSnack(context, 'Check the highlighted fields.');
      return;
    }
    final live = _mode == LogMode.live;
    final id = widget.workoutId;
    final minutes = live
        ? (_clock.elapsed.inSeconds / 60).ceil().clamp(1, 1440)
        : int.tryParse(_duration.text) ?? 0;
    final workout = Workout(
      id: id ?? '',
      title: _title.text.trim(),
      date: live ? today() : _day,
      startMinutes: _start,
      minutes: minutes,
      createdAt: DateTime.now(),
      type: _type,
      exercises: _type == WorkoutType.strength
          ? [for (final e in _exercises) e.freeze()]
          : [],
    );
    // No more notifier: the repository writes to the database, and the
    // stream updates Home and History by itself.
    final repository = ref.read(workoutsRepositoryProvider);
    setState(() => _saving = true);
    try {
      if (id == null) {
        await repository.add(workout);
      } else {
        await repository.update(workout);
      }
    } catch (e) {
      // Write failed: say so and keep the form open with the draft.
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Could not save: $e');
      }
      return;
    }
    if (!mounted) return;
    _clock.stop();
    showSnack(context, 'Saved');
    backOr(context, '/home');
  }

  Future<void> _discard() async {
    final editing = _mode == LogMode.edit;
    if (await confirm(
          context,
          title: editing ? 'Discard changes?' : 'Discard draft?',
          message: 'Leave this form without saving your changes?',
          action: 'Discard',
        ) &&
        mounted) {
      backOr(context, '/home');
    }
  }

  Future<void> _pickDate() async {
    final now = today();
    final date = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (date != null && mounted) setState(() => _day = date);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _start ~/ 60, minute: _start % 60),
    );
    if (t != null && mounted) setState(() => _start = t.hour * 60 + t.minute);
  }

  String? _validateDuration(String? value) {
    if ((value ?? '').isEmpty && _type == WorkoutType.strength) return null;
    final n = int.tryParse(value ?? '');
    return n == null || n < 1 || n > 1440 ? 'Enter 1 to 1,440 minutes' : null;
  }

  @override
  Widget build(BuildContext context) => AppPage(
    appBar: AppBar(
      title: Text(_mode == LogMode.edit ? 'Edit workout' : 'Workout log'),
      actions: [
        if (_found)
          IconButton(
            tooltip: 'Discard changes',
            icon: const Icon(Icons.close),
            onPressed: _discard,
          ),
      ],
    ),
    body: !_found
        ? Center(
            child: StatusView(
              icon: Icons.search_off,
              title: 'Workout not found',
              actionLabel: 'Back to Home',
              onAction: () => context.go('/home'),
            ),
          )
        : SingleChildScrollView(
            padding: const EdgeInsets.all(Gap.m),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_mode != LogMode.edit) ...[
                    SegmentedButton<LogMode>(
                      segments: const [
                        ButtonSegment(
                          value: LogMode.live,
                          label: Text('Live session'),
                        ),
                        ButtonSegment(
                          value: LogMode.past,
                          label: Text('Past workout'),
                        ),
                      ],
                      selected: {_mode},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) => setState(() {
                        _mode = s.first;
                        if (_mode == LogMode.live) {
                          _clock.start();
                        } else {
                          _clock.stop();
                        }
                      }),
                    ),
                    const SizedBox(height: Gap.m),
                  ],
                  TextFormField(
                    key: _titleKey,
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Workout title',
                      hintText: 'Full-body workout',
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? 'Please enter a title'
                        : null,
                  ),
                  const SizedBox(height: Gap.m),
                  SegmentedButton<WorkoutType>(
                    segments: const [
                      ButtonSegment(
                        value: WorkoutType.strength,
                        label: Text('Exercises and sets'),
                      ),
                      ButtonSegment(
                        value: WorkoutType.timed,
                        label: Text('Timed activity'),
                      ),
                    ],
                    selected: {_type},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => setState(() => _type = s.first),
                  ),
                  const SizedBox(height: Gap.m),
                  if (_mode == LogMode.live) ...[
                    Text(
                      'Today · ${formatClock(_elapsed)} elapsed',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: Gap.s),
                    SecondaryButton(
                      label: _clock.isRunning ? 'Pause' : 'Resume',
                      icon: _clock.isRunning ? Icons.pause : Icons.play_arrow,
                      onPressed: () => setState(() {
                        if (_clock.isRunning) {
                          _clock.stop();
                        } else {
                          _clock.start();
                        }
                      }),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: SecondaryButton(
                            label: dayLabel(calendarDaysAgo(_day)),
                            icon: Icons.calendar_today_outlined,
                            onPressed: _pickDate,
                          ),
                        ),
                        const SizedBox(width: Gap.s),
                        Expanded(
                          child: SecondaryButton(
                            label: formatMinutes(_start),
                            icon: Icons.schedule,
                            onPressed: _pickTime,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Gap.m),
                    TextFormField(
                      key: const Key('duration'),
                      controller: _duration,
                      validator: _validateDuration,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      decoration: InputDecoration(
                        labelText: _type == WorkoutType.timed
                            ? 'Duration (minutes)'
                            : 'Duration (minutes, optional)',
                      ),
                    ),
                  ],
                  if (_type == WorkoutType.strength) ...[
                    const SectionTitle('Exercises'),
                    for (final e in _exercises)
                      _ExerciseEditor(
                        key: ObjectKey(e),
                        exercise: e,
                        onRemove: () => setState(() => _exercises.remove(e)),
                      ),
                    SecondaryButton(
                      key: const Key('add-exercise'),
                      icon: Icons.add,
                      label: 'Add exercise',
                      onPressed: _addExercise,
                    ),
                  ],
                  const SizedBox(height: Gap.l),
                  PrimaryButton(
                    key: const Key('save-workout'),
                    label: _mode == LogMode.edit
                        ? 'Save changes'
                        : 'Finish and save',
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
            ),
          ),
  );
}

class _ExerciseEditor extends StatefulWidget {
  const _ExerciseEditor({
    super.key,
    required this.exercise,
    required this.onRemove,
  });
  final _ExerciseDraft exercise;
  final VoidCallback onRemove;
  @override
  State<_ExerciseEditor> createState() => _ExerciseEditorState();
}

class _ExerciseEditorState extends State<_ExerciseEditor> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    e.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  icon: const Icon(Icons.close),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            for (final (index, set) in e.sets.indexed)
              Column(
                key: ObjectKey(set),
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Set ${index + 1}')),
                      const Text('Done'),
                      Checkbox(
                        value: set.done,
                        onChanged: (v) => setState(() => set.done = v ?? false),
                      ),
                      IconButton(
                        tooltip: 'Remove set',
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: e.sets.length == 1
                            ? null
                            : () => setState(() => e.sets.remove(set)),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: set.reps,
                          decoration: const InputDecoration(labelText: 'Reps'),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          validator: (v) => (int.tryParse(v ?? '') ?? 0) < 1
                              ? 'Enter reps'
                              : null,
                          onChanged: (v) => set.reps = v,
                        ),
                      ),
                      const SizedBox(width: Gap.s),
                      Expanded(
                        child: TextFormField(
                          initialValue: set.kg,
                          decoration: const InputDecoration(
                            labelText: 'kg (optional)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return null;
                            final n = double.tryParse(v.replaceAll(',', '.'));
                            return n == null || !n.isFinite || n < 0
                                ? 'Enter a weight ≥ 0'
                                : null;
                          },
                          onChanged: (v) => set.kg = v,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.s),
                ],
              ),
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
              onPressed: () => setState(() {
                final last = e.sets.last;
                e.sets.add(_SetDraft(reps: last.reps, kg: last.kg));
              }),
            ),
          ],
        ),
      ),
    );
  }
}
