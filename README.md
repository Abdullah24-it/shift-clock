# Toko Frederik Clock

Offline attendance / time-tracking app for one tablet (iPad or Android) that stays in the restaurant.
Workers clock in/out and start/end breaks with a personal code; the owner manages workers,
fixes mistakes and exports monthly paid hours for the accountant.

No backend, no internet needed. All data lives in a SQLite database on the tablet.

## Features
- **Clock screen** (worker): restaurant name, live clock and date, big keypad. After a valid code:
  Clock in / Start break / End break / Clock out. 3-second confirmation, no hours or other
  workers' data shown. Double taps within 30 s are ignored; 5 wrong codes lock the keypad for 30 s.
- **Admin** (owner PIN, chosen on first use, auto-locks after 2 minutes idle):
  - Dashboard: **Needs attention** (forgotten clock-out, break never ended, shift open > 12 h,
    break > 2 h, > 6 h without break), who is working / on break, today and month totals.
  - Attendance: filter by worker, month or date range; edit any shift (reason required,
    every change logged with before/after), add missing shifts, mark as correct, void.
  - Reports: monthly paid hours per worker (H:MM and decimal) with Excel and PDF export via
    the Android share sheet; warns first if shifts still need fixing.
  - Workers: add/edit, unique codes (auto-generate), deactivate (never deleted).
  - Settings: restaurant name, language (Nederlands/English), rounding (none/1/5/15 min),
    attention limits, owner PIN, backup/restore, demo data.

## Rules
- Paid = (clock-out − clock-in) − breaks. Breaks are unpaid. Rounding (if set) applies to the
  paid time of each shift, then shifts are added up.
- Times are stored in UTC and shown in Europe/Amsterdam. A shift belongs to the day it started
  (midnight crossings work; DST nights count real time).
- Clocking out during a break ends the break at the same moment.
- Open shifts and shifts with a red flag are left out of totals until fixed.
  "Long shift without break" is an amber warning and still counts.
- An open shift is "from a previous day" from 05:00 the next morning, so late shifts are not
  flagged at midnight. A worker who forgot to clock out can still clock in the next day.

## Setup
Requirements: Flutter 3.47+ (Dart 3.13), Android SDK, a tablet with Android 7+ (or an emulator).

```bash
flutter pub get
flutter test
flutter run            # with the tablet connected (USB debugging on)
```

After changing database tables or translations:
```bash
dart run build_runner build   # lib/core/db/app_database.g.dart
flutter gen-l10n              # lib/l10n/app_localizations*.dart
```

> Windows note: keep the project in a short path (e.g. `D:\Toko`), and if the project is on a
> different drive than the Flutter pub cache, `kotlin.incremental=false` in
> `android/gradle.properties` is required (already set).

## Release APK for the tablet
Branches: `develop` (daily work) → `staging` (test on the tablet) → `production` (the real
app). `main` mirrors the latest stable state. Every push to any of them runs the tests (`ci.yml`).
Pushes to `staging` and `production` also build a signed APK (`android-apk.yml`):

| Branch | App on the tablet | Published as |
|---|---|---|
| `staging` | **Toko Frederik (staging)**, own data, STAGING ribbon; installs next to the real app | pre-release `staging`, replaced on every push (same download link) |
| `production` | **Toko Frederik** | release `v<version>` (version from `pubspec.yaml`) |

1. **Once:** create the signing key and store it as GitHub secrets:
   ```powershell
   .\tool\setup_signing.ps1
   ```
   It asks for a password, creates `%USERPROFILE%\toko-frederik-upload.jks`, sets the secrets
   `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` and `ANDROID_KEY_ALIAS`, and writes
   the git-ignored `android/key.properties` for local release builds.
   **Back up the .jks file and the password**: every update must be signed with the same key,
   otherwise the tablet refuses to install it over the old app.
2. **Test a change:** merge `develop` into `staging` and push. Install the APK from the
   `staging` pre-release on GitHub.
3. **Release:** raise `version:` in `pubspec.yaml` (e.g. `1.0.0+1` → `1.0.1+1`; the build number
   after `+` is set by the workflow), merge into `production` and push. An existing version is
   never overwritten: the build stops and asks you to raise the version.
