# Push-Up Tracker

<p align="center">
  <img src="assets/branding/app_icon.png" alt="Push-up Tracker app icon: a brass push-up silhouette under a rep arc on midnight navy" width="112">
</p>

An offline-first Flutter app for people who train push-ups at home. It logs reps for the day, runs guided workouts with a proximity-sensor rep counter, advances a progressive overload plan, and shows streaks, achievements, a year of activity, a 14-day chart, and body weight. No account, no backend, no ads. Every record stays in local `SharedPreferences`.

Built with Flutter 3.50.1 (Dart 3.14) and Material via `material_ui`.

<p align="center">
  <img src="docs/screenshots/home.png" alt="Home dashboard with today's count, streak stats, workout shortcut, quick log, and daily goal" width="300">
</p>

## Screenshots

| Workout | Progress | Calendar |
| --- | --- | --- |
| <img src="docs/screenshots/workout.png" width="240" alt="Workout screen with the push-up illustration card, rep circle, current set, End set, Undo, +1, and Finish workout"> | <img src="docs/screenshots/progress.png" width="240" alt="14-day bar chart with total, average, best day, and streak"> | <img src="docs/screenshots/calendar.png" width="240" alt="Year-long activity heat map"> |
| **Achievements** | **Body weight** | **Presets** |
| <img src="docs/screenshots/achievements.png" width="240" alt="Achievement grid with 12 badges, 8 unlocked"> | <img src="docs/screenshots/weight.png" width="240" alt="Body weight trend line and latest weigh-in"> | <img src="docs/screenshots/presets.png" width="240" alt="Six workout presets with set and rep ranges"> |

| Settings | Landscape workout |
| --- | --- |
| <img src="docs/screenshots/settings.png" width="240" alt="Settings with daily reminder toggle and time"> | <img src="docs/screenshots/workout-landscape.png" width="480" alt="Workout counter in landscape orientation"> |

## Features

### Daily dashboard

- Today's total with progress toward the daily goal (default 50, editable).
- Streak, this week, best day, and all-time totals.
- Quick log `+1` and `+10`, plus reset today behind a confirmation dialog.

### Guided workout with automatic rep counting

Place the phone flat on the floor, screen up, under your chest. The proximity sensor detects each rep on the near-to-far edge, so the app counts while you push. The workout screen also supports:

- Manual tap on the rep circle to add one rep (also exposed as a screen-reader button).
- `Undo` to remove the last rep, `End set` to record the set and start a 60-second rest, `Skip rest` to move on.
- `Finish workout` to save the session, add its reps to the day, and compute the next plan.

The counter falls back to tap input when no proximity sensor is available.

### Brand assets and workout artwork

- A custom Android launcher icon replaces the stock Flutter logo: a brass push-up emblem with a rep arc on midnight navy, with legacy mipmaps plus adaptive foreground, background, and monochrome layers for themed icons.
- Tall portrait workout screens (viewport height of 760 logical pixels or more) show an editorial push-up illustration in a 120 px card above the rep circle. The image scales to fit without cropping. It is hidden in landscape and on shorter portrait screens so the count and controls keep priority.
- Both assets were generated locally with ComfyUI, color-graded to the app palette, and bundled for offline use. Editable masters live in `assets/branding/` and are not part of the app bundle.

### Double progression

The plan starts at 3 sets of 8 reps in an 8-12 range. After each finished session:

- Every set reached the top of the range: the working target rises by 1.
- Every set cleared the bottom of the range: the target stays.
- Any set missed the bottom: the target drops by 1.

Plan state persists between sessions, so the next workout picks up where the last one ended.

### Workout presets

| Preset | Sets x reps | Intent |
| --- | --- | --- |
| Greyskull | 3 x 8-12 | Classic double progression. Bump the target when all sets hit 12. |
| 500 Challenge | 10 x 10-50 | Hit 500 push-ups as fast as you can throughout the day. |
| Pyramid | 10 x 1-10 | Start at 1, climb to 10, come back down. 55 total reps. |
| Endurance | 5 x 20-25 | High reps, low rest. 5 sets of 20. |
| Strength | 5 x 5-8 | Heavy focus: 5 sets of 5 with long rest. |
| Volume | 4 x 15-20 | Accumulate reps with moderate sets. |

