# Fitness and Habit Tracker

[![CI](https://github.com/kabeerkhanniazi/mad_project/actions/workflows/ci.yml/badge.svg)](https://github.com/kabeerkhanniazi/mad_project/actions/workflows/ci.yml)

**CS 442 · Mobile Application Development · Fall 2026**

**Lab — Connect Your Data (Drift and the wger REST API)**

A Flutter app for logging workouts, keeping daily habits and reviewing progress. Workouts, habits and settings are saved in a Drift database on the device, so they survive a restart. The exercise catalogue comes from the public wger API. The first launch fills the new database with the sample records from the previous lab; after that the data is the user's own.

Team members are Rafia Naeem, Kabeer Khan and Muzaffar.

## Run the app

Tested with Flutter 3.50.2 and Dart 3.14.2 on a Redmi A5 (Android 15). Open this folder (the one containing `pubspec.yaml`) and run these commands.

```sh
flutter pub get
dart run build_runner build   # only after changing a Drift table or a Freezed model
```

The generated files (`*.g.dart`, `*.freezed.dart`) are committed, so `build_runner` is only needed after a table or a model changes.

### Firebase

Sign-in uses Firebase Authentication, and public profiles live in Cloud Firestore. The Firebase config file holds the project's API key, so it is **not in git** (see `.gitignore`). To build the app yourself:

1. In the [Firebase console](https://console.firebase.google.com), create a project, turn on **Authentication → Email/Password**, and create a **Firestore** database.
2. Add an Android app with the package name `edu.cs442.fitness_habit_tracker` and save its `google-services.json` in `android/app/`.
3. Paste [`firestore.rules`](firestore.rules) into **Firestore → Rules** and publish.

The tests and CI never talk to Firebase: they use fakes.

### Windows desktop (earlier labs)

```sh
flutter run -d windows
```

This project has no Firebase config for Windows, so the final app runs on Android. The earlier labs ran on Windows, which needs Visual Studio with **Desktop development with C++**, and **Developer Mode** turned on (`start ms-settings:developers`) because the database plugins use symlinks. The database file is `%APPDATA%\com.example\fitness_habit_tracker\fitness_db.sqlite`.

### Android phone over USB

1. On the phone, open **Settings → About phone** and tap **Build number** seven times to unlock **Developer options**.
2. In **Developer options**, turn on **USB debugging**. Connect the phone with a USB cable and allow the computer when the phone asks.
3. On the computer, run `flutter doctor --android-licenses` once, then `flutter devices`. The phone appears in the list with an ID.
4. Run `flutter run -d DEVICE_ID`.

The app keeps its database in its private storage on the phone. Uninstalling the app deletes it. The catalogue needs an internet connection; the manifest includes the `INTERNET` permission.

### API address and key

The wger catalogue is public and needs no key. The address can be changed at run time, and a key is only sent if one is given. Never type a key into a committed file.

```sh
flutter run -d windows --dart-define=API_BASE=https://wger.de/api/v2 --dart-define=API_KEY=yourkey
```

Web is not set up yet (see [Not done yet](#not-done-yet)).

From Welcome, choose **Get started** to create an account, or **I already have an account**. Accounts are real Firebase accounts: the password goes to Firebase only and never into the app's database. **Forgot password?** sends a reset email. A signed-out user who opens any other screen is sent to Sign in, and returns to that screen afterwards. Step readings come from the supplied samples until the pedometer lab. Reminder times are saved preferences; notifications come in a later lab.

## Quick demonstration

1. On **Home**, tap **Log past workout** and try **Finish and save** with a blank title. Enter **Campus run**, select **Timed activity**, enter **25** minutes, then save. Home shows **Saved** and the new card appears first.
2. Open **Campus run**. Check its duration, mark it as a favourite and use the pencil to rename it. Open **Workouts**, search for the new name and select **Favourites**.
3. On the detail screen, cancel a deletion, then confirm it. Tap **Undo** to restore the record. Swiping a workout card to the left offers the same confirmation and undo. Home, History and the current week’s total all read the change.
4. In **Settings**, change the weekly target or switch to **Dark**. In **Habits**, tick a scheduled habit, then check **Home** and **Progress**.
5. Close the app completely and open it again. Campus run (or its new name), the favourite, the tick and the theme are all still there.
6. Open **Workouts → Browse exercises**. The list loads from wger. Open an exercise, tap **Add to workout**, add reps and save. Turn off Wi-Fi and restart the app: the catalogue shows **Could not load exercises · No connection** with **Retry**, while the saved workout still shows the exercise name. Turn Wi-Fi on and tap **Retry**.

## Data

**Path: Mixed.** Path A (Drift) keeps the user's own records on the device: workouts, habits with their daily ticks, and settings. Path C (REST) reads the exercise catalogue from the public [wger API](https://wger.de/api/v2/). Screens talk only to repository classes, never to Drift or HTTP directly.

### Data Map

| Screen | Data it shows or changes | Source | Read, Add, Update, Delete |
|---|---|---|---|
| Welcome | Nothing stored | none | — |
| Account access | Display name and email after sign in or create account | Drift (settings) | Update |
| Home | Recent workouts, weekly target, today's steps and habit count | Drift (workouts, habits, settings) | Read, Update (favourite), Delete (swipe) |
| Workout history | All workouts, search by title, favourites filter | Drift (workouts) | Read, Update (favourite), Delete (swipe) |
| Workout detail | One workout by ID, favourite, delete with undo | Drift (workouts) | Read, Update, Delete |
| Workout log | New, past or edited workout with its exercises and sets | Drift (workouts) | Add, Update |
| Exercise catalogue | Exercises with search, equipment and category filters | wger API | Read |
| Exercise detail | One exercise by ID: muscles, equipment, instructions | wger API | Read |
| Habits | Habits for the selected day, ticks and streaks | Drift (habits, completions) | Read, Update (tick) |
| Habit editor | One habit: name, weekdays, reminder, archive | Drift (habits) | Add, Update, Delete (archive) |
| Steps & goal | Daily goal and tracking switch; step readings are samples until the pedometer lab | Drift (settings) | Read, Update |
| Progress | Weekly or monthly totals derived from workouts, habits and settings | Drift (derived) | Read |
| Weekly summary | One week's totals and comparison | Drift (derived) | Read |
| Settings & profile | Name, targets, reminder, theme, tracking, clear all data | Drift (settings, all tables) | Read, Update, Delete |
| Result | Success, empty and error previews | none | — |

Every row is real data in this lab. Nothing is marked "home".

### How the data flows

```
Screens ──ref.watch──▶ providers ──▶ repository contracts ──▶ Drift (SQLite file on the device)
                                                         └─▶ wger REST API (HTTP)
```

| Data | Contract (what screens see) | Implementation (the only file that knows the source) | Provider |
|---|---|---|---|
| Workouts | `lib/data/workouts_repository.dart` | `lib/data/db/drift_workouts_repository.dart` | `workoutsProvider` (`StreamProvider`) |
| Habits and ticks | `lib/data/habits_repository.dart` | `lib/data/db/drift_habits_repository.dart` | `habitsProvider` (`StreamProvider`) |
| Settings | `lib/data/settings_repository.dart` | `lib/data/db/drift_settings_repository.dart` | `settingsStreamProvider`, `settingsProvider` |
| Exercises | `lib/data/exercises_repository.dart` | `lib/data/api/rest_exercises_repository.dart` | `exercisesProvider`, `exerciseProvider` (`FutureProvider`) |

- **Drift tables** (`lib/data/db/app_database.dart`): `workout_rows` (exercises and sets as JSON text), `habit_rows`, `habit_completion_rows` (one row per habit and day) and `settings_rows` (one row). Dates are stored as real calendar dates, so "Today" becomes "Yesterday" by itself. Schema version 2 added `habit_rows.position`; a version 1 file is upgraded in place by a migration.
- **Drift streams** emit again after every write, so Home, History, Habits and Progress update without a refresh. Undo puts back the same row with its original ID and save time, so it returns to its old position.
- **wger** is read with `GET /exerciseinfo/?language=2&limit=100` and `GET /exerciseinfo/{id}/`. Only English records are kept, HTML instructions are turned into plain text, and the main picture is shown when there is one. The repository turns failures into plain messages: "No connection", "Request timed out", "Server said N" and "Bad data from the server".
- **Saved workouts copy the exercise name** when an exercise is added, so history still shows names when wger cannot be reached.
- **Clear demo data** deletes every workout, habit and tick and resets the profile in one transaction. The samples are only added when the database file is first created, so a cleared app stays empty after a restart.

### Loading, error and empty states

| State | What the user sees | How it was tested |
|---|---|---|
| Loading | A progress indicator in the workout list, the habit list, the catalogue and exercise detail | A repository that never answers (picture below) and the first frame in `test/data_states_test.dart` |
| Empty | "No workouts yet", "No habits yet", "No exercises found" | Clear demo data, and a cleared database in the tests |
| Error | "Could not load …", the reason, and a **Retry** button | A locked database, and the catalogue with Wi-Fi off. Retry loads the list once the source works again |
| Write failed | A "Could not save: …" message; the form stays open with the draft | A repository whose save throws |

The pictures are Flutter renders at 360 px made by `flutter test tool/capture_layout_test.dart --plain-name "data states"`.

| Loading | Database error | Catalogue offline | Empty |
|:---:|:---:|:---:|:---:|
| <a href="docs/data/home-loading.png"><img src="docs/data/home-loading.png" alt="Home while workouts load" width="200"></a> | <a href="docs/data/home-error.png"><img src="docs/data/home-error.png" alt="Home with a database error and Retry" width="200"></a> | <a href="docs/data/catalogue-error.png"><img src="docs/data/catalogue-error.png" alt="Exercise catalogue with No connection and Retry" width="200"></a> | <a href="docs/data/home-empty.png"><img src="docs/data/home-empty.png" alt="Home with no workouts" width="200"></a> |

### Not done yet

- **Web build.** Drift needs `sqlite3.wasm` and `drift_worker.js` from the Drift GitHub release in `web/`, and wger must allow the browser's requests (CORS). Test on Windows or Android until then.
- **Cloud backup.** Workouts and habits stay on the phone; Firestore backup comes later.
- **Pedometer.** Step readings are still the supplied samples.
- **Notifications.** Reminder times are saved but no notification is scheduled yet.
- **wger paging.** The catalogue shows the first 100 English exercises; a "Load more" button would fetch the next page.
- **Android check.** The restart test on a phone over USB needs the Android SDK command-line tools and accepted licences on the lab computer.

## Events

Each row records an interaction exercised by the Flutter tests. A row for a reusable control applies wherever the indicated control appears. System date and time pickers use their standard editing, OK and Cancel controls.

### Navigation and account

| Screen | User action | What happens | Done |
|---|---|---|:---:|
| Welcome | Get started | Opens the Create account form. | ✓ |
| Welcome | I already have an account | Opens Sign in. | ✓ |
| Account access | Select Sign in or Create account | Shows the fields for that mode. | ✓ |
| Create account | Type a display name | The trimmed name is saved as the display name on submit. | ✓ |
| Account access | Enter an email | The form checks the email format. | ✓ |
| Account access | Enter a password | The masked field requires at least six characters. | ✓ |
| Create account | Confirm the password | A mismatch shows an inline error. | ✓ |
| Account access | Submit incomplete or invalid input | Shows field errors and keeps the form open. | ✓ |
| Account access | Submit valid input | Saves the name and email on the device and opens Home. The password is not stored. | ✓ |
| Sign in | Forgot password? | Opens the demo reset form. | ✓ |
| Reset form | Enter an email and check the request | An invalid email shows an error. A valid one shows a local acknowledgement. | ✓ |
| Reset form | Cancel | Returns to Sign in. | ✓ |
| Four main tabs | Select Home, Workouts, Habits or Progress | Opens that tab. The records stay in the database. | ✓ |
| Four main tabs | Tap the settings icon | Opens Settings & profile. | ✓ |
| Pushed screens and dialogs | Use the back arrow or dismiss a dialog | Returns to the calling screen or closes the dialog. Unsaved form edits are discarded when leaving the form. | ✓ |

### Home, workouts and history

| Screen | User action | What happens | Done |
|---|---|---|:---:|
| Home | Tap the weekly target panel | Opens Weekly summary. | ✓ |
| Home | Tap the steps card | Opens Steps & goal. | ✓ |
| Home | Tap the habit count | Opens Habits. | ✓ |
| Home | View all workouts | Opens the full History list. | ✓ |
| Home or Workouts | Start workout | Opens a new live session with a running clock. | ✓ |
| Home or Workouts | Log past workout | Opens a blank past-workout form. | ✓ |
| Home or History | Tap a workout card | Opens the detail route for that record’s ID. Two “Leg day” entries can be opened independently. | ✓ |
| Home or History | Tap the star on a card | Toggles its favourite status across the app. | ✓ |
| Home or History | Swipe a card left | Opens the deletion confirmation for that record. | ✓ |
| Deletion confirmation | Cancel | Keeps the record. A swiped card slides back. | ✓ |
| Deletion confirmation | Delete | Removes that ID from Home, History and all affected totals. | ✓ |
| Deletion message | Undo | Restores the same record, ID, position and favourite state. | ✓ |
| Workouts | Browse exercises (search icon) | Opens the exercise catalogue loaded from wger. | ✓ |
| Home, History, Habits, Catalogue or Exercise detail | Retry after an error | Asks the database or the API again and shows the list when it answers. | ✓ |
| Workouts | Tap the weekly target | Opens Settings to manage the target. | ✓ |
| Workouts | Type or clear a workout search | Filters by title without case sensitivity. An unmatched query shows an empty state. | ✓ |
| Workouts | Toggle Favourites | Applies or clears the favourite filter alongside the search. | ✓ |
| Workout detail | Tap the pencil | Opens the form prefilled from the selected workout. | ✓ |
| Workout detail | Mark or remove favourite | Updates the star in the detail view and both lists. | ✓ |
| Workout detail | Tap the bin | Asks before deleting the selected workout. | ✓ |
| Missing workout or editor | Back to Home | A missing ID shows an explanation and a way back. | ✓ |

### Workout form and exercises

| Screen | User action | What happens | Done |
|---|---|---|:---:|
| Workout log | Choose Live session or Past workout | Switches between the clock and the date, time and duration controls. | ✓ |
| Live session | Pause or Resume | Stops or resumes elapsed time. | ✓ |
| Workout log | Enter a title | Keeps the text in the draft and trims it on save. | ✓ |
| Workout log | Choose Exercises and sets or Timed activity | Shows the relevant controls. Timed sessions save without exercise sets. | ✓ |
| Past workout or edit | Choose a date | Saves the selected calendar day. Future dates are disabled. | ✓ |
| Past workout or edit | Choose a start time | Saves the selected time. Cancelling preserves the previous time. | ✓ |
| Past workout or edit | Enter duration | Timed sessions accept 1–1,440 minutes. Strength sessions may leave duration blank. | ✓ |
| Workout log | Add exercise | Opens the catalogue in selection mode. | ✓ |
| Exercise set | Enter repetitions | Requires a positive whole number for each listed set. | ✓ |
| Exercise set | Enter weight | Accepts a non-negative number or a blank for bodyweight. | ✓ |
| Exercise set | Toggle Done | Changes the completion flag for that specific set. | ✓ |
| Exercise editor | Add set | Adds a new unchecked row with the previous reps and weight. | ✓ |
| Exercise editor | Remove set | Removes that row. A single remaining set can be removed with the exercise. | ✓ |
| Exercise editor | Remove exercise | Removes the exercise and its sets from the draft. | ✓ |
| Workout log | Save with invalid fields | Shows field errors and keeps the draft. | ✓ |
| Workout log | Finish and save | Writes one record to the database, shows **Saved**, and returns to the caller or Home. | ✓ |
| Workout log | Save fails | Shows **Could not save** with the reason and keeps the draft open. | ✓ |
| Edit workout | Save changes | Updates the existing ID and retains its favourite flag. | ✓ |
| Workout log | Tap the close icon | Opens the discard confirmation. | ✓ |
| Discard confirmation | Cancel or Discard | Cancel retains the draft. Discard leaves the form without saving. | ✓ |
| Catalogue | Type or clear an exercise name | Updates the results as you type. | ✓ |
| Catalogue | Choose equipment or Any | Filters by equipment or clears that filter. | ✓ |
| Catalogue | Choose category or Any | Combines or clears the category filter. | ✓ |
| Catalogue | Tap the list/grid icon | Switches between two views of the same results. | ✓ |
| Catalogue | Tap an exercise | Opens its own ID-based detail with muscles, equipment and instructions. | ✓ |
| Exercise detail | View source | Shows the wger link, licence and author. Close returns to detail. | ✓ |
| Exercise detail | Add to workout | Adds the exercise to the open draft or starts a new live workout when browsing. | ✓ |
| Missing exercise | Back to exercises | Returns to the catalogue. | ✓ |
| Catalogue in selection mode | Add a manual exercise | Opens a name field, initially filled with the search text. | ✓ |
| Manual exercise | Enter a name and add | Rejects a blank name. A valid name creates a set in the workout draft. | ✓ |
| Manual exercise | Cancel | Returns to the catalogue without adding an exercise. | ✓ |

### Habits, steps and summaries

| Screen | User action | What happens | Done |
|---|---|---|:---:|
| Habits | Previous day | Displays that day’s schedule and completions. | ✓ |
| Habits | Next day | Moves forward one day. Today is the latest available day. | ✓ |
| Habits | Tick or untick a scheduled habit | Updates that day’s completion, streak, Home count and period totals. | ✓ |
| Habits | Add habit | Opens a new habit form. | ✓ |
| Habits | Edit a listed habit | Opens its saved name, schedule and reminder. | ✓ |
| Habit editor | Switch Custom or Fitness template | Shows the matching editing controls. | ✓ |
| Habit editor | Choose a template | Fills the name and weekdays, both of which remain editable. | ✓ |
| Habit editor | Enter a name | Sets the name to save. | ✓ |
| Habit editor | Tap a weekday chip | Adds or removes that day from the schedule. | ✓ |
| Habit editor | Toggle Remind me | Shows or hides the time control. | ✓ |
| Habit editor | Choose a reminder time | Stores the selected time with the habit when saved. | ✓ |
| Habit editor | Save without a name or a weekday | Shows the matching field error. | ✓ |
| Habit editor | Save valid habit | Adds or updates it and returns to Habits with feedback. | ✓ |
| Habit editor | Archive habit | Opens a confirmation. Cancel keeps it. Archive removes it from today while keeping past completions. | ✓ |
| Missing habit | Back to habits | Returns to the list. | ✓ |
| Steps & goal | Enter and save a daily goal | Enforces 1,000–100,000 and updates Home, Settings and the chart target. | ✓ |
| Steps & goal | Turn off step tracking | Saves the choice, hides today’s sample reading and offers the tracking-off view. | ✓ |
| Steps & goal | Enable step tracking | Saves the choice and shows the sample readings. | ✓ |
| Steps & goal | Continue without tracking | Returns to the previous screen with tracking off. | ✓ |
| Progress | Select This week or This month | Recomputes the chart and activity totals for the selected period. | ✓ |
| Progress | Tap the workout total | Opens workout history. | ✓ |
| Progress | Tap the habits total | Opens Habits. | ✓ |
| Progress | Open weekly summary | Opens the most recently completed week. | ✓ |
| Progress with no step readings | Set up step tracking | Opens Steps & goal. | ✓ |
| Weekly summary | Earlier week | Shows the preceding week and available comparison. | ✓ |
| Weekly summary | Later week | Advances through this week. The boundary arrows disable at each end. | ✓ |

### Settings and results

| Screen | User action | What happens | Done |
|---|---|---|:---:|
| Settings | Tap Display name | Opens the populated name editor. | ✓ |
| Name editor | Type and Save | Requires a nonblank name and updates the profile. Cancel keeps the old name. | ✓ |
| Settings | Tap Weekly workout target and choose 1–7 sessions | Updates the Home target, History and weekly summary. | ✓ |
| Settings | Tap Daily step goal | Opens the shared goal editor. | ✓ |
| Settings | Toggle Daily reminder | Shows or hides the time control and the reminder on Home. | ✓ |
| Settings | Choose a reminder time | Saves the reminder time shown on Home. | ✓ |
| Settings | Choose a theme | Applies Light, Dark or the phone’s theme across all routes. | ✓ |
| Settings | Tap Step tracking | Opens the current tracking state. | ✓ |
| Settings | Tap Success screen | Opens the success preview. | ✓ |
| Settings | Tap Empty screen | Opens the empty preview. | ✓ |
| Settings | Tap Error screen | Opens the error preview. | ✓ |
| Any result preview | Back to Home | Returns to the dashboard. | ✓ |
| Settings | Sign out | Returns to Welcome. | ✓ |
| Settings | Clear demo data | Asks for confirmation. Cancel keeps the data. | ✓ |
| Clear demo data dialog | Type DELETE and confirm | Wrong text shows an error. Exact confirmation deletes every stored workout, habit and tick, resets the profile in one transaction, and returns to Welcome. | ✓ |

## Layout

Home and History display one column at 360 px, two at 600 px and three at 1000 px. Forms and reading screens stay within 600 logical pixels. The tab bar stays reachable while content scrolls. Shared components include `AppPage`, `AppCard`, `PrimaryButton`, `SectionTitle` and `StatusView`. Theme text styles and Material colour pairs apply in both themes. Layout spacing uses 8, 16 and 24 logical pixels.

### Screen checklist

The layout tests visit all 15 screen types in Light and Dark, scroll the contents and check for Flutter layout errors. The form test supplies a 285 px keyboard inset at phone width. A check indicates the screen passed at that width.

| Screen | Layout or state exercised | 360 | 600 | 1000 |
|---|---|:---:|:---:|:---:|
| Welcome | Scrollable introduction and account actions | ✓ | ✓ | ✓ |
| Account access | Sign in, Create account and scrollable confirmation field | ✓ | ✓ | ✓ |
| Home | Shared progress cards, loading, recent entries and empty list | ✓ | ✓ | ✓ |
| Workout history | Search field, favourites and wrapping workout cards | ✓ | ✓ | ✓ |
| Workout detail | Selected workout, sets, action buttons and missing ID | ✓ | ✓ | ✓ |
| Workout log | Live, past and prefilled edit modes, set rows and keyboard | ✓ | ✓ | ✓ |
| Exercise catalogue | Search, filter menus, mobile list and automatic wide grid | ✓ | ✓ | ✓ |
| Exercise detail | Image, metadata and missing record | ✓ | ✓ | ✓ |
| Habits | Date selector, tick targets and per-habit edit buttons | ✓ | ✓ | ✓ |
| Habit editor | Wrapped weekday chips, reminder and scrollable form | ✓ | ✓ | ✓ |
| Steps & goal | Goal input, readable totals and tracking states | ✓ | ✓ | ✓ |
| Progress | Chart, period switch and summary cards | ✓ | ✓ | ✓ |
| Weekly summary | Week controls, comparison text and empty week | ✓ | ✓ | ✓ |
| Settings & profile | Scrollable groups, switches and dialogs | ✓ | ✓ | ✓ |
| Result | Success, empty and error messages with a Home action | ✓ | ✓ | ✓ |

### Before and after

These pictures are from the previous lab (Events and Layout) and are kept as its record. Each image is an actual Flutter render at the labelled logical width and 800 px height. The before build uses the supplied Home and History screen code with the missing shared widgets restored. The capture uses Roboto, Material icons and a device pixel ratio of 1. Click an image for full size.

#### Home dashboard

| Width | Before | After |
|---:|:---:|:---:|
| 360 px | <a href="docs/layout/before/home-360.png"><img src="docs/layout/before/home-360.png" alt="Home dashboard before at 360 pixels" width="280"></a> | <a href="docs/layout/after/home-360.png"><img src="docs/layout/after/home-360.png" alt="Home dashboard after at 360 pixels" width="280"></a> |
| 600 px | <a href="docs/layout/before/home-600.png"><img src="docs/layout/before/home-600.png" alt="Home dashboard before at 600 pixels" width="280"></a> | <a href="docs/layout/after/home-600.png"><img src="docs/layout/after/home-600.png" alt="Home dashboard after at 600 pixels" width="280"></a> |
| 1000 px | <a href="docs/layout/before/home-1000.png"><img src="docs/layout/before/home-1000.png" alt="Home dashboard before at 1000 pixels" width="280"></a> | <a href="docs/layout/after/home-1000.png"><img src="docs/layout/after/home-1000.png" alt="Home dashboard after at 1000 pixels" width="280"></a> |

#### Workout history

| Width | Before | After |
|---:|:---:|:---:|
| 360 px | <a href="docs/layout/before/workouts-360.png"><img src="docs/layout/before/workouts-360.png" alt="Workout history before at 360 pixels" width="280"></a> | <a href="docs/layout/after/workouts-360.png"><img src="docs/layout/after/workouts-360.png" alt="Workout history after at 360 pixels" width="280"></a> |
| 600 px | <a href="docs/layout/before/workouts-600.png"><img src="docs/layout/before/workouts-600.png" alt="Workout history before at 600 pixels" width="280"></a> | <a href="docs/layout/after/workouts-600.png"><img src="docs/layout/after/workouts-600.png" alt="Workout history after at 600 pixels" width="280"></a> |
| 1000 px | <a href="docs/layout/before/workouts-1000.png"><img src="docs/layout/before/workouts-1000.png" alt="Workout history before at 1000 pixels" width="280"></a> | <a href="docs/layout/after/workouts-1000.png"><img src="docs/layout/after/workouts-1000.png" alt="Workout history after at 1000 pixels" width="280"></a> |

## How the events work

- Screens read with `ref.watch(...)` in `build()` and write with `await ref.read(xRepositoryProvider).method(...)` in event handlers. The in-memory Notifiers from the last lab are gone; only the inside of the write changed.
- `lib/data/workouts.dart`, `habits.dart` and `settings.dart` each hold **the one line** that picks the data source (`DriftXRepository`). Changing to Firestore later means a new repository class and a change on that line.
- Writes are wrapped in `try`/`catch`. A failure shows a message and keeps the form open; success shows the usual feedback and leaves the form after a `mounted` check.
- `lib/app/router.dart` passes the selected ID to `/workouts/:id` and `/exercises/:id`. Detail finds the record by ID in the loaded list (workouts) or asks the API (exercises). A missing ID shows "not found" instead of crashing. Delete leaves Detail before removing the row.
- `lib/data/summaries.dart` derives the weekly and monthly totals from the three Drift streams, so they update after every write.
- `lib/data/sample_data.dart` holds the models and the records used once to fill a new database, plus the 20 sample exercises that the tests use as an offline catalogue.

## Verification

```sh
flutter analyze
flutter test                                   # offline: in-memory database, fake catalogue
flutter test tool/wger_live_test.dart          # needs the internet: the real wger server
flutter test tool/capture_layout_test.dart     # README pictures
flutter build windows --release
```

With Flutter 3.50.1 the analyzer reported no issues, all 42 tests passed, the live wger check returned 100 English exercises (50 with pictures), and the Windows release build succeeded.

- **Repository tests** (`test/drift_repository_test.dart`, `test/drift_habits_test.dart`) run each Drift repository on `AppDatabase.forTesting(NativeDatabase.memory())`: the seed, add, edit, favourite, delete, undo position, ticks by date, archive, clear, and the upgrade of a version 1 database file.
- **API tests** (`test/rest_exercises_test.dart`) use `MockClient` for a 200 reply, a 500, no connection, broken JSON, and detail by ID including 404.
- **State tests** (`test/data_states_test.dart`) cover loading, a read error with Retry, a failed save, the empty list, the catalogue offline with Retry, and **restarts**: a saved workout, a habit tick, the Dark theme and Clear demo data are all still in effect when the app is opened again on the same database.
- **The interaction and layout tests** from the last lab still pass against the database.

The Gold-level items for this lab are: every screen in the Data Map uses real data, a second source (wger), search and filters on the real data, and repository tests for both sources.

The Git history on GitHub shows the commits made during the lab, ending with `lab-data`.

## Capstone integrations

| Area | Integration | Status |
|---|---|---|
| Workout and habit records, settings | Local database (Drift) | Done in this lab |
| Exercise catalogue and detail | wger REST API | Done in this lab |
| Account access | Firebase Authentication, password reset and the login guard | Done (final project) |
| Workout and habit records | Cloud storage and sync (Firestore) | Later lab |
| Steps and daily goals | Activity permission and device pedometer | Later lab |
| Reminders | Scheduled notifications using the saved preferences | Later lab |

For general fitness and habit tracking only. The app does not provide medical advice.
