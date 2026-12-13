# ShiftClock

Offline attendance / time-tracking for restaurants. One device stays in the restaurant (iPad,
Android tablet or a Windows PC). Workers clock in/out and start/end breaks with a personal
code; the owner manages workers, fixes mistakes and exports monthly paid hours for the
accountant.

No backend and no account: every restaurant's data lives only on its own device. Each
restaurant sets its own name in Settings (shown on the clock screen and in reports), so the
same app can be sold to and used by many restaurants.

## Where it runs

| Device | How | Updates |
|---|---|---|
| **iPad / iPhone** | Web app: open the link in Safari → Share → **Add to Home Screen**. Starts full screen like an app, works offline after the first visit. | Automatic when online |
| **Desktop** (Windows, Mac, Linux) | Same web app in Chrome/Edge/Safari (Chrome/Edge: ⋮ → *Install ShiftClock*), or the **Windows app** zip from the GitHub release | Web: automatic. Windows app: download the new zip |
| **Android tablet** | APK from the GitHub release (needs the signing key, see Releases) | Install the new APK over the old one |

Web app address: `https://abdullah24-it.github.io/shift-clock/`

> The data stays in the device/browser it was entered on. On iPad, always use the home-screen
> app (not a normal Safari tab) and make a monthly backup: iOS can clear a website's storage
> when the iPad runs very low on space.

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
    the share sheet (or a download in desktop browsers); warns first if shifts still need fixing.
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

## Setting up a new restaurant
1. Install on the restaurant's device (see *Where it runs*).
2. Tap **Beheer** (top right) → choose the owner PIN (twice). Give the PIN only to the owner.
3. **Instellingen** → set the **restaurant name**, language and rounding.
4. **Medewerkers** → add each worker; a unique code is generated (you can change it). Tell each
   worker their code.
5. Lock (bottom left) → the device shows the clock screen.
6. Lock the device to the app (*Kiosk tips*) and make a first backup.

### Demo data
Admin → Instellingen → **Demogegevens laden** adds 5 workers with ~5 weeks of shifts and three
problems for Needs Attention. Codes: Sari 1234, Budi 2345, Dewi 3456, Rizal 4567, Anna 5678.
Only use this for demos, never on a restaurant's real device.

## Monthly routine
1. Admin → Dashboard: fix everything under **Aandacht nodig**.
2. Admin → **Rapporten** → pick the month (defaults to last month) → **Excel** or **PDF** →
   send it to the accountant from the share sheet.
3. Make a backup (below). The dashboard reminds you when the last one is over 30 days old.

## Backup and restore
- **Backup**: Instellingen → **Back-up maken** creates one file with all data
  (`shiftclock_backup_YYYY-MM-DD_HHMM.json`) and opens the share sheet (desktop browsers:
  downloads it). Save it to Files/iCloud, Google Drive or email it to yourself.
- **Restore** (new device, reset, browser data cleared): open ShiftClock → set a PIN →
  Instellingen → **Back-up terugzetten** → pick the file → confirm. All data on that device is
  replaced at once; no restart needed. The same file works on iPad, Android and Windows, so it
  is also how you move a restaurant to another device.

## Kiosk tips
**iPad:** turn on **Guided Access** (Settings → Accessibility → Guided Access, set a passcode).
Open ShiftClock from the home screen and triple-click the side/home button → Start. Workers
can't leave the app; triple-click + passcode ends it. Also set Display & Brightness →
Auto-Lock → Never, keep the iPad on its charger, and leave Date & Time on automatic.

**Android:**
- The screen stays on while the app is open and the system bars are hidden.
- **Screen pinning** stops workers from leaving the app: Settings → Security → App pinning →
  on. Open ShiftClock, open the recent-apps view, tap the app icon → Pin.
- Keep the tablet on its charger and turn on automatic date & time (the app uses device time).

**Windows:** run it full screen on a PC that only does this; use Windows *Assigned access*
(kiosk mode) for full lock-down.

## Releases (GitHub Actions)
Branches: `develop` (daily work) → `staging` (test) → `production` (customers). `main` mirrors
the latest stable state. Every push runs the tests (`ci.yml`).

| Push to | What happens |
|---|---|
| `staging` | Android test app **ShiftClock (staging)** (own data, STAGING ribbon, installs next to the real app) as the pre-release `staging` (`staging.yml`) |
| `production` | Web app deployed to GitHub Pages; Windows zip and Android APK attached to release `v<version>` (`production.yml`) |
| `staging` / `production` | Unsigned iOS build to prove it compiles (`ios.yml`) |

To release: raise `version:` in `pubspec.yaml` (e.g. `1.0.0+1` → `1.0.1+1`), merge into
`production`, push. An existing version is never overwritten.

**Android signing (once):** the APK is skipped until a signing key exists:
```powershell
.\tool\setup_signing.ps1
```
It asks for a password, creates `%USERPROFILE%\shiftclock-upload.jks`, stores it as GitHub
secrets and writes the git-ignored `android/key.properties`. **Back up the .jks file and the
password**: every Android update must be signed with the same key.

**Native iOS app (optional, later):** needs an Apple Developer Program account (paid, yearly)
to sign and ship via TestFlight / App Store. The web app needs none of that.

## Development
Requirements: Flutter 3.47+ (Dart 3.13). Android SDK for Android, Visual Studio C++ for Windows
(and Windows *Developer Mode* on), a Mac only for native iOS.

```powershell
flutter pub get
flutter test
flutter run -d windows      # or: -d chrome, or an Android device
```

After changing database tables or translations:
```powershell
dart run build_runner build   # lib/core/db/app_database.g.dart
flutter gen-l10n              # lib/l10n/app_localizations*.dart
```
After upgrading drift or sqlite3, update the two web database files:
`web/sqlite3.wasm` (from the matching `sqlite3-<version>` release on
github.com/simolus3/sqlite3.dart) and `web/drift_worker.js`
(`dart compile js -O4 tool/drift_worker.dart -o web/drift_worker.js`).

> Windows note: keep the project in a short path (e.g. `D:\Toko`), and if the project is on a
> different drive than the Flutter pub cache, `kotlin.incremental=false` in
> `android/gradle.properties` is required (already set).

## Structure
```
lib/
  core/        db (drift tables), time (Amsterdam, Clock), security (PIN hash, attempt lock),
               format, widgets (keypad, date/time field), kiosk, share, app_info (product name)
  features/
    clock/       worker clock screen + ClockService (state machine, double-tap guard)
    auth/        owner PIN setup and prompt
    admin/       admin shell (navigation, idle lock) + shared providers
    dashboard/   summary + Needs Attention
    attendance/  domain: calculator, attention rules, validator; list + shift editor
    reports/     monthly report, Excel/PDF exporters, report screens
    workers/     worker repository + screens
    settings/    settings repository + screen
    backup/      backup/restore (one JSON file, all platforms)
    demo/        demo data
web/           web app shell, offline service worker, browser database files
tool/          signing setup, drift web worker source
test/          unit, database and widget tests (in-memory SQLite)
```
