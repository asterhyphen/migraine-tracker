# Migraine Tracker

A calm, privacy-first Flutter app for logging migraines, tracking triggers, monitoring next-day persistence, and reviewing recurrence patterns — stored 100% locally on your device.

---

## Features

- **Fast symptom logging**: Record migraine date, 1–10 pain intensity (with haptic steps and severity color cues), painkiller use, probable triggers, notes, and next-day outcome.
- **Next-day persistence follow-up**: Logs default to `Unknown` (never assumed resolved or persisted). Follow up from next-day notifications with quick actions, the Home follow-up card, History, or Entry details.
- **Risk forecast & feedback calibration**: On-device log-odds forecaster combining robust EWMA/MAD cycle intervals, empirical survival hazard, persistence carry-over, Laplace-smoothed weekday rates (using pain-free logs), clustering momentum, medication rebound risk, and damped feedback calibration.
- **Clean statistics & detailed analytics**:
  - Compact month selector and month-over-month comparison (with medically accurate delta polarity).
  - Intensity-coded monthly calendar, `0–10` clinical intensity trend line, single-series weekly count & intensity bars, painkiller usage meter, ranked trigger bars, and resolution/persistence stacked bar.
  - Optional **Detailed** toggle for cycle periodicity, weekday vulnerability, trigger impact deltas & co-occurrence pairs, severity volatility (`σ`), and Medication Overuse Headache (MOH) guard.
- **Smart notifications**: Daily log reminders, daily Yes/No check-in surveys (with green/red indicator cues), gentle stale check-ins, next-day persistence follow-ups, and scheduled medication reminders. Non-medication reminders automatically pause on days you have already logged.
- **Custom causes with Title Case normalization**: Manage reusable triggers directly in Settings or inline while logging. Inputs normalize automatically via `StringUtils.toTitleCase()`.
- **NFC quick-log shortcut**: Program an NFC tag with `migraine-tracker://log` to open logging in one tap.
- **On-device CSV backup**: Export and import migraine entries (including next-day outcomes) as CSV.
- **Photophobia-safe themes**: Low-glare **Obsidian Calm** dark mode (Space Grotesk + Plus Jakarta Sans) and **Daylight Clarity** light mode (Manrope + Plus Jakarta Sans).

---

## Privacy & Medical Disclaimer

- **Local-only storage**: All entries, causes, settings, and prediction feedback remain on your device in SQLite and `SharedPreferences`. Data leaves the device only when you manually export a CSV file.
- **Not medical advice**: This app is a personal tracking tool and is not a substitute for professional medical diagnosis or treatment.

---

## Architecture

Feature-first, modular layout (see [`AGENTS.md`](AGENTS.md) and [`design.md`](design.md)):

```text
lib/
  main.dart                         # App shell, navigation, deep links, reminder hooks
  core/
    services/                       # ReminderService (local notifications & suppression)
    theme/                          # AppTheme, semantic colors, AppMotion tokens
    utils/                          # Date, string (toTitleCase), and version helpers
    widgets/                        # AppSurfaceCard, AppBadge, AppSnackBar, AppAnimated
  features/
    settings/                       # Settings, BackupService, onboarding, legal pages
    tracker/
      data/                         # SQLite MigraineDb (v3), repositories, feedback repo
      models/                       # MigraineEntry, MigraineOutcome, PredictionResult
      providers/                    # Riverpod notifiers
      services/                     # MigrainePredictionService
      pages/
        _utils/                     # Pure helpers & statistical computations
        _widgets/stats/             # Modular Stats cards, calendar, charts, advanced suite
```

---

## Development

### Prerequisites
- Flutter SDK (`^3.10.3` Dart SDK)
- Android Studio / Android SDK (for APK builds) or Xcode (for iOS/macOS)

### Common Commands
```bash
flutter pub get
flutter run
dart analyze
flutter test --no-pub
flutter build apk --release
```

> **Note (macOS external exFAT drives)**: Run `git config core.filemode false` once and clean `._*` AppleDouble files inside `build/` if `flutter test` throws a deletion error on `._native_assets.json`.

---

## Versioning & Releases

- App version is declared in `pubspec.yaml` (`MAJOR.MINOR.PATCH+BUILD`).
- User-facing UI formats versions cleanly via `VersionUtils.formatDisplayVersion()` (e.g. `v1.1.0`, without raw `+build` suffixes).
- Release workflow follows a **tags-first** policy documented in [`AGENTS.md`](AGENTS.md):
  1. Bump `pubspec.yaml` and verify analyzer + tests.
  2. Build `flutter build apk --release` and compute SHA-256 checksum.
  3. Create & push annotated git tag (`vX.Y.Z`) and document changes under `docs/releases/vX.Y.Z.md`.
  4. Publish the GitHub Release with the attached production APK only when explicitly requested.

---

## Contact

Developed by **Ahmed Siddiqua** — [asterhyphen.xyz](https://asterhyphen.xyz) · [ahmed@asterhyphen.xyz](mailto:ahmed@asterhyphen.xyz)
