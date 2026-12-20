# GitHub Release: text to paste

On GitHub: **Releases → Draft a new release**. Choose the tag `milestone-4`, paste the title and the
text below, attach the two files, and tick **Set as the latest release**.

Files to attach (built on 20 Dec 2026, in `final_task\release_files\` on the laptop, not in git):

- `fitness-habit-tracker-1.0.0.apk` (68.5 MB)
- `fitness-habit-tracker-1.0.0.aab` (68.5 MB)

---

**Title:** `Fitness and Habit Tracker 1.0.0 (final project)`

**Text:**

One app for workouts, GPS runs, habits and your watch, with friends to keep you going.
CS 442 Mobile Application Development, Fall 2026, by Rafia Naeem, Kabeer Khan and Muzaffar.

### Download

- **`fitness-habit-tracker-1.0.0.apk`**: install it on an Android 8.0+ phone. Open the file on the
  phone and allow "Install unknown apps" for your browser or file manager when Android asks.
- **`fitness-habit-tracker-1.0.0.aab`**: the app bundle for a Google Play upload.

Both are signed with the team's upload key (kept outside the repository).
Certificate: `CN=Kabeer Khan, OU=CS 442, O=Fitness and Habit Tracker, L=Islamabad, C=PK`,
SHA-256 `ec:1e:73:99:19:a1:7c:74:53:68:8f:0f:fd:61:ea:a0:4e:98:25:c4:bf:e7:84:f3:98:ef:05:86:93:9d:e7:07`.

To check a download, compare its SHA-256 with the table below
(PowerShell: `Get-FileHash <file>`).

| File | SHA-256 |
|---|---|
| `fitness-habit-tracker-1.0.0.apk` | `e0a345294761e6208b231e9e8d1e05ebef57c357394e5919508403b1919fdd65` |
| `fitness-habit-tracker-1.0.0.aab` | `909f7e3160f2ce58dc0d6fb1f3b20065959118b134d2eabe6aa8a13975be5dc6` |

### What is in 1.0.0

- **Summary:** activity rings, today's habits, steps, the weekly target, the latest heart rate and blood pressure.
- **Train:** workout logging with exercises and sets, and the wger exercise catalogue, also offline.
- **Record:** runs, walks and rides with GPS on OpenStreetMap, with the screen off, and live heart rate from the watch.
- **Zero Luna watch** over Bluetooth LE: heart rate, blood pressure and a history.
- **Heart rate with the phone camera**, and **steps** from the phone's step sensor.
- **Reminders:** a daily reminder and one per habit.
- **Community:** posts with shared routes, kudos, comments, events and distance contests.
- **Accounts** with Firebase; private screens need sign-in.

Tests: 77 unit, 54 widget and 3 integration tests; 92% line coverage; CI green.
Privacy and permissions: [`docs/release/privacy.md`](https://github.com/kabeerkhanniazi/mad_project/blob/main/docs/release/privacy.md).

For general fitness and habit tracking only; heart rate, blood pressure and steps are estimates,
not medical measurements.
