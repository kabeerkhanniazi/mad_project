import 'dart:async';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:fitness_habit_tracker/app/router.dart';
import 'package:fitness_habit_tracker/data/datasources/local/app_database.dart';
import 'package:fitness_habit_tracker/domain/repositories/auth_repository.dart';
import 'package:fitness_habit_tracker/domain/repositories/exercises_repository.dart';
import 'package:fitness_habit_tracker/domain/services/location_service.dart';
import 'package:fitness_habit_tracker/domain/services/notification_service.dart';
import 'package:fitness_habit_tracker/domain/services/pulse_sensor.dart';
import 'package:fitness_habit_tracker/domain/services/step_counter.dart';
import 'package:fitness_habit_tracker/data/repositories/firestore_community_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:fitness_habit_tracker/domain/services/watch_service.dart';
import 'package:fitness_habit_tracker/presentation/providers/activities_providers.dart';
import 'package:fitness_habit_tracker/data/sample_data.dart';
import 'package:fitness_habit_tracker/core/di/injection.dart';
import 'package:fitness_habit_tracker/domain/entities/entities.dart';
import 'package:fitness_habit_tracker/main.dart';

// Tests read provider values with .requireValue (an AsyncValue extension).
export 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncValueX;

/// The catalogue without a network: the 20 sample exercises, in name order.
/// Set [error] to make every call fail like a broken connection.
class FakeExercisesRepository implements ExercisesRepository {
  FakeExercisesRepository({this.error, this.savedAt});
  ApiException? error;

  /// Set to answer like the copy saved on the phone while offline.
  DateTime? savedAt;
  int calls = 0;

  @override
  Future<ExerciseCatalogue> fetchAll() async {
    calls++;
    if (error != null) throw error!;
    return ExerciseCatalogue(
      [...sampleExercises]..sort((a, b) => a.name.compareTo(b.name)),
      savedAt: savedAt,
      offlineReason: savedAt == null ? null : 'No connection',
    );
  }

  @override
  Future<Exercise?> fetchById(String id) async {
    calls++;
    if (error != null) throw error!;
    return exerciseById(id);
  }
}

/// Accounts without Firebase. [accounts] maps each email to its password.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? user}) : _user = user;

  /// The user the tests start with when they are signed in.
  static const runner = AppUser(
    uid: 'u-runner',
    email: 'runner@example.com',
    displayName: 'Sara Ahmed',
  );

  final accounts = <String, String>{};
  final resetRequests = <String>[];
  AppUser? _user;
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> authStateChanges() => _changes.stream;

  void _set(AppUser? user) {
    _user = user;
    _changes.add(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    if (accounts[email] != password) {
      throw AuthException('Email or password is incorrect');
    }
    final user = AppUser(uid: 'u-$email', email: email, displayName: '');
    _set(user);
    return user;
  }

  @override
  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    if (accounts.containsKey(email)) {
      throw AuthException('An account already uses this email');
    }
    accounts[email] = password;
    final user = AppUser(uid: 'u-$email', email: email, displayName: name);
    _set(user);
    return user;
  }

  @override
  Future<void> sendPasswordReset(String email) async =>
      resetRequests.add(email);

  @override
  Future<void> signOut() async => _set(null);
}

/// GPS without a phone: tests choose the permission answer and push fixes.
class FakeLocationService implements LocationService {
  LocationAccess access = LocationAccess.granted;

  /// What the permission dialog answers.
  LocationAccess afterRequest = LocationAccess.granted;
  final fixes = StreamController<TrackPoint>.broadcast();
  int requests = 0;

  @override
  Future<LocationAccess> check() async => access;

  @override
  Future<LocationAccess> request() async {
    requests++;
    return access = afterRequest;
  }

  @override
  Stream<TrackPoint> track() => fixes.stream;

  @override
  Stream<TrackPoint> preview() => fixes.stream;

  @override
  Future<TrackPoint?> lastKnown() async => null;

  int settingsOpened = 0;

  @override
  Future<void> openAppSettings() async => settingsOpened++;

  @override
  Future<void> openLocationSettings() async {}
}

