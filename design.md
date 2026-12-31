# Design System & Principles

Core direction for **Migraine Tracker**: a calm, exact, low-glare clinical notebook built for people managing recurring migraines and photophobia.

---

## 1. Core Principles

- **Photophobia defense**: Never use pure `#000000` in dark mode or harsh full-screen white in light mode. Keep surfaces neutral and quiet; reserve semantic color for data and status moments (calendar dots, risk meter, intensity trend).
- **Low cognitive load during pain**: Primary actions stay obvious (`>= 44pt` touch targets), grouped cleanly with hairline borders and progressive disclosure.
- **Quiet chrome**: No hue gradients on cards/buttons, no colored drop shadows or glowing dots, no looping pulse/wave animations on static surfaces, no sparkle icons, no uppercase tracked labels, and no exclamation marks in UI copy.

---

## 2. Color Palettes

### Dark — Obsidian Calm
| Role | Hex | Usage |
| :--- | :--- | :--- |
| Scaffold background | `#090D14` | Deep obsidian canvas |
| Card surface | `#111927` | Flat primary surface |
| Raised surface | `#162132` | Inputs, nested tiles, chips |
| Primary accent | `#5AE4A8` | Primary actions, active trend, selection |
| Positive | `#4CC38A` | Mild severity, resolved outcome, fewer episodes |
| Caution | `#E5A94C` | Moderate severity, caution thresholds |
| Severe / error | `#E56A75` | Severe pain, persisted outcome, MOH risk |
| Tertiary | `#7B9BFF` | Informational neutral accent |
| Primary text | `#E8EEF8` | Primary copy |
| Hairline | `onSurface @ 8%` | Quiet structural borders |

### Light — Daylight Clarity
| Role | Hex | Usage |
| :--- | :--- | :--- |
| Scaffold background | `#F6F8FB` | Porcelain mist canvas |
| Card surface | `#FFFFFF` | Flat elevated surface |
| Raised surface | `#EDF2F7` | Inputs, nested tiles, chips |
| Primary accent | `#0B826D` | Primary actions, active trend, selection |
| Positive | `#0B826D` | Mild severity, resolved outcome, fewer episodes |
| Caution | `#C2740A` | Moderate severity, caution thresholds |
| Severe / error | `#C8323B` | Severe pain, persisted outcome, MOH risk |
| Tertiary | `#3B6FE8` | Informational neutral accent |
| Primary text | `#161F2E` | Primary copy |
| Hairline | `onSurface @ 9%` | Quiet structural borders |

Access semantic tokens via `Theme.of(context).colorScheme` extensions in `lib/core/theme/app_theme.dart` (`positive`, `caution`, `severe`, `hairline`, `raisedSurface`, `mutedText`, `secondaryText`, `severityColor()`).

---

## 3. Typography

- **Dark headings**: Space Grotesk
- **Light headings**: Manrope
- **Body / UI**: Plus Jakarta Sans
- **Weights**: `400` regular, `500` medium, `600` semibold (no `800`/`900`).
- **Case & tracking**: Sentence case everywhere. Zero letter-spacing on text `<= 16pt`; tight tracking only on large display sizes (`>= 26pt`).
- **Figures**: Always use `FontFeature.tabularFigures()` for metrics, dates, counts, percentages, and chart labels.

---

## 4. Motion (`lib/core/theme/app_motion.dart`)

- Strong ease-out curve for entrances and exits: `AppMotion.curve = AppMotion.exitCurve = Cubic(0.23, 1.0, 0.32, 1.0)` (zero `ease-in`, zero bounce/overshoot).
- Durations: `fast` 150ms, `exit` 200ms, `normal` 220ms, `medium` 250ms, `slow` 300ms, `confirmHold` 850ms.
- Reusable widgets (`lib/core/widgets/app_animated.dart`): `AppStateSwitcher`, `AppCollapsible`, `AppPressScale`, `AppConfirmationBanner`, `AppEntrance`.
- Always honor `MediaQuery.disableAnimationsOf(context)` (keep opacity/color feedback, drop movement/scale/rotation).

---

## 5. Spatial Grid & Radius

- **4px spacing scale**: `4, 8, 12, 16, 20, 24, 32`.
- **Nested radii**: outer `16`, inner card/tile `10–12`, small badge/tag `6–8`.
- **Overflow safety**: wrap variable text in `Expanded` / `Flexible` with `TextOverflow.ellipsis`; use equal-width responsive `Row`s instead of rigid widths.

---

## 6. Input & Version Formatting

- User-entered triggers, causes, and medication names must use `StringUtils.toTitleCase()`.
- App versions must display cleanly via `VersionUtils.formatDisplayVersion()` (e.g. `v1.1.0`), never showing raw `+1` / `+build` suffixes.
