import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint, listEquals;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'core/di/injection.dart';
import 'presentation/providers/reminders_providers.dart';
import 'presentation/providers/settings_providers.dart';
import 'presentation/providers/steps_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Reads android/app/google-services.json, which stays out of git.
  await Firebase.initializeApp();
  await configureDependencies();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key, this.router});
  final GoRouter? router;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The phone's reminders follow the habits and Settings: when the plan
    // changes (a new reminder time, a habit archived), schedule it again.
    ref.listen(reminderPlanProvider, (before, plan) {
      if (plan == null || listEquals(before, plan)) return;
      ref
          .read(notificationServiceProvider)
          .schedule(plan)
          .catchError((Object e) => debugPrint('Reminders not scheduled: $e'));
    });
    // Steps from the phone's sensor are stored while the app runs.
    ref.watch(stepSyncProvider);
    return MaterialApp.router(
      title: 'Fitness and Habit Tracker',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      darkTheme: appDarkTheme,
      themeMode: ref.watch(settingsProvider.select((s) => s.theme)),
      routerConfig: router ?? appRouter,
    );
  }
}
