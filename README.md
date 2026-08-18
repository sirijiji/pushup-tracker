# 💪 PushUp Tracker

A minimal, offline-first Flutter app that helps you **track and follow your push-ups** — log reps for today, set a daily goal, and keep an eye on your last 7 days of progress.

Built with Flutter **3.47.0** (stable). No accounts, no ads, no cloud — your data stays on your device.

---

## ✨ Features

| Feature | Description |
| --- | --- |
| **Today counter** | Big, always-visible count of push-ups done today |
| **Quick logging** | `+1` and `+10` buttons for fast entry while you work out |
| **Reset with confirmation** | Accidentally logged a set twice? Reset today safely (confirm dialog) |
| **Daily goal** | Default 50 push-ups/day, editable to your own target |
| **Progress feedback** | `24 / 50` label + `LinearProgressIndicator`; celebrates with "Goal reached! 💪" |
| **7-day history** | Compact list of the last 7 days (weekday + count), most recent first, today highlighted |
| **Local persistence** | Everything saved via `SharedPreferences` — no backend, works offline |

---

## 📱 Screens

Single-screen app (`HomePage`) with three logical sections:

```
┌─────────────────────────────────────────┐
│  PushUp Tracker                [reset]  │
│                                         │
│             ┌───────────┐               │
│             │    24     │   ← today     │
│             │ push-ups  │     counter   │
│             └───────────┘               │
│        [ +1 ]        [ +10 ]            │
│                                         │
│  Today's goal            [edit]         │
│  ▓▓▓▓▓▓▓▓▓░░░░░░  24 / 50              │
│  Goal reached! 💪                       │
│                                         │
│  Last 7 days                            │
│  · Mon   24                             │
│  · Sun   12                             │
│  · Sat   30                             │
│  ...                                    │
└─────────────────────────────────────────┘
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) **3.47.0** or newer (Dart ^3.13.0)
- A target platform toolchain: Android Studio / Xcode / Linux desktop deps
- (Optional) A device or emulator

### Run

```bash
# Clone
git clone https://github.com/sirijiji/pushup-tracker.git
cd pushup-tracker

# Get dependencies
flutter pub get

# Run on your platform
flutter run                  # picks a connected device
flutter run -d linux         # Linux desktop
flutter run -d android       # Android device/emulator
```

### Test & analyze

```bash
flutter analyze              # static analysis (expect: No issues found)
flutter test                 # 14 tests (unit + widget)
```

### Build a release binary

```bash
flutter build apk --release            # Android
flutter build linux --release          # Linux desktop
```

> ⚠️ Building Android requires the Android SDK (not present on a bare Linux CI box).

---

## 🧱 Project Structure

```
lib/
├── main.dart                 # Entry point + MaterialApp + theme (< 80 lines)
├── models/
│   └── day_log.dart          # Pure-Dart DayLog model: local-date keys, JSON encode/decode
├── services/
│   └── log_store.dart        # SharedPreferences-backed store (daily_log, goal)
└── screens/
    └── home_page.dart        # Single screen: counter, goal, 7-day history
test/
├── day_log_test.dart         # Model: date-key formatting (local, not UTC), round-trip, add/reset
├── log_store_test.dart       # Store: defaults, corrupt-JSON fallback, persistence across instances
└── widget_test.dart          # Widget: counter starts at 0, +1/+10 update UI immediately
```

---

## 🗄️ Data Model

Everything is persisted locally with `SharedPreferences` — two keys:

| Key | Type | Contents |
| --- | --- | --- |
| `daily_log` | `String` (JSON) | Map of `yyyy-MM-dd` (device-local date) → integer count, e.g. `{"2026-08-18": 24}` |
| `goal` | `int` | Daily goal, default `50` |

Design notes:

- **Date keys use the device-local timezone** (never UTC) — a push-up at 23:30 belongs to *today*, not tomorrow.
- The `DayLog` model is pure Dart (no Flutter imports), so it is trivially unit-testable and could be swapped to another backend (SQLite, file, API) without touching the UI.
- `LogStore` takes an injected `SharedPreferences` instance, which makes tests fast and hermetic (`SharedPreferences.setMockInitialValues`).

---

## 🧪 Testing

14 tests across three files:

- **`day_log_test.dart`** — key formatting uses local date; `encode`/`decode` round-trips; non-map JSON is rejected; `add` and `reset` mutate correctly.
- **`log_store_test.dart`** — default empty log and default goal (50); corrupt JSON falls back to empty; `addPushUps`/`resetDay`/`setGoal` persist across store instances.
- **`widget_test.dart`** — the app renders with counter `0` and goal `50 / 50` visible; tapping `+1` and `+10` updates the counter immediately.

---

## 📦 Dependencies

| Package | Version | Purpose |
| --- | --- | --- |
| `flutter` (SDK) | ^3.47.0 | Framework |
| `shared_preferences` | ^2.5.5 | Local key-value persistence |
| `intl` | ^0.20.3 | Date formatting (`yyyy-MM-dd` keys) |
| `flutter_lints` (dev) | ^6.0.0 | Recommended lint set |

---

## 🔭 Roadmap (ideas, not commitments)

- Weekly/monthly aggregates and streaks
- Export history (CSV / share sheet)
- Configurable workout sessions (sets × reps)
- Light/dark theme toggle
- Optional daily reminder notification

---

## 📄 License

MIT — see [LICENSE](LICENSE).

---

*Generated with Flutter 3.47.0 · implemented with DeepSeek Harness (dsh) · verified with `flutter analyze` + `flutter test`.*
