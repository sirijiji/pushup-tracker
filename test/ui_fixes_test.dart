import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pushup_tracker/models/body_weight.dart';
import 'package:pushup_tracker/models/day_log.dart';
import 'package:pushup_tracker/screens/achievements_screen.dart';
import 'package:pushup_tracker/screens/body_weight_screen.dart';
import 'package:pushup_tracker/screens/calendar_heat_map.dart';
import 'package:pushup_tracker/screens/progress_chart.dart';
import 'package:pushup_tracker/screens/settings_screen.dart';
import 'package:pushup_tracker/screens/workout_presets_screen.dart';
import 'package:pushup_tracker/services/achievements.dart';
import 'package:pushup_tracker/services/log_store.dart';
import 'package:pushup_tracker/theme/app_theme.dart';

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(400, 1000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(MaterialApp(theme: AppTheme.darkTheme, home: child));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets(
    'achievements show badge progress without a repeated stat strip',
    (tester) async {
      final today = DayLog.dateKey(DateTime.now());
      await _pumpScreen(
        tester,
        AchievementsScreen(stats: Stats(DayLog(entries: {today: 60}))),
        size: const Size(400, 1500),
      );

      expect(find.text('Best Day'), findsNothing);
      expect(find.text('3 / 12'), findsOneWidget);
      expect(find.text('60 / 100'), findsOneWidget);
      expect(find.text('60 / 1,000'), findsOneWidget);
    },
  );

  testWidgets(
    'presets drop rest claims, fit copy, and use multiplication signs',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await _pumpScreen(
        tester,
        WorkoutPresetsScreen(store: LogStore(prefs)),
        size: const Size(400, 1500),
      );

      expect(
        find.text('Classic double progression: add a rep at 12.'),
        findsOneWidget,
      );
      expect(find.text('3 × 8-12 reps'), findsOneWidget);
      expect(find.text('5 × 20-25 reps'), findsOneWidget);
      expect(find.textContaining('low rest'), findsNothing);
      expect(find.textContaining('long rest'), findsNothing);
    },
  );

  testWidgets('progress uses an inline summary and labels today clearly', (
    tester,
  ) async {
    final today = DayLog.dateKey(DateTime.now());
    final entries = <DateTime, int>{};
    for (var i = 0; i < 14; i++) {
      entries[today.subtract(Duration(days: 13 - i))] = 25 + (i % 4) * 10;
    }

    await _pumpScreen(
      tester,
      ProgressChart(log: DayLog(entries: entries), goal: 50),
      size: const Size(400, 1000),
    );

    expect(find.text('TOTAL'), findsOneWidget);
    expect(find.text('DAILY AVG'), findsOneWidget);
    expect(find.text('LAST 14 DAYS'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Avg'), findsNothing);
  });

  testWidgets('body weight uses a compact summary with truthful load copy', (
    tester,
  ) async {
    final today = DayLog.dateKey(DateTime.now());
    final weights = <DateTime, double>{};
    for (var i = 0; i < 15; i++) {
      weights[today.subtract(Duration(days: 14 - i))] = 74.1 + i * 0.3;
    }
    SharedPreferences.setMockInitialValues({
      'body_weight': BodyWeight(entries: weights).encode(),
    });
    final prefs = await SharedPreferences.getInstance();

    await _pumpScreen(
      tester,
      BodyWeightScreen(
        bodyWeightStore: BodyWeightStore(prefs),
        dayLog: DayLog(entries: {today: 11}),
      ),
    );

    expect(find.text('LATEST'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('11 reps'), findsOneWidget);
    expect(find.textContaining('kg lifted'), findsOneWidget);
    expect(find.text('RECENT WEIGH-INS'), findsOneWidget);
    expect(find.text('Volume'), findsNothing);
  });

  testWidgets('body weight empty state does not promise relative strength', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await _pumpScreen(
      tester,
      BodyWeightScreen(
        bodyWeightStore: BodyWeightStore(prefs),
        dayLog: DayLog(),
      ),
    );

    expect(
      find.textContaining('estimate the load you lift each day'),
      findsOneWidget,
    );
    expect(find.textContaining('relative strength'), findsNothing);
  });

  testWidgets('activity legend labels the numeric range', (tester) async {
    await _pumpScreen(
      tester,
      CalendarHeatMap(log: DayLog(), goal: 50),
      size: const Size(400, 1200),
    );

    expect(find.text('0'), findsOneWidget);
    expect(find.text('50+'), findsOneWidget);
    expect(find.text('Less'), findsNothing);
    expect(find.text('More'), findsNothing);
  });

  testWidgets(
    'settings keeps the privacy promise visible when reminders work',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await _pumpScreen(
        tester,
        SettingsScreen(store: LogStore(prefs), notificationsSupported: true),
      );

      expect(
        find.text('Your workout data never leaves this device.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Reminders need notification permission'),
        findsNothing,
      );
    },
  );
}