/// The Zero Luna without Bluetooth: tests choose what it answers.
class FakeWatchService implements WatchService {
  WatchStatus _status = const WatchStatus(WatchLink.disconnected);
  final _changes = StreamController<WatchStatus>.broadcast();

  bool bluetoothOn = true;
  WatchException? connectError, measureError;
  int heartRate = 68;
  BloodPressure pressure = (systolic: 117, diastolic: 77);

  /// Set it to hold a heart-rate measurement until the test completes it.
  Completer<int>? pendingHeartRate;

  /// Tests push live heart rate here; the recorder listens while connected.
  final live = StreamController<int>.broadcast();

  @override
  WatchStatus get status => _status;

  @override
  Stream<WatchStatus> statusChanges() => _changes.stream;

  void _set(WatchStatus s) {
    _status = s;
    _changes.add(s);
  }

  @override
  Future<void> connect() async {
    if (!bluetoothOn) {
      _set(const WatchStatus(WatchLink.bluetoothOff));
      return;
    }
    if (connectError != null) throw connectError!;
    _set(const WatchStatus(WatchLink.connected, name: 'LUNA', battery: 49));
  }

  @override
  Future<void> disconnect() async =>
      _set(const WatchStatus(WatchLink.disconnected));

  @override
  Future<void> turnOnBluetooth() async {
    bluetoothOn = true;
    _set(const WatchStatus(WatchLink.disconnected));
  }

  @override
  Future<int> measureHeartRate() async {
    if (measureError != null) throw measureError!;
    return pendingHeartRate?.future ?? heartRate;
  }

  @override
  Future<BloodPressure> measureBloodPressure() async {
    if (measureError != null) throw measureError!;
    return pressure;
  }

  @override
  Stream<int> liveHeartRate() => live.stream;
}

/// Notifications without a phone: tests choose the permission answer and
/// read what would be scheduled or shown.
class FakeNotificationService implements NotificationService {
  bool allowed = true;
  int requests = 0;

  /// The reminders as last scheduled, and how many times that happened.
  List<Reminder> scheduled = const [];
  int schedules = 0;
  final shown = <String>[];

  @override
  Future<bool> requestPermission() async {
    requests++;
    return allowed;
  }

  @override
  Future<void> schedule(List<Reminder> reminders) async {
    schedules++;
    scheduled = [...reminders];
  }

  @override
  Future<void> showNow({required String title, required String body}) async =>
      shown.add(title);
}

/// The step sensor without a phone. It starts not allowed, so the screens
/// show the sample readings unless a test grants it and pushes totals.
class FakeStepCounter implements StepCounter {
  StepAccess access = StepAccess.denied;

  /// What the permission prompt answers.
  StepAccess afterRequest = StepAccess.granted;
  final totalsIn = StreamController<int>.broadcast();
  int requests = 0;

  @override
  Future<StepAccess> check() async => access;

  @override
  Future<StepAccess> request() async {
    requests++;
    return access = afterRequest;
  }

  @override
  Stream<int> totals() => totalsIn.stream;
}

/// The camera without a camera: tests push the frames.
class FakePulseSensor implements PulseSensor {
  PulseSensorException? startError;
  StreamController<PulseFrame>? frames;
  int stops = 0;

  @override
  Future<Stream<PulseFrame>> start() async {
    if (startError != null) throw startError!;
    frames = StreamController<PulseFrame>();
    return frames!.stream;
  }

  @override
  Future<void> stop() async {
    stops++;
    // Like the real sensor: close() never completes after a cancel.
    final open = frames;
    frames = null;
    if (open != null) unawaited(open.close());
  }
}

