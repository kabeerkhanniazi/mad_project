import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db/app_database.dart';
import 'db/drift_settings_repository.dart';
import 'sample_data.dart';
import 'settings_repository.dart';

// THE ONE LINE you change when the data source changes:
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(databaseProvider)),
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
