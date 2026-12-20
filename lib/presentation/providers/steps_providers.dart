import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../core/utils/format.dart';
import '../../domain/repositories/steps_repository.dart';
import '../../domain/services/step_counter.dart';
import 'settings_providers.dart';

final stepCounterProvider = Provider<StepCounter>(
  (ref) => getIt<StepCounter>(),
);

final stepsRepositoryProvider = Provider<StepsRepository>(
  (ref) => getIt<StepsRepository>(),
);

/// Steps the phone counted, by day.
final stepDaysProvider = StreamProvider<Map<DateTime, int>>(
  (ref) => ref.watch(stepsRepositoryProvider).watchDays(),
);

/// Whether the phone may count steps. The Steps screen asks.
class StepAccessNotifier extends AsyncNotifier<StepAccess> {
  @override
  Future<StepAccess> build() => ref.read(stepCounterProvider).check();

  Future<void> request() async =>
      state = AsyncData(await ref.read(stepCounterProvider).request());

  /// The sensor stream failed: this phone has no step sensor.
  void noSensor() => state = const AsyncData(StepAccess.unavailable);
}

final stepAccessProvider =
    AsyncNotifierProvider<StepAccessNotifier, StepAccess>(
      StepAccessNotifier.new,
    );

/// While the app runs with tracking on and the permission given, every
/// reading of the step sensor is stored. MyApp keeps this alive.
final stepSyncProvider = Provider<void>((ref) {
  final tracking = ref.watch(settingsProvider.select((s) => s.tracking));
  final access = ref.watch(stepAccessProvider).valueOrNull;
  if (!tracking || access != StepAccess.granted) return;
  final repository = ref.read(stepsRepositoryProvider);
  final sub = ref
      .read(stepCounterProvider)
      .totals()
      .listen(
        (total) => repository.record(total, DateTime.now()),
        onError: (Object _) => ref.read(stepAccessProvider.notifier).noSensor(),
      );
  ref.onDispose(sub.cancel);
});

/// Steps on a day (0 = today), or null when not tracked. Once the phone has
/// counted, every number is real; until then the sample readings the app
/// started with fill the screens.
final stepsOnDayProvider = Provider<int? Function(int daysAgo)>((ref) {
  final settings = ref.watch(settingsProvider);
  final counted =
      ref.watch(stepDaysProvider).valueOrNull ?? const <DateTime, int>{};
  if (counted.isEmpty) return settings.stepsOnDay;
  return (daysAgo) =>
      !settings.tracking && daysAgo == 0 ? null : counted[dateDaysAgo(daysAgo)];
});

/// True once the numbers come from this phone's sensor.
final realStepsProvider = Provider<bool>(
  (ref) => ref.watch(stepDaysProvider).valueOrNull?.isNotEmpty ?? false,
);
