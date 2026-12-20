/// Every route of the app, in one file. One GoRoute per screen.
///
///   go to a screen:   context.push('/steps');
///   go back:          context.pop();
///   switch tab:       context.go('/habits');
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/di/injection.dart';
import '../domain/entities/entities.dart';
import '../domain/repositories/auth_repository.dart';

import '../presentation/screens/activity_detail_screen.dart';
import '../presentation/screens/camera_heart_screen.dart';
import '../presentation/screens/community_screen.dart';
import '../presentation/screens/event_detail_screen.dart';
import '../presentation/screens/exercise_catalogue_screen.dart';
import '../presentation/screens/exercise_detail_screen.dart';
import '../presentation/screens/habit_editor_screen.dart';
import '../presentation/screens/habits_screen.dart';
import '../presentation/screens/summary_screen.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/post_detail_screen.dart';
import '../presentation/screens/progress_screen.dart';
import '../presentation/screens/record_screen.dart';
import '../presentation/screens/result_screen.dart';
import '../presentation/screens/settings_screen.dart';
import '../presentation/screens/steps_screen.dart';
import '../presentation/screens/watch_screen.dart';
import '../presentation/screens/weekly_summary_screen.dart';
import '../presentation/screens/welcome_screen.dart';
import '../presentation/screens/workout_detail_screen.dart';
import '../presentation/screens/workout_history_screen.dart';
import '../presentation/screens/workout_log_screen.dart';
import '../presentation/widgets/app_shell.dart';

final appRouter = createRouter();

/// The screens a signed-out user may open. Everything else needs an account.
const publicPaths = {'/', '/welcome', '/login'};

/// The login guard: a signed-out user who opens a private screen goes to
/// Sign in, which returns to that screen afterwards (?from=...).
String? authRedirect({required bool signedIn, required Uri location}) {
  if (signedIn || publicPaths.contains(location.path)) return null;
  return Uri(
    path: '/login',
    queryParameters: {'from': location.toString()},
  ).toString();
}

/// Tells GoRouter to run the guard again when someone signs in or out.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(Stream<AppUser?> changes) {
    _sub = changes.listen((_) => notifyListeners());
  }
  late final StreamSubscription<AppUser?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRouter createRouter({String? initial, AuthRepository? auth}) {
  final session = auth ?? getIt<AuthRepository>();
  return GoRouter(
    // Already signed in: the app opens on the dashboard.
    initialLocation: initial ?? (session.currentUser == null ? '/' : '/home'),
    refreshListenable: _AuthRefresh(session.authStateChanges()),
    redirect: (context, state) => authRedirect(
      signedIn: session.currentUser != null,
      location: state.uri,
    ),
    routes: [
      GoRoute(path: '/welcome', redirect: (c, s) => '/'),
      // Welcome and S01 Account access.
      GoRoute(path: '/', builder: (c, s) => const WelcomeScreen()),
      GoRoute(
        path: '/login',
        builder: (c, s) => LoginScreen(
          key: ValueKey(s.uri.toString()),
          createAccount: s.uri.queryParameters['mode'] == 'create',
          from: s.uri.queryParameters['from'],
        ),
      ),

      // The tabs of the bottom NavigationBar (Record opens on top).
      StatefulShellRoute.indexedStack(
        builder: (c, s, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (c, s) => const SummaryScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workouts',
                builder: (c, s) => const WorkoutHistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/community',
                builder: (c, s) => const CommunityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/habits', builder: (c, s) => const HabitsScreen()),
            ],
          ),
        ],
      ),

      // Screens opened on top of the tabs.
      GoRoute(
        // ?mode=live | past for a new workout, ?id=w1 to edit a saved one,
        // ?add=73&name=Bench+press to start with that wger exercise.
        path: '/workouts/log',
        builder: (c, s) => WorkoutLogScreen(
          key: ValueKey(s.uri.toString()),
          mode: s.uri.queryParameters['mode'],
          workoutId: s.uri.queryParameters['id'],
          addExerciseId: s.uri.queryParameters['add'],
          addExerciseName: s.uri.queryParameters['name'],
        ),
      ),
      GoRoute(
        path: '/workouts/:id',
        builder: (c, s) => WorkoutDetailScreen(
          id: s.pathParameters['id']!,
          heroTag: s.extra is String ? s.extra as String : null,
        ),
      ),
      GoRoute(
        // ?pick=true when the workout log is waiting for an exercise.
        path: '/exercises',
        builder: (c, s) => ExerciseCatalogueScreen(
          key: ValueKey(s.uri.toString()),
          picking: s.uri.queryParameters['pick'] == 'true',
        ),
      ),
      GoRoute(
        path: '/exercises/:id',
        builder: (c, s) =>
            ExerciseDetailScreen(exerciseId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/habits/edit',
        builder: (c, s) => HabitEditorScreen(
          key: ValueKey(s.uri.toString()),
          habitId: s.uri.queryParameters['id'],
        ),
      ),
      GoRoute(path: '/steps', builder: (c, s) => const StepsScreen()),
      // Full screen, above the tabs, like Strava's recorder.
      GoRoute(path: '/record', builder: (c, s) => const RecordScreen()),
      GoRoute(
        path: '/activities/:id',
        builder: (c, s) => ActivityDetailScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/community/posts/:id',
        builder: (c, s) => PostDetailScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/community/events/:id',
        builder: (c, s) => EventDetailScreen(id: s.pathParameters['id']!),
      ),
      // Opened from Summary's Today section.
      GoRoute(path: '/progress', builder: (c, s) => const ProgressScreen()),
      // Heart rate without the watch: the phone camera.
      GoRoute(
        path: '/heart/camera',
        builder: (c, s) => const CameraHeartScreen(),
      ),
      // The Zero Luna watch: heart rate and blood pressure.
      GoRoute(path: '/watch', builder: (c, s) => const WatchScreen()),
      GoRoute(path: '/summary', builder: (c, s) => const WeeklySummaryScreen()),
      GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),

      // Success, empty and error screens.
      GoRoute(
        path: '/result/:kind',
        builder: (c, s) => ResultScreen(
          kind: ResultKind.fromName(s.pathParameters['kind']!),
          title: s.uri.queryParameters['title'],
          message: s.uri.queryParameters['message'],
          next: s.uri.queryParameters['next'],
        ),
      ),
    ],
  );
}
