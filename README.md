# Fitness and Habit Tracker

**CS 442 · Mobile Application Development · Fall 2026**

**Lab — Make Your Screens Respond (Events and Layout Polish)**

A Flutter app for logging workouts, keeping daily habits and reviewing progress. This lab uses in-memory records. A fresh launch restores the sample workouts, habits, step readings and settings.

Team members are Rafia Naeem, Kabeer Khan and Muzaffar.

## Run the app

Tested with Flutter 3.38.7 and Dart 3.10.7. Open this folder (the one containing `pubspec.yaml`) and run these commands.

```sh
flutter pub get
flutter run -d chrome
```

On Windows, `flutter run -d edge` opens Edge. To use an Android phone or emulator, use `flutter devices` and then `flutter run -d DEVICE_ID`. Android, iOS and web runners are included.

From Welcome, choose **I already have an account**. For the demo, use `runner@example.com` and `runner1`. Create account also works. The app validates input locally. Step readings come from the supplied samples. Reminders are session preferences.

## Quick demonstration

1. On **Home**, tap **Log past workout** and try **Finish and save** with a blank title. Enter **Campus run**, select **Timed activity**, enter **25** minutes, then save. Home shows **Saved** and the new card appears first.
2. Open **Campus run**. Check its duration, mark it as a favourite and use the pencil to rename it. Open **Workouts**, search for the new name and select **Favourites**.
3. On the detail screen, cancel a deletion, then confirm it. Tap **Undo** to restore the record. Swiping a workout card to the left offers the same confirmation and undo. Home, History and the current week’s total all read the change.
4. In **Settings**, change the weekly target or switch to **Dark**. In **Habits**, tick a scheduled habit, then check **Home** and **Progress**. Restarting the app restores the sample session.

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

## Events

Each row records an interaction exercised by the Flutter tests. A row for a reusable control applies wherever the indicated control appears. System date and time pickers use their standard editing, OK and Cancel controls.

### Navigation and account

| Screen | User action | What happens | Done |
|---|---|---|:---:|
| Welcome | Get started | Opens the Create account form. | ✓ |
| Welcome | I already have an account | Opens Sign in. | ✓ |
| Account access | Select Sign in or Create account | Shows the fields for that mode. | ✓ |
| Create account | Type a display name | The trimmed name becomes the session’s display name on submit. | ✓ |
| Account access | Enter an email | The form checks the email format. | ✓ |
| Account access | Enter a password | The masked field requires at least six characters. | ✓ |
| Create account | Confirm the password | A mismatch shows an inline error. | ✓ |
| Account access | Submit incomplete or invalid input | Shows field errors and keeps the form open. | ✓ |
| Account access | Submit valid input | Updates the session profile and opens Home. | ✓ |
| Sign in | Forgot password? | Opens the demo reset form. | ✓ |
| Reset form | Enter an email and check the request | An invalid email shows an error. A valid one shows a local acknowledgement. | ✓ |
| Reset form | Cancel | Returns to Sign in. | ✓ |
| Four main tabs | Select Home, Workouts, Habits or Progress | Opens that tab and retains the in-memory records. | ✓ |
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
| Workouts | Browse exercises (search icon) | Opens the exercise catalogue. | ✓ |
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
| Workout log | Finish and save | Creates one record, shows **Saved**, and returns to the caller or Home. | ✓ |
| Edit workout | Save changes | Updates the existing ID and retains its favourite flag. | ✓ |
| Workout log | Tap the close icon | Opens the discard confirmation. | ✓ |
| Discard confirmation | Cancel or Discard | Cancel retains the draft. Discard leaves the form without saving. | ✓ |
| Catalogue | Type or clear an exercise name | Updates the results as you type. | ✓ |
| Catalogue | Choose equipment or Any | Filters by equipment or clears that filter. | ✓ |
| Catalogue | Choose category or Any | Combines or clears the category filter. | ✓ |
| Catalogue | Tap the list/grid icon | Switches between two views of the same results. | ✓ |
| Catalogue | Tap an exercise | Opens its own ID-based detail with muscles, equipment and instructions. | ✓ |
| Exercise detail | View source | Opens the exercise’s source note. Close returns to detail. | ✓ |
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
| Steps & goal | Turn off step tracking | Hides today’s sample reading and offers the tracking-off view. | ✓ |
| Steps & goal | Enable step tracking | Enables sample readings for this session. | ✓ |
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
| Settings | Choose a reminder time | Changes the displayed session reminder. | ✓ |
| Settings | Choose a theme | Applies Light, Dark or the phone’s theme across all routes. | ✓ |
| Settings | Tap Step tracking | Opens the current tracking state. | ✓ |
| Settings | Tap Success screen | Opens the success preview. | ✓ |
| Settings | Tap Empty screen | Opens the empty preview. | ✓ |
| Settings | Tap Error screen | Opens the error preview. | ✓ |
| Any result preview | Back to Home | Returns to the dashboard. | ✓ |
| Settings | Sign out | Returns to Welcome. | ✓ |
| Settings | Clear demo data | Asks for confirmation. Cancel keeps the session. | ✓ |
| Clear demo data dialog | Type DELETE and confirm | Wrong text shows an error. Exact confirmation clears this session’s records and returns to Welcome. | ✓ |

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

Each image is an actual Flutter render at the labelled logical width and 800 px height. The before build uses the supplied Home and History screen code with the missing shared widgets restored. The capture uses Roboto, Material icons and a device pixel ratio of 1. Click an image for full size.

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

- `lib/data/workouts.dart` owns the workout list. A Riverpod `NotifierProvider` supplies it to Home, History and Detail. Save, edit, favourite, remove and restore each publish a new list.
- `lib/app/router.dart` passes the selected ID to `/workouts/:id`. Both duplicate titles and renamed records keep distinct identities. Delete leaves Detail before removing the record. Undo restores the saved object and its list position.
- `lib/data/habits.dart` stores schedules and per-day completion keys. `lib/data/settings.dart` holds profile, targets, tracking, reminders and theme. `lib/data/summaries.dart` derives the totals from those sources.
- `lib/data/sample_data.dart` supplies the initial records. Workouts and habits reset when a fresh provider scope starts. The one-second first-load exercise runs once per session and is shared by Home and History.

## Verification

```sh
flutter analyze
flutter test
flutter test tool/capture_layout_test.dart
flutter build web --release
```

All 13 widget tests passed with Flutter 3.38.7. The analyzer reported no issues and the release web build succeeded. In Chrome, Home and History showed one, two and three card columns at the specified widths. Reloading cleared a favourite, and opening `/workouts/w2` directly showed Evening run.

The interaction tests cover valid and invalid submissions, ID routing, cross-screen updates, both deletion paths, undo, missing records, search, habit scheduling, theme changes and a fresh launch. The layout tests also assert the number of workout cards per row at each target width.

The Gold-level features include editing, favourites, confirmed swipe deletion, undo, a working Settings switch, responsive grids, Dark mode, Hero transitions and the first-load indicator.

The companion `lab-events.bundle` in the submission ZIP contains the Git history, including the `layout-before` tag and the final `lab-events` commit. To open that history in a separate folder, run `git clone lab-events.bundle fitness-history` from the extracted ZIP’s top level.

## Capstone integrations planned for later labs

| Area | Planned integration |
|---|---|
| Account access | Firebase Authentication and password reset |
| Workout and habit records | Local database and cloud storage |
| Exercise catalogue and detail | wger REST API |
| Steps and daily goals | Activity permission and device pedometer |
| Reminders | Scheduled notifications using the saved preferences |

For general fitness and habit tracking only. The app does not provide medical advice.
