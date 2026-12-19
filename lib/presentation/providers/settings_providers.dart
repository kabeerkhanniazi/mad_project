import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/tracker_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// The repository comes from get_it; tests can still override this provider.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => getIt<SettingsRepository>(),
);

/// The stored settings as loading, error or data (an AsyncValue).
final settingsStreamProvider = StreamProvider<TrackerSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// The current settings as a plain value, for screens that only need to
/// show a number or a name. Until the single row has loaded (a few
/// milliseconds) it gives the neutral [clearedSettings].
final settingsProvider = Provider<TrackerSettings>(
  (ref) => ref.watch(settingsStreamProvider).valueOrNull ?? clearedSettings,
);
