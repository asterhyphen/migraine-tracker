# AGENTS.md — Migraine Tracker Engineering Guide

This file defines the architectural, UI, quality, git, and release standards for every change made in this repository. Follow it on every task.

---

## 1. Architecture: Feature-First & Modular

Keep business logic, persistence, state, and UI strictly separated under `lib/`:

```text
lib/
  main.dart                         # App shell, navigation, lifecycle hooks
  core/
    services/                       # Cross-cutting OS services (notifications, etc.)
    theme/                          # AppTheme, semantic colors, AppMotion tokens
    utils/                          # Pure reusable helpers (dates, title case, versions)
    widgets/                        # Shared quiet primitives (AppSurfaceCard, AppSnackBar, AppAnimated)
  features/
    settings/
      data/                         # Settings persistence repository
      models/                       # AppSettings, MedicationReminder
      providers/                    # Riverpod settings notifiers
      services/                     # BackupService (CSV import/export)
      pages/
        dialogs/                    # Focused modal sheets and dialogs
        sections/                   # Single-responsibility settings sections
        widgets/                    # Settings-local UI primitives
    tracker/
      data/                         # SQLite DB, repositories, prediction feedback repo
      models/                       # MigraineEntry, MigraineOutcome, PredictionResult
      providers/                    # Entries, causes, prediction Riverpod providers
      services/                     # MigrainePredictionService (pure domain logic)
      pages/
        _utils/                     # Pure screen calculation helpers
        _widgets/                   # Feature-local widgets
          stats/                    # Modular Stats cards, charts, calendar, advanced suite
```

### Rules
- Keep page widgets lean; move calculations to `_utils/` or `services/`, persistence to `data/`, and reusable UI chunks to `_widgets/` or `sections/`.
- Avoid monolithic widget files (target `< 450` lines per file). Split large screens into cohesive modules (like `_widgets/stats/`).
- Do not duplicate inline card decorations, status dots, badges, or animation curves — reuse `AppSurfaceCard`, `AppBadge`, `AppStatusDot`, `AppSectionTitle`, `AppStateSwitcher`, `AppCollapsible`, and `AppMotion`.
- Never swallow domain state in widgets when a Riverpod provider should hold it (`ViewMigrainePage` observes `migraineEntriesProvider` so updates animate in place without popping).

---

## 2. Design System & Motion Standards

Reference [`design.md`](design.md) before modifying or adding UI:
- **Photophobia-safe palettes**: Never use pure `#000000` in dark mode or blinding white full-screen canvases in light mode. Always use `Theme.of(context).colorScheme` and semantic extensions (`positive`, `caution`, `severe`, `hairline`, `raisedSurface`, `mutedText`, `secondaryText`, `severityColor()`).
- **No slop chrome**: No rainbow bars for a single series, no hue gradients on cards/buttons, no colored drop shadows or glowing dots, no looping pulse/wave animations on static cards, no sparkle icons, no uppercase tracked labels, and no exclamation marks in UI copy.
- **Typography & numbers**: Space Grotesk (dark), Manrope (light), Plus Jakarta Sans body. Keep weights at `400–600`, sentence case everywhere, and `FontFeature.tabularFigures()` on metrics, dates, counts, and chart labels.
- **Global motion**: Always use `AppMotion` (`Cubic(0.22, 1, 0.36, 1)`, durations `fast 150ms / normal 220ms / medium 340ms / slow 450ms`) and respect `MediaQuery.disableAnimationsOf(context)`. Use `AppStateSwitcher` and `AppCollapsible` for state transitions such as marking outcomes ("Got better" / "Persisted").
- **Input normalization**: Always run user-entered triggers, causes, and medication names through `StringUtils.toTitleCase()`.
- **Overflow safety**: Wrap variable text in `Expanded` / `Flexible` with `overflow: TextOverflow.ellipsis`. Use responsive equal-width grids (`Row` + `Expanded`) instead of rigid fixed widths.

---

## 3. Notification Policy

- When **any entry (including a migraine) is logged for today**, suppress same-day non-medication push notifications:
  - Daily log reminder -> defer to tomorrow.
  - Daily check-in survey -> defer to tomorrow.
  - Gentle (stale) check-in -> push `staleReminderDays` into the future.
  - Yesterday's follow-up push -> suppress same-day popup (handle quietly via the in-app Home `FollowUpCard`).
- Scheduled **medication reminders** intentionally stay active even on migraine days.

---

## 4. Versioning Standard

- Store semantic version + build code in `pubspec.yaml` as `version: MAJOR.MINOR.PATCH+BUILD` (bump `BUILD` on every release APK).
- **Never** display raw `+1` / `+buildNumber` suffixes in user-facing UI. Always format through `VersionUtils.formatDisplayVersion(info.version)` (e.g. `v1.1.0`).

---

## 5. Verification Before Every Commit

1. Run `dart analyze` (zero errors/warnings/infos) on changed files — or full `flutter analyze` on APFS/Linux.
2. Run unit tests: `flutter test --no-pub` (on macOS exFAT external drives, clear `._*` AppleDouble files inside `build/` before running tests if Flutter reports a deletion crash on `._native_assets.json`).
3. Ensure no accidental `flutter_*.log`, `.DS_Store`, or `._*` files are staged.

---

## 6. Git Workflow: Commit & Push After Every Change

- Commit and push to `origin/main` **after every logical change**:
  ```bash
  git add <changed files>
  git commit -m "<type>(<scope>): <concise summary>"
  git push origin main
  ```
- Keep commits small, focused, and conventional (`feat`, `fix`, `refactor`, `docs`, `chore`, `test`).
- On external exFAT volumes, ensure `git config core.filemode false` is set so file-permission metadata does not pollute diffs.

---

## 7. Production APK, Tagging & GitHub Releases

### Production APK
Build a release APK for every release milestone:
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`.

**Archive every generated production APK** into the root `production apks/` folder as `production apks/migraine-tracker-vX.Y.Z.apk` and record its SHA-256 checksum (`shasum -a 256`):
```bash
mkdir -p "production apks"
cp build/app/outputs/flutter-apk/app-release.apk "production apks/migraine-tracker-vX.Y.Z.apk"
shasum -a 256 "production apks/migraine-tracker-vX.Y.Z.apk"
```
APK binaries inside `production apks/` are gitignored (`production apks/*.apk`) to keep repository history lightweight; attach the archived file directly when creating a GitHub Release.

> Note: Check `android/app/build.gradle.kts` signing configuration before public store distribution (if using the default debug signing config, note it clearly in release documentation).

### Tags First, Releases Only When Explicitly Requested
1. **Always tag first** once the release APK is verified:
   ```bash
   git tag -a vX.Y.Z -m "Release vX.Y.Z"
   git push origin vX.Y.Z
   ```
2. **Prepare release notes** in `docs/releases/vX.Y.Z.md` containing:
   - Version & build number
   - Categorized list of changes (Features, Fixes, Refactors, Documentation)
   - Upgrade & installation notes
   - APK filename, size, and SHA-256 checksum
3. **Create a GitHub Release ONLY when explicitly requested by the user**, attaching the production APK from `production apks/` and full changelog:
   ```bash
   gh release create vX.Y.Z "production apks/migraine-tracker-vX.Y.Z.apk" \
     --title "Migraine Tracker vX.Y.Z" \
     --notes-file docs/releases/vX.Y.Z.md
   ```
