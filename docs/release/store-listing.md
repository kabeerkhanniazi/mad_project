# Store Listing — Fitness & Habit Tracker

Play Store release copy and metadata prepared for the CS 442 final project release pack.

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
| Target / Compile SDK | API 37 |
| Price | Free, no ads, no paid tiers |
| Privacy policy | [`privacy.md`](privacy.md) |
| Release notes (`1.0.0+1`) | Initial release for CS 442 (Fall 2026): Firebase Auth & Firestore Community, GPS recording with OSM maps, Zero Luna BLE watch, camera heart rate, phone step sensor, Drift offline cache, and scheduled reminders. |

## Assets checklist

- [x] High-res app icon (512 × 512 px): [`icon-512.png`](icon-512.png)
- [x] Feature graphic (1024 × 500 px): [`feature-graphic-1024x500.png`](feature-graphic-1024x500.png)
- [x] Privacy & permissions summary: [`privacy.md`](privacy.md)
- [x] Phone screenshots (6 PNGs): [`screenshots/`](screenshots/)
- [ ] Signed release bundle (`.aab`) built locally with upload key outside the repository
