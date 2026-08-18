# PushUp Tracker — Implementation Brief

You are implementing a minimal push-up tracker Flutter app in this repository
(/home/ubuntu/workspace-flutter/pushup_tracker). The scaffold already exists
(flutter create, platforms: android/ios/linux) and is committed. Implement the
feature code ONLY. Do not run `git commit` — the orchestrator handles git.

## Product requirements

"Track and follow push-ups from the current user" — the simplest possible app:

1. One home screen, dark-friendly Material 3 theme, English UI.
2. A large today counter: number of push-ups done today, persisted locally.
3. A big "+1 push-up" button (FilledButton, prominent) and a "+10" quick-add
   button; a small "Reset today" affordance with a confirmation dialog.
4. A small "Today's goal" row: default goal 50 push-ups/day, editable via a
   simple dialog with a TextField. Show progress (e.g. "24 / 50" and a
   LinearProgressIndicator) and a celebratory state ("Goal reached! 💪") when
   today's count >= goal.
5. A compact "Last 7 days" list showing each day's total (label = weekday,
   e.g. "Mon 24"), most recent first, with today highlighted.
6. Persistence: SharedPreferences is enough for this scope (< 100 entries).
   Store:
   - `daily_log` -> JSON map of ISO date key (yyyy-MM-dd) -> int count
   - `goal` -> int (default 50)
7. Every button interaction must give immediate visual feedback (setState);
   persistence is fire-and-forget async (await, no loading states needed).

## Required structure (keep it small — this is meant to be a simple app)

- lib/main.dart          — entry + MaterialApp + theme (< 80 lines)
- lib/models/day_log.dart — pure-Dart model: parse/serialize a
  Map<DateTime, int> from the SharedPreferences JSON string; key formatting
  helper using the intl package (DateFormat('yyyy-MM-dd')). Unit-testable,
  no Flutter imports.
- lib/services/log_store.dart — SharedPreferences-backed store: load(),
  addPushUps(DateTime day, int delta), setGoal(int), resetDay(DateTime day).
  Injectable SharedPreferences instance for tests.
- lib/screens/home_page.dart — the single screen (stateful; setState).
- lib/widgets/... — only if a widget is reused more than once; otherwise keep
  widgets private inside home_page.dart.

Use `setState` + StatefulWidget (no provider/riverpod/bloc — overkill here).
Add `shared_preferences` and `intl` via `flutter pub add`.

## Pitfalls to respect (from the orchestrator's experience)

- Create TextEditingController in initState, dispose in dispose(). Never
  create controllers inside build() or StatefulBuilder builders.
- The generated test/widget_test.dart references MyApp which will no longer
  exist after you rename the root widget — rewrite it to pump the real app
  (export PushUpTrackerApp from main.dart) and assert the today counter
  starts at 0 with the default goal visible.
- Material 3: use `useMaterial3: true` in the app ThemeData. In tests, use
  plain ColorTokens (e.g. theme.colorScheme.surfaceContainerLow is fine — just
  make the test MaterialApp match the real one, or keep test assertions on
  visible Text widgets, not colors).
- intl: `flutter pub add intl` may pin; if pub complains about a version
  conflict with flutter_localizations, pin the exact intl version it wants.
- Local date keys MUST use the device-local date (DateTime.now()), not UTC —
  use DateFormat with the local timezone.
- Do not add any platform channels, notifications, charts, or extra screens.
  Simplicity is the requirement.

## Quality bar (the orchestrator will verify — do not fake these)

1. `flutter analyze` exits 0 with zero issues.
2. `flutter test` passes all tests (rewritten widget test + at least one unit
   test for DayLog serialization round-trip and one for LogStore add/reset
   logic with an in-memory SharedPreferences mock).
3. `dart format` applied (flutter will complain otherwise).
4. Your final reply: a concise summary of what you implemented, the files you
   changed, and the exact `flutter analyze` / `flutter test` results.

## Environment notes

- Flutter SDK: /home/ubuntu/flutter/bin/flutter (add to PATH: export
  PATH="/home/ubuntu/flutter/bin:$PATH")
- Working directory: /home/ubuntu/workspace-flutter/pushup_tracker
- No Android SDK on this machine — do NOT attempt `flutter build apk` or
  Android-specific builds; analyze/test are the only verification.
