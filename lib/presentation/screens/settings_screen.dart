/// S12 Settings and profile (template: LIST of settings tiles plus an avatar
/// at the top). Targets, reminders, theme, permissions and the account.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/format.dart';
import '../../app/spacing.dart';
import '../providers/activities_providers.dart' show locationServiceProvider;
import '../providers/auth_providers.dart';
import '../providers/reminders_providers.dart';
import '../providers/settings_providers.dart';
import '../../domain/repositories/settings_repository.dart';
import '../widgets/app_card.dart';
import '../widgets/disclaimer_text.dart';
import '../widgets/screen_body.dart';
import '../widgets/section_title.dart';
import 'result_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  SettingsRepository get _settings => ref.read(settingsRepositoryProvider);

  /// Waits for a settings write; a failure shows a message instead of
  /// silently losing the change. The stream redraws the screen on success.
  Future<void> _save(Future<void> write) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await write;
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
  }

  Future<void> _editName() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) =>
          _NameDialog(initial: ref.read(settingsProvider).name),
    );
    if (name != null && mounted) _save(_settings.update(name: name));
  }

  Future<void> _pickTarget() async {
    final target = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Weekly workout target'),
        children: [
          for (var n = 1; n <= 7; n++)
            ListTile(
              title: Text(plural(n, 'session')),
              trailing: n == ref.read(settingsProvider).weeklyWorkoutTarget
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.pop(context, n),
            ),
        ],
      ),
    );
    if (target != null && mounted) {
      _save(_settings.update(weeklyTarget: target));
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: ref.read(settingsProvider).reminderMinutes ~/ 60,
        minute: ref.read(settingsProvider).reminderMinutes % 60,
      ),
    );
    if (time != null && mounted) {
      _save(_settings.update(reminderMinutes: time.hour * 60 + time.minute));
    }
  }

  /// Android 13+ asks once or twice; after that only Settings can change
  /// it, so a refusal says where to go.
  Future<bool> _askForNotifications() async {
    final messenger = ScaffoldMessenger.of(context);
    final openSettings = ref.read(locationServiceProvider).openAppSettings;
    final allowed = await ref
        .read(notificationServiceProvider)
        .requestPermission();
    if (!allowed) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              'Notifications are off for this app, so reminders will not show.',
            ),
            action: SnackBarAction(label: 'Settings', onPressed: openSettings),
          ),
        );
    }
    return allowed;
  }

  Future<void> _testReminder() async {
    if (!await _askForNotifications()) return;
    await ref
        .read(notificationServiceProvider)
        .showNow(
          title: 'Time to log today',
          body: 'Tick your habits and log your workout.',
        );
  }

  Future<void> _pickTheme() async {
    final mode = await showDialog<ThemeMode>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Theme'),
        children: [
          for (final m in ThemeMode.values)
            ListTile(
              title: Text(_themeLabel(m)),
              trailing: m == ref.read(settingsProvider).theme
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.pop(context, m),
            ),
        ],
      ),
    );
    if (mode != null && mounted) _save(_settings.update(theme: mode));
  }

  static String _themeLabel(ThemeMode m) => switch (m) {
    ThemeMode.system => 'Same as the phone',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  /// Welcome first, then sign out, so the guard never shows Sign in.
  Future<void> _signOut() async {
    final auth = ref.read(authRepositoryProvider);
    context.go('/');
    await auth.signOut();
  }

  Future<void> _clearData() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => const _ClearDataDialog(),
    );
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      final messenger = ScaffoldMessenger.of(context);
      try {
        // Every table in one transaction: all of it is cleared, or none.
        await _settings.clearAllData();
      } catch (e) {
        messenger.showSnackBar(SnackBar(content: Text('Could not clear: $e')));
        return;
      }
      if (mounted) context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    return AppPage(
      appBar: AppBar(title: const Text('Settings & profile')),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
          // Avatar at the top.
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                settings.name.isEmpty
                    ? '?'
                    : settings.name.characters.first.toUpperCase(),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: Gap.m),
          Text(
            settings.name,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          Text(
            'Signed in as ${settings.email}',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),

          const SectionTitle('Profile and targets'),
          AppCard(
            icon: Icons.person_outline,
            title: 'Display name',
            subtitle: settings.name,
            onTap: _editName,
          ),
          AppCard(
            icon: Icons.flag_outlined,
            title: 'Weekly workout target',
            subtitle: plural(settings.weeklyWorkoutTarget, 'session'),
            onTap: _pickTarget,
          ),
          AppCard(
            icon: Icons.directions_walk,
            title: 'Daily step goal',
            subtitle: '${formatCount(settings.stepGoal)} steps',
            onTap: () => context.push('/steps'),
          ),

          const SectionTitle('Devices'),
          AppCard(
            icon: Icons.watch,
            title: 'Zero Luna watch',
            subtitle: 'Heart rate and blood pressure over Bluetooth',
            onTap: () => context.push('/watch'),
          ),

          const SectionTitle('Preferences'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  key: const Key('settings-reminder'),
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Daily reminder'),
                  subtitle: const Text(
                    'A notification every day at the time below',
                  ),
                  value: settings.dailyReminder,
                  onChanged: (v) async {
                    if (v) await _askForNotifications();
                    if (mounted) _save(_settings.update(reminder: v));
                  },
                ),
                if (settings.dailyReminder)
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: const Text('Reminder time'),
                    subtitle: Text(formatMinutes(settings.reminderMinutes)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _pickTime,
                  ),
                ListTile(
                  key: const Key('settings-test-reminder'),
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Send a test reminder'),
                  subtitle: const Text('Shows one notification now'),
                  onTap: _testReminder,
                ),
              ],
            ),
          ),
          AppCard(
            icon: Icons.dark_mode_outlined,
            title: 'Theme',
            subtitle: _themeLabel(settings.theme),
            onTap: _pickTheme,
          ),
          AppCard(
            icon: Icons.calendar_month_outlined,
            title: 'Week begins',
            subtitle: 'Monday',
          ),
          AppCard(
            icon: Icons.public,
            title: 'Timezone',
            subtitle: '${DateTime.now().timeZoneName} (from this phone)',
          ),
          const AppCard(icon: Icons.straighten, title: 'Units', subtitle: 'kg'),

          const SectionTitle('Permissions and privacy'),
          AppCard(
            icon: Icons.sensors,
            title: settings.tracking
                ? 'Step tracking: on'
                : 'Step tracking: off',
            subtitle:
                'Uses the activity permission. '
                'Refusing it never blocks workouts or habits.',
            onTap: () => context.push('/steps'),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.s),
            child: Text(
              'Activity and preferences stay in memory for this lab session.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: DisclaimerText(),
          ),

          // Lets the instructor open every result screen from the app.
          const SectionTitle('Screen states (lab preview)'),
          AppCard(
            icon: ResultKind.success.icon,
            title: 'Success screen',
            subtitle: 'Preview a successful action',
            onTap: () => context.push('/result/success'),
          ),
          AppCard(
            icon: ResultKind.empty.icon,
            title: 'Empty screen',
            subtitle: 'Shown when a list has nothing to show',
            onTap: () => context.push('/result/empty'),
          ),
          AppCard(
            icon: ResultKind.error.icon,
            title: 'Error screen',
            subtitle: 'Preview a loading error',
            onTap: () => context.push('/result/error'),
          ),

          const SizedBox(height: Gap.s),
          const Divider(),
          TextButton(
            key: const Key('sign-out'),
            onPressed: _signOut,
            child: const Text('Sign out'),
          ),
          TextButton(
            onPressed: _clearData,
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: const Text('Clear demo data'),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  String? _error;
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Display name'),
    content: TextField(
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(labelText: 'Display name', errorText: _error),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final name = _name.text.trim();
          if (name.isEmpty) {
            setState(() => _error = 'Enter a display name');
            return;
          }
          Navigator.pop(context, name);
        },
        child: const Text('Save'),
      ),
    ],
  );
}

class _ClearDataDialog extends StatefulWidget {
  const _ClearDataDialog();

  @override
  State<_ClearDataDialog> createState() => _ClearDataDialogState();
}

class _ClearDataDialogState extends State<_ClearDataDialog> {
  final _confirmation = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Clear demo data?'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'This clears this session’s workouts, habits, sample readings and settings. Type DELETE to confirm.',
        ),
        const SizedBox(height: Gap.m),
        TextField(
          controller: _confirmation,
          decoration: InputDecoration(
            labelText: 'Confirmation',
            errorText: _error,
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
        onPressed: () {
          if (_confirmation.text.trim() == 'DELETE') {
            Navigator.pop(context, true);
          } else {
            setState(() => _error = 'Type DELETE to confirm');
          }
        },
        child: const Text('Delete everything'),
      ),
    ],
  );
}
