# Fitness and Habit Tracker

[![CI](https://github.com/kabeerkhanniazi/mad_project/actions/workflows/ci.yml/badge.svg)](https://github.com/kabeerkhanniazi/mad_project/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase)
![Riverpod](https://img.shields.io/badge/state-Riverpod-5C6BC0)
![Drift](https://img.shields.io/badge/offline-Drift%20SQLite-2E7D32)
![Coverage](https://img.shields.io/badge/coverage-92%25-brightgreen)
![Android](https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android)

**One app for workouts, GPS runs, habits and your watch, with friends to keep you going.**

CS 442 Mobile Application Development, Fall 2026 final project, by Rafia Naeem, Kabeer Khan and
Muzaffar. Built for a student who runs, lifts and keeps habits, and wears a Zero Luna watch whose own
app shares its readings with nothing else.

<img src="docs/demo.gif" alt="A tour of the app on a Redmi A5: Summary, Train, Record, the watch, the camera heart rate, steps, events, contests and habits" width="300">

## Screens

| Summary | Community | Zero Luna watch | Steps |
|:---:|:---:|:---:|:---:|
| <img src="docs/screens/summary-light.png" width="180" alt="Summary with activity rings, habits and health readings"> | <img src="docs/screens/community-light.png" width="180" alt="Community feed with a shared run and kudos"> | <img src="docs/screens/watch-light.png" width="180" alt="The Zero Luna screen with heart rate and blood pressure"> | <img src="docs/screens/steps-light.png" width="180" alt="Steps and the daily goal"> |
| **Train** | **Habits** | **Progress** | **Sign in** |
| <img src="docs/screens/workouts-dark.png" width="180" alt="Workout history in dark mode"> | <img src="docs/screens/habits-dark.png" width="180" alt="Habits in dark mode"> | <img src="docs/screens/progress-dark.png" width="180" alt="Progress charts in dark mode"> | <img src="docs/screens/login-dark.png" width="180" alt="Sign in in dark mode"> |

Each of these screens is also rendered in the other theme in `docs/screens/`. The pictures are Flutter renders at the
phone's size (360 x 820) made by `flutter test tool/capture_screens_test.dart`; the GIF is the real
app on the phone.

## Features

| Area | What it does |
|---|---|
| Summary | Activity rings (active minutes, steps, habits), today's habits to tick, steps, the weekly target, the latest heart rate and blood pressure, recent activities |
| Train | Log a live or past workout with exercises and sets; history with search and favourites; the [wger](https://wger.de) exercise catalogue, saved on the phone for offline use |
| Record | Run, walk or ride with GPS on an OpenStreetMap map: pause and resume, GPS jumps filtered out, keeps recording with the screen off, live heart rate from the watch |
| Zero Luna watch | Connects over Bluetooth LE to the watch the phone already pairs through Zero Health; measures heart rate and blood pressure and keeps a history |
| Heart rate without the watch | A fingertip over the back camera with the flash on for 15 seconds |
| Steps | The phone's own step sensor, with a daily goal and streak |
| Reminders | A daily reminder and one per habit, as phone notifications in the phone's time zone, kept after a restart |
| Community | A feed of posts and shared activities with their route, kudos and comments; events to join; distance contests with a leaderboard |
| Accounts | Email sign-in, sign-up and password reset with Firebase; every private screen sends a signed-out user to Sign in |
| Habits, Progress, Settings | Habits with weekdays, streaks and reminders; weekly and monthly totals; theme, targets, data reset |

Not built: **photo posts**. Firebase Storage needs the paid Blaze plan, and the course allows no paid
services. Exercise video clips were also left out.

### Hardware

| Feature | Used for | Code |
|---|---|---|
| GPS | Recording routes, with a foreground service for the screen-off case | `lib/data/datasources/device/geolocator_location_service.dart` |
| Notifications | Daily and habit reminders, the recording notification | `lib/data/datasources/device/local_notification_service.dart` |
| Camera and flash | Heart rate from the fingertip (autocorrelation of brightness) | `lib/data/datasources/device/camera_pulse_sensor.dart`, `lib/domain/usecases/estimate_pulse.dart` |
| Bluetooth LE | The Zero Luna watch (MoYoung protocol) | `lib/data/datasources/watch/` |
| Step sensor | Daily steps | `lib/data/datasources/device/pedometer_step_counter.dart` |

Each permission is asked the first time it is needed, and a refusal says how to fix it
("Open settings"). The list of permissions and where every kind of data is kept is in
[`docs/release/privacy.md`](docs/release/privacy.md).

## Design

The screens were drawn in Figma first ([mockups](https://www.figma.com/design/TRsyG7SMR4Ow1MwDWeKEs4),
page "Mockups v1"), then built. Left: the wireframe; right: the app on the phone.

| Summary: Figma | Summary: app | Record: Figma | Record: app |
|:---:|:---:|:---:|:---:|
| <img src="docs/design/summary-figma.png" width="180" alt="Summary wireframe"> | <img src="docs/design/summary-final.png" width="180" alt="Summary in the app"> | <img src="docs/design/record-figma.png" width="180" alt="Record wireframe"> | <img src="docs/design/record-final.png" width="180" alt="Record in the app"> |

What changed and why:
- **Tab bar.** The mockups had a You tab. The Community features needed a tab, so Community took a
  place, Progress moved into Summary, and Settings opens from the profile button.
- **Summary.** The Health tiles now show the newest reading from the watch or the camera; the "Luna
  connected" line moved to the watch screen, where connecting happens.
- **Record.** The app checks location first: when it is off or refused, the sheet explains why and
  offers the one button that fixes it, instead of a Start button that cannot work.
- **Accessibility.** A contrast check found the "Show all habits" link at 3.1:1 in light and 4.2:1 in
  dark, below the 4.5:1 that small text needs. The dark tint changed from #0A84FF to #409CFF and the
  link became semibold. `test/widget/summary_test.dart` checks contrast and tap targets on Summary.

## Architecture

```
lib/
  app/            router (GoRouter, 23 routes and the login guard), theme, palette
  core/di/        get_it: the one place that picks each implementation
  domain/         entities, repository and service contracts, use cases (plain Dart)
  data/           Drift tables and repositories, wger REST + Freezed, Firebase, device and watch services
  presentation/   screens, Riverpod providers and notifiers, widgets
```

- **State: Riverpod.** Providers are read without a `BuildContext`, and tests swap any of them. Drift
  and Firestore streams become loading, error and data (`AsyncValue`) with no extra code.
- **Dependency injection: get_it.** `lib/core/di/injection.dart` decides which class fulfils each
  contract. Tests pass an in-memory database and fakes there, and no screen changes.
- **Diagrams:** the navigation map, one piece of data from the screen to the API and the cache, and
  the layers are in [`docs/diagrams.md`](docs/diagrams.md).

### Data and offline

| Data | Kept in | Offline |
|---|---|---|
| Workouts, habits, settings, activities, readings, steps | Drift (SQLite on the phone, schema 6 with migrations) | Always available |
| Exercise catalogue | wger REST API (Freezed models), copied into Drift | Shows the saved copy with "Offline · showing exercises saved X ago" |
| Accounts | Firebase Authentication | Stays signed in |
| Community | Cloud Firestore, protected by [`firestore.rules`](firestore.rules) | Firestore's copy on the phone; posts made offline are sent later |

## Quality

| Check | Result |
|---|---|
| Unit tests | 77 (`test/unit`) |
| Widget tests | 54 (`test/widget`) |
| Integration tests | 3 on the phone (`integration_test`): sign-up through the guard, a GPS walk, a Community post |
| Line coverage | 92% (CI fails below 60%) |
| CI | GitHub Actions on every push: analyze, test with coverage, coverage gate, HTML report |
| Milestones | Tags `milestone-3` (data lab) and `milestone-4` (final) |

```sh
flutter analyze
flutter test                      # unit and widget tests, no phone or network needed
flutter test --coverage           # coverage/lcov.info
flutter test integration_test -d <device id> --no-uninstall   # on a phone; keeps the app's data
```

The tests use fakes for Firebase, GPS, the watch, the camera, the step sensor and notifications, so
they run anywhere. CI cannot run the integration tests: they need a device.

## Build and run

Needs Flutter 3.50.2 and an Android phone with Android 8.0 or later.

1. **Firebase.** The config file is not in git. In the [Firebase console](https://console.firebase.google.com),
   create a project, turn on Authentication with Email/Password and create a Firestore database. Add an
   Android app with the package `edu.cs442.fitness_habit_tracker` and save its `google-services.json`
   in `android/app/`. Paste [`firestore.rules`](firestore.rules) into Firestore, Rules, and publish.
2. `flutter pub get`, then `flutter run -d <device id>`.
3. The watch features need a Zero Luna paired with the phone in the Zero Health app. Everything else
   works without it.

After changing a Drift table or a Freezed model: `dart run build_runner build --delete-conflicting-outputs`.

### Release

The upload key stays outside the repository. Create it with
`keytool -genkey -v -keystore <outside the repo>/fitness-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`,
then write `android/key.properties` (git-ignored) with `storePassword`, `keyPassword`, `keyAlias` and
`storeFile`. `flutter build appbundle --release` signs with it; without the file, the build falls back
to the debug key so CI and teammates can still build.

**Download:** the signed app bundle (`.aab`) and APK are attached to the
[latest release](https://github.com/kabeerkhanniazi/mad_project/releases/latest). The APK installs
on any Android 8.0+ phone (allow "Install unknown apps" for your browser or file manager).

The release pack (store listing with the Play Console answers, privacy page, icon, feature graphic,
screenshots) is in [`docs/release/`](docs/release/). The app is not published on Google Play: that
needs a paid developer account, and the steps still missing for a real submission are listed in
[`store-listing.md`](docs/release/store-listing.md#before-a-real-play-submission).

## Credits

- Maps: © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors.
- Exercises: [wger](https://wger.de) (CC-BY-SA), with each exercise's author shown in the app.
- Font: [Inter](https://rsms.me/inter/) (SIL Open Font License, `assets/fonts/Inter/LICENSE.txt`).
- The watch protocol was learned from the open-source [Gadgetbridge](https://codeberg.org/Freeyourgadget/Gadgetbridge)
  project and checked against packets recorded from the watch.

For general fitness and habit tracking only. Heart rate, blood pressure and steps are estimates,
not medical measurements.
