# Store Listing — Fitness & Habit Tracker

Play Store release copy and metadata prepared for the CS 442 final project release pack. The app is
not published; this is everything a Play Console submission needs, with the answers to its forms.

## Listing copy

- **App title (23 / 30 chars):** `Fitness & Habit Tracker`
- **Short description (75 / 80 chars):** `Workouts, GPS runs, daily habits, Zero Luna watch and community in one app.`

### Full description

One app for workouts, GPS runs, habits and your watch, with friends to keep you going.

Fitness & Habit Tracker brings strength logging, outdoor GPS tracking, daily habit streaks, and wearable health readings together in a clean, offline-first Android app.

**Key features**

- **Summary dashboard:** See your daily active minutes, steps and habits as concentric activity rings, plus your latest watch readings and recent activities.
- **Workouts & exercise catalogue:** Log live or past strength and timed workouts, track sets and reps, favourite routines, and browse the public wger exercise catalogue with an automatic offline cache.
- **GPS activity recording:** Track runs, walks and rides on an OpenStreetMap map with pause/resume, screen-off foreground recording, GPS jump filtering, and live heart rate when connected to your watch.
- **Zero Luna watch (Bluetooth LE):** Connect to a paired Zero Luna watch to read heart rate, blood pressure and reading history directly inside the app.
- **Camera heart rate:** No watch? Place a fingertip over the back camera and flash for a 15-second optical pulse estimate.
- **Phone step counter:** Track daily step totals with the device's built-in step sensor and adjust your daily goal anytime.
- **Daily & habit reminders:** Schedule weekly habit reminders and a daily check-in notification (local, no server push required).
- **Community:** Share activities with routes, give kudos, comment on posts, join local events and compete on monthly distance contests powered by Cloud Firestore.
- **Offline-first privacy:** Workouts, habits, steps, unshared GPS routes and health readings stay in a local SQLite database on your phone.

**Disclaimer:** For general fitness and habit tracking only. This app does not provide medical advice, diagnosis or treatment.

## Release metadata

| Field | Value |
|---|---|
| Package name | `edu.cs442.fitness_habit_tracker` |
| Version | `1.0.0+1` |
| Category | Health & Fitness |
| Minimum Android | Android 8.0 (API 26) |
| Target / Compile SDK | API 36 / API 37 |
| Price | Free, no ads, no in-app purchases |
| Contact email | `TODO: the team's contact email` (Play shows it publicly) |
| Website | https://github.com/kabeerkhanniazi/mad_project |
| Privacy policy URL | https://github.com/kabeerkhanniazi/mad_project/blob/main/docs/release/privacy.md |
| Release notes (`1.0.0+1`) | Initial release for CS 442 (Fall 2026): Firebase Auth & Firestore Community, GPS recording with OSM maps, Zero Luna BLE watch, camera heart rate, phone step sensor, Drift offline cache, and scheduled reminders. |
| Signing | App bundle signed with the team's upload key, kept outside the repository |

## Play Console answers

### App content

| Section | Answer |
|---|---|
| Ads | No ads |
| App access | Every feature needs an account. Give reviewers a test account in Play Console only, never in the repository. The watch features also need a Zero Luna; everything else works without one. |
| Target audience | Ages 13 and over. The app has accounts and a public feed, so it is not designed for children. |
| Health apps declaration | Activity and fitness tracking (workouts, routes, steps) and readings from a wearable (heart rate, blood pressure). Not a medical device; the app says so on the watch and camera screens. |
| Government app, financial features, news | No |

### Data safety

"Collected" means the data leaves the phone. Most of the app's data never does: workouts, habits,
heart rate, blood pressure, steps and unshared routes stay in the app's database on the phone. The
only service that receives data is Firebase (Google), which acts as the app's service provider.

| Data type (Play's name) | Collected? | Required or optional | Why | Shared with third parties? |
|---|---|---|---|---|
| Personal info: Email address | Yes, by Firebase Authentication | Required (sign-in) | Account management | No |
| Personal info: Name | Yes: the display name, shown on your posts | Required | Account management, app functionality | No |
| Personal info: User IDs | Yes: the Firebase account id | Required | Account management, app functionality | No |
| Location: Precise location | Yes, but only the route of an activity you attach to a post (at most 60 points) | Optional | App functionality | No |
| Health and fitness: Fitness info | Yes, but only a shared activity's distance and time, and your contest distance | Optional | App functionality | No |
| Health and fitness: Health info | No: heart rate and blood pressure stay on the phone | — | — | — |
| App activity: Other user-generated content | Yes: posts and comments | Optional | App functionality | No |
| App activity: App interactions | Yes: kudos you give and events you join | Optional | App functionality | No |
| Photos and videos | No: camera frames are read in memory and never saved or sent | — | — | — |

- **Encrypted in transit:** Yes (Firebase uses TLS).
- **Data deletion:** You can delete your own posts in the app, and "Clear demo data" erases the data
  on the phone. **There is no in-app account deletion yet** (see below), so the honest answer to
  "users can request deletion" needs that feature or a request form first.
- Firebase documents that Authentication also processes IP addresses and user agents to protect
  sign-in; check Firebase's "Data disclosure" page when filling in the form.

### Content rating (IARC questionnaire)

| Question | Answer |
|---|---|
| Violence, blood, sexual content, profanity, drugs, alcohol, tobacco | None |
| Gambling or simulated gambling | No |
| Users can interact or exchange content | Yes: posts, comments and kudos |
| Shares the user's location with other users | Yes, when an activity's route is attached to a post |
| Digital purchases | No |

The questionnaire sets the final rating; with these answers it should be a low age rating with the
notices "Users Interact" and "Shares Location".

## Before a real Play submission

The pack is complete for the course. Publishing for real would also need:
1. **Account deletion in the app** and a web link for it: Google Play requires both for apps that let
   users create accounts.
2. **Report and block** for posts and comments: Google Play's user-generated content policy asks for
   them in apps with a public feed.
3. **Screenshots at Play's shape.** Play accepts a long side of at most twice the short side; the
   screenshots here are 720 x 1640 (2.28 times) and have a transparency channel, as do the icon's
   rounded corners and the feature graphic. Re-render them before uploading.
4. **A Google Play developer account** (paid once), which the course does not require.

## Assets checklist

- [x] High-res app icon (512 × 512 px): [`icon-512.png`](icon-512.png)
- [x] Feature graphic (1024 × 500 px): [`feature-graphic-1024x500.png`](feature-graphic-1024x500.png)
- [x] Privacy & permissions summary: [`privacy.md`](privacy.md)
- [x] Phone screenshots (6 PNGs): [`screenshots/`](screenshots/)
- [x] Signed release bundle (`.aab`) and APK: attached to the GitHub Release (see [`github-release.md`](github-release.md)), built with the upload key outside the repository
