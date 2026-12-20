# Privacy Policy & Permissions — Fitness & Habit Tracker

**Version:** `1.0.0+1`  
**Package:** `edu.cs442.fitness_habit_tracker`  
**Scope:** CS 442 Mobile Application Development final project (Fall 2026)

This app is designed so your personal fitness history stays on your device unless you explicitly choose to share a post with the community.

## Where data is stored

| Data | Where it lives | Notes |
|---|---|---|
| Account email & display name | Firebase Authentication; the display name also in Cloud Firestore (`users/{uid}`), shown on your posts | The email is never written to Firestore. Passwords go only to Firebase Authentication over TLS and are never stored by the app. |
| Community posts, shared activity summaries/routes, kudos, comments, events, contest leaderboard | Cloud Firestore | Created only when you choose to share or join. Access is enforced by [`firestore.rules`](../../firestore.rules). |
| Workouts, exercises, sets & favourites | On-device Drift (SQLite) | Never uploaded. |
| Habits, weekday schedules & completion ticks | On-device Drift (SQLite) | Never uploaded. |
| Unshared GPS activities & routes | On-device Drift (SQLite) | Uploaded only if you explicitly attach an activity to a community post. |
| Watch heart rate & blood pressure history | On-device Drift (SQLite) | Never uploaded. |
| Camera fingertip pulse readings | Processed in memory; final bpm saved in on-device Drift (SQLite) | Camera frames are never saved to disk or uploaded. |
| Daily step totals | On-device Drift (SQLite) | Never uploaded. |
| Exercise catalogue cache | On-device Drift (SQLite) | Read-only copy fetched from the public wger REST API so browsing works offline. |
| Map tiles | OpenStreetMap tile servers | Standard HTTPS map tile requests; no account or health data is sent. |

## Permissions requested and why

| Permission (`AndroidManifest.xml`) | Why it is needed | When it is asked |
|---|---|---|
| `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | Record your outdoor run, walk or ride route and show your position on the map. | When you open **Record** and allow location. |
| `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_LOCATION`, `WAKE_LOCK` | Keep GPS recording active with a visible notification when the screen turns off. | While a recording is running. |
| `BLUETOOTH_SCAN` (`neverForLocation`), `BLUETOOTH_CONNECT`, legacy `BLUETOOTH` / `BLUETOOTH_ADMIN` (≤ API 30) | Connect to a paired Zero Luna watch to read live heart rate and blood pressure. The app never scans for location via Bluetooth. | When you connect a watch on the **Watch** screen. |
| `CAMERA` (with optional flash) | Estimate heart rate optically from a fingertip placed over the rear camera and flash. | When you open **Camera heart rate**. |
| `ACTIVITY_RECOGNITION` | Read daily step totals from the phone's hardware step sensor. | When you enable step tracking on **Steps**. |
| `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` | Deliver scheduled daily and habit reminders (and re-schedule them after a reboot) and show the foreground recording notification. | When you enable reminders or send a test reminder. |
| `INTERNET` | Sign in via Firebase Auth, sync the Community feed via Firestore, fetch exercises from wger, and load OpenStreetMap tiles. | Standard install-time permission (no prompt). |

## Data retention and deletion

- **Local data:** Use **Settings → Clear demo data** (requires typing `DELETE`) to erase all workouts, habits, completions, recorded activities, watch and camera readings and counted steps, and reset settings, inside a single database transaction. Uninstalling the app deletes the entire local SQLite database.
- **Community posts:** Open any post you created and tap **Delete post** to remove it from Cloud Firestore.
- **Account:** the app cannot delete an account yet. Until it can, the team deletes an account and its posts on request, through the contact email in the store listing.
- **No third-party tracking or ads:** The app contains no advertising SDKs, analytics trackers, or paid billing services.

## Non-medical disclaimer

Fitness & Habit Tracker is intended for general fitness and habit tracking only. Heart rate, blood pressure and step values are not medical measurements and should not be used for diagnosis or treatment.