Selecting a preset in the Presets screen makes it active for the next workout. The workout screen reads the plan at start, so a preset chosen now is never replaced by stale state.

### Achievements

Twelve badges derived from the local log:

| Badge | Requirement |
| --- | --- |
| First Rep | Complete your first push-up |
| Getting Started | 10 push-ups in a day |
| Half Century | 50 push-ups in a day |
| Century | 100 push-ups in a day |
| Consistent | 3-day streak |
| Week Warrior | 7-day streak |
| Monthly Master | 30-day streak |
| Thousand Club | 1,000 total push-ups |
| Iron Will | 5,000 total push-ups |
| Push-up Legend | 10,000 total push-ups |
| Dedicated | Work out on 30 different days |
| Devoted | Work out on 100 different days |

### Activity calendar

A 364-day heat map of daily volume, grouped by weekday with month labels, so gaps and training blocks are visible at a glance.

### 14-day progress

A bar chart of the last 14 days with total, daily average, best day, and current streak. Today's bar is highlighted.

### Body weight

Log weight in kilograms and follow the trend on a line chart with the latest value and change over time. Corrupt or missing stored data falls back to an empty chart instead of crashing.

### Daily reminder

An optional local notification at a chosen time, scheduled with `flutter_local_notifications` and the device timezone. On platforms without notification support, the app shows an explanatory card and keeps tracking locally.

### Local-first storage

- Dates use the device-local day, never UTC, so a 23:30 rep belongs to today.
- The data model is pure Dart and unit-tested.
- `LogStore` takes an injected `SharedPreferences`, which keeps tests hermetic.

## Project structure

```
lib/
├── main.dart                     Entry point, app shell, notification init
├── models/
│   ├── day_log.dart              Date-keyed daily counts, JSON encode/decode
│   ├── workout_session.dart      Set reps and session total
│   ├── workout_presets.dart      Six built-in presets
│   └── body_weight.dart          Date-keyed weigh-ins
├── screens/
│   ├── home_page.dart            Dashboard, quick log, goal, shortcuts
│   ├── counter_screen.dart       Proximity workout, sets, rest, finish
│   ├── progress_chart.dart       14-day bar chart
│   ├── calendar_heat_map.dart    364-day heat map
│   ├── achievements_screen.dart  Badge grid
│   ├── body_weight_screen.dart   Weight input and trend
│   ├── workout_presets_screen.dart  Preset picker
│   └── settings_screen.dart      Daily reminder
├── services/
│   ├── log_store.dart            SharedPreferences persistence
│   ├── progression.dart          Double progression rules
│   ├── achievements.dart         Stats and badge evaluation
│   ├── rep_counter.dart          Pure proximity edge-detection logic
│   ├── proximity_rep_counter.dart  Sensor stream wrapper
│   └── notification_service.dart Daily reminder scheduling
├── theme/
│   └── app_theme.dart            Palette, typography, component themes
└── widgets/
    ├── app_widgets.dart          Shared header, icon button, press motion, responsive columns
    └── workout_artwork.dart      Framed push-up illustration card
assets/fonts/                     Bundled Inter weights (Regular through Black)
assets/images/                    Bundled workout_pushup.webp
assets/branding/                  Editable icon and illustration masters (not bundled)
tool/build_brand_assets.py        Rebuilds Android icons and bundled WebP from masters
test/                             Unit, widget, and asset tests
docs/screenshots/                 Images used above
DESIGN.md, PRODUCT.md             Design system and product context
```

Android launcher resources live under `android/app/src/main/res/mipmap-*`.
Adaptive icons are declared in `mipmap-anydpi-v26/ic_launcher.xml`, with the
background color `#14294A` and foreground/monochrome mipmaps generated by
`python tool/build_brand_assets.py` (requires Pillow).

## Data model

All data lives in `SharedPreferences`. On Android the keys appear with the platform's `flutter.` prefix.