/// A fresh database in memory: nothing is written to disk.
AppDatabase memoryDb() => AppDatabase.forTesting(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

Future<void> loadFonts() async {
  final path =
      "${Platform.environment['FLUTTER_ROOT']!}/bin/cache/artifacts/material_fonts";
  // Inter is the app's font; it ships in assets/fonts/Inter.
  final inter = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(
      Future.value(
        ByteData.sublistView(
          File('assets/fonts/Inter/Inter-$weight.ttf').readAsBytesSync(),
        ),
      ),
    );
  }
  await inter.load();
  for (final entry in {
    'Roboto': ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf'],
    'MaterialIcons': ['MaterialIcons-Regular.otf'],
  }.entries) {
    final loader = FontLoader(entry.key);
    for (final name in entry.value) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(File('$path/$name').readAsBytesSync()),
        ),
      );
    }
    await loader.load();
  }
}

class LabApp {
  LabApp(
    this.tester,
    this.state,
    this.router,
    this.auth,
    this.location,
    this.watch,
    this.notifications,
    this.steps,
    this.pulse,
    this.firestore,
  );
  final WidgetTester tester;
  final ProviderContainer state;
  final GoRouter router;
  final FakeAuthRepository auth;
  final FakeLocationService location;
  final FakeWatchService watch;
  final FakeNotificationService notifications;
  final FakeStepCounter steps;
  final FakePulseSensor pulse;

  /// Firestore in memory: the Community runs on the real repository.
  final FakeFirebaseFirestore firestore;

  static Future<LabApp> open(
    WidgetTester tester,
    String path, {
    double width = 600,
    double height = 900,
    AppDatabase? database,
    List<Override> overrides = const [],
    bool settle = true,
    bool signedIn = true,

    /// Integration tests: keep the phone's real screen size and density, so
    /// the real keyboard and system bars take their real share of it.
    bool deviceView = false,
  }) async {
    if (!deviceView) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, height);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
    // A fresh in-memory database per app, unless a test shares one to
    // simulate a restart. get_it hands it to every repository.
    final db = database ?? memoryDb();
    if (database == null) addTearDown(db.close);
    final location = FakeLocationService();
    final watch = FakeWatchService();
    final notifications = FakeNotificationService();
    final steps = FakeStepCounter();
    final pulse = FakePulseSensor();
    final firestore = FakeFirebaseFirestore();
    // Signed in by default, so the login guard lets every screen open.
    final auth = FakeAuthRepository(
      user: signedIn ? FakeAuthRepository.runner : null,
    );
    await configureDependencies(
      database: db,
      // No real network in tests; a test can pass its own fake instead.
      exercisesRepository: FakeExercisesRepository(),
      auth: auth,
      location: location,
      watch: watch,
      notifications: notifications,
      stepCounter: steps,
      pulse: pulse,
      community: FirestoreCommunityRepository(firestore, auth),
    );
    final container = ProviderContainer(
      // No map tiles: tests have no network.
      overrides: [mapTilesProvider.overrideWithValue(false), ...overrides],
    );
    final router = createRouter(initial: path);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MyApp(router: router),
      ),
    );
    // settle: false lets a test look at the first frame (the loading state).
    if (settle) await tester.pumpAndSettle();
    addTearDown(() {
      router.dispose();
      container.dispose();
    });
    return LabApp(
      tester,
      container,
      router,
      auth,
      location,
      watch,
      notifications,
      steps,
      pulse,
      firestore,
    );
  }

  Future<void> go(String path) async {
    router.go(path);
    await tester.pumpAndSettle();
  }

  Future<void> back() async {
    router.pop();
    await tester.pumpAndSettle();
  }

  Future<void> see(Finder f) async {
    if (f.evaluate().isEmpty) {
      final scroll = find
          .byWidgetPredicate(
            (w) =>
                w is Scrollable &&
                (w.axisDirection == AxisDirection.down ||
                    w.axisDirection == AxisDirection.up),
          )
          .first;
      tester.state<ScrollableState>(scroll).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        f,
        320,
        scrollable: scroll,
        maxScrolls: 70,
      );
    }
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder f) async {
    await see(f);
    await tester.tap(f.first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> textTap(String s) => tap(find.text(s));
  Future<void> tip(String s) => tap(find.byTooltip(s));
  Future<void> key(String s) => tap(find.byKey(Key(s)));
  Finder field(String label) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );
  Future<void> type(Finder f, String text) async {
    await see(f);
    await tester.enterText(f.first, text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }
}