4. **On the tablet:** open the release on GitHub, download the APK and open it (allow "install
   unknown apps" for the browser/file manager). Updates install over the old version and keep
   all data.

Local release build (uses `android/key.properties`, or the debug key if it is missing):
```powershell
flutter build apk --release
```

## First use
1. Open the app → tap **Beheer** (top right) → choose the owner PIN (twice).
2. **Medewerkers** → add each worker; a unique code is generated (you can change it). Tell each
   worker their code.
3. **Instellingen** → check restaurant name, language and rounding.
4. Lock (bottom left) → the tablet shows the clock screen.

### Demo data
Admin → Instellingen → **Demogegevens laden** adds 5 workers with ~5 weeks of shifts and three
problems for Needs Attention. Codes: Sari 1234, Budi 2345, Dewi 3456, Rizal 4567, Anna 5678.
Only use this on a test install.

## Monthly routine
1. Admin → Dashboard: fix everything under **Aandacht nodig**.
2. Admin → **Rapporten** → pick the month (defaults to last month) → **Excel** or **PDF** →
   choose WhatsApp/email in the share sheet → send to the accountant.
3. Make a backup (below). The dashboard reminds you when the last one is over 30 days old.

## Backup and restore
- **Backup**: Instellingen → **Back-up maken** creates a copy of the whole database
  (`toko_frederik_backup_YYYY-MM-DD_HHMM.sqlite`) and opens the share sheet: save it to Google
  Drive or email it to yourself.
- **Restore** (e.g. after a tablet reset): install the app, Instellingen → **Back-up terugzetten**
  → pick the backup file → confirm. The app closes (on iPad: swipe it away in the app switcher
  yourself); open it again and the data is back.
  The old database is kept on the tablet as `toko_frederik.sqlite.before-restore`.

## iPad
The same code runs on iPad (iOS 15+). Building for iOS needs macOS with Xcode, so on Windows
the iPad app is built on GitHub: `ios.yml` builds it (unsigned) on every push to `staging` and
`production`, or by hand via Actions → *iOS build* → *Run workflow*. That proves it compiles.

To **install** it on the iPad you need an **Apple Developer Program** account (paid, yearly).
With it the build can be signed and sent to the iPad through **TestFlight** (easiest) or as an
Ad Hoc build for that one iPad. Without it the only option is a Mac with Xcode and a free Apple
ID, and that install stops working after 7 days.

On iPad, exports and backups open the iOS share sheet (Files, Mail, WhatsApp, Drive, ...), and a
restore asks you to close the app yourself, because iOS apps cannot close themselves.

## Kiosk tips
**iPad:** turn on **Guided Access** (Settings → Accessibility → Guided Access, set a passcode).
Open Toko Frederik and triple-click the side/home button → Start. Workers can't leave the app;
triple-click + passcode ends it. Also set Display & Brightness → Auto-Lock → Never, keep the iPad
on its charger, and leave Date & Time on automatic.

**Android:**
- The screen stays on while the app is open (wakelock) and Android's status/navigation bars are
  hidden (immersive; swipe from the edge to show them briefly).
- **Screen pinning** stops workers from leaving the app: Android Settings → Security →
  App pinning → on. Open Toko Frederik, open the recent-apps view, tap the app icon → Pin.
  Unpinning needs the tablet's own PIN.
- Keep the tablet on its charger, set Settings → Display → Screen timeout as long as possible,
  and turn on automatic date & time (the app uses device time).
- Optional: a dedicated kiosk launcher (e.g. Android "Dedicated device" / a MDM) for full lock-down.

## Structure
```
lib/
  core/        db (drift tables), time (Amsterdam, Clock), security (PIN hash, attempt lock),
               format, widgets (keypad, date/time field), kiosk, share
  features/
    clock/       worker clock screen + ClockService (state machine, double-tap guard)
    auth/        owner PIN setup and prompt
    admin/       admin shell (navigation, idle lock) + shared providers
    dashboard/   summary + Needs Attention
    attendance/  domain: calculator, attention rules, validator; list + shift editor
    reports/     monthly report, Excel/PDF exporters, report screens
    workers/     worker repository + screens
    settings/    settings repository + screen
    backup/      backup/restore
    demo/        demo data
test/          unit, database and widget tests (in-memory SQLite)
```