| Key | Type | Contents |
| --- | --- | --- |
| `daily_log` | JSON string | Map of `yyyy-MM-dd` (local date) to rep count |
| `goal` | int | Daily goal, default `50` |
| `plan_sets` | int | Working sets in the current plan |
| `plan_min` / `plan_max` | int | Rep range bounds |
| `plan_current` | int | Current working reps per set |
| `active_preset` | string | Selected preset id, if any |
| `body_weight` | JSON string | Map of `yyyy-MM-dd` to kilograms |
| `reminder_enabled` | bool | Daily reminder on or off |
| `reminder_hour` / `reminder_minute` | int | Reminder time in 24-hour local time |

## Design system

The visual language is documented in [DESIGN.md](DESIGN.md) with tokens, component specs, and named do/don't rules; [PRODUCT.md](PRODUCT.md) records product context. The app uses a members'-club palette (deep navy, muted gold, restrained brick and sage accents), bundled Inter for first-frame consistency offline, a custom brass push-up launcher icon, a locally generated editorial push-up illustration for the workout screen, a shared press-scale motion that respects the platform reduce-motion setting, and explicit semantics on custom controls so assistive technology can activate them. The artwork is exposed to screen readers as an image with the label "Illustration of an athlete doing a push-up".

## Getting started

### Prerequisites

- Flutter SDK 3.50.1 or newer (Dart ^3.14.0)
- Android SDK for Android builds; Xcode for iOS, or Linux desktop dependencies for a desktop run
- A connected device or emulator

### Run

```bash
git clone https://github.com/sirijiji/pushup-tracker.git
cd pushup-tracker
flutter pub get
flutter run -d android
```

### Analyze and test

```bash
flutter analyze   # expected: No issues found
flutter test      # 51 tests
```

### Build

```bash
flutter build apk --release
```

## Testing

51 tests across eight files:

| File | Covers |
| --- | --- |
| `day_log_test.dart` | Local-date keys, JSON round-trip, add and reset |
| `log_store_test.dart` | Defaults, corrupt JSON fallback, persistence across store instances |
| `log_store_plan_test.dart` | Plan defaults, round-trip, and clamping of invalid stored values |
| `progression_test.dart` | Bump, hold, drop rules and plan transitions |
| `rep_count_logic_test.dart` | Near-to-far edge detection and debounce |
| `counter_screen_test.dart` | Target line, sensor reps, undo, end set, semantics tap, landscape, artwork visibility on tall/short portrait screens (including system insets), contained image fit, image semantics, session callback |
| `widget_test.dart` | Dashboard rendering, quick log, shortcut semantics, preset freshness for the next workout |
| `brand_assets_test.dart` | Branding master sizes and artwork backdrop, legacy/adaptive/monochrome icon dimensions and transparency, adaptive safe-circle containment, adaptive XML, bundled WebP dimensions/size, branding masters kept out of the asset bundle |

## Dependencies

| Package | Version | Purpose |
| --- | --- | --- |
| `material_ui` | ^1.11.1 | Material widgets, shipped separately from the Flutter SDK |
| `shared_preferences` | ^2.5.6 | Local key-value persistence |
| `intl` | ^0.20.3 | Date formatting and local date keys |
| `proximity_sensor` | ^2.0.0 | Nose-touch rep detection |
| `fl_chart` | ^1.3.2 | 14-day progress and body weight charts |
| `flutter_local_notifications` | ^23.0.4 | Daily reminder |
| `timezone` | ^0.11.2 | Timezone-aware notification scheduling |
| `flutter_timezone` | ^5.1.1 | Resolve the device timezone |
| `flutter_lints` (dev) | ^6.0.0 | Recommended lint set |

Inter is bundled from `assets/fonts/`; no font is downloaded at runtime.

### Android toolchain

| Component | Version |
| --- | --- |
| Gradle wrapper | 9.5.0 |
| Android Gradle Plugin | 9.3.1, built-in Kotlin |
| Kotlin | 2.4.20 |
| `compileSdk` | 37 (required by `flutter_local_notifications` 23.x) |
| Java | 17 with core-library desugaring |

## License

No license file is included in this repository. All rights reserved by the author unless a license is added.
