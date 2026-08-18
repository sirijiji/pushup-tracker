import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pushup_tracker/models/day_log.dart';
import 'package:pushup_tracker/services/log_store.dart';

Future<LogStore> createStore({
  Map<String, Object> initialValues = const {},
}) async {
  SharedPreferences.setMockInitialValues(initialValues);
  final prefs = await SharedPreferences.getInstance();
  return LogStore(prefs);
}

void main() {
  group('LogStore', () {
    test(
      'load returns an empty log and the default goal when nothing is stored',
      () async {
        final store = await createStore();

        expect(store.load().entries, isEmpty);
        expect(store.loadGoal(), LogStore.defaultGoal);
      },
    );

    test('load returns an empty log for corrupt JSON', () async {
      final store = await createStore(
        initialValues: {LogStore.dailyLogKey: 'not json'},
      );

      expect(store.load().entries, isEmpty);
    });

    test('addPushUps persists counts across store instances', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LogStore(prefs);
      final day = DateTime(2026, 8, 18);

      await store.addPushUps(day, 1);
      await store.addPushUps(day, 10);

      final reloaded = LogStore(prefs);
      expect(reloaded.load().countFor(day), 11);
      expect(reloaded.load().countFor(DateTime(2026, 8, 17)), 0);
    });

    test('resetDay clears only the given day', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LogStore(prefs);
      final today = DateTime(2026, 8, 18);

      await store.addPushUps(today, 24);
      await store.addPushUps(DateTime(2026, 8, 17), 30);
      await store.resetDay(today);

      final reloaded = LogStore(prefs);
      expect(reloaded.load().countFor(today), 0);
      expect(reloaded.load().countFor(DateTime(2026, 8, 17)), 30);
    });

    test('setGoal persists the goal across store instances', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LogStore(prefs);

      await store.setGoal(100);

      expect(LogStore(prefs).loadGoal(), 100);
    });

    test('an existing stored log is loaded unchanged', () async {
      final log = DayLog(entries: {DateTime(2026, 8, 18): 42});
      final store = await createStore(
        initialValues: {LogStore.dailyLogKey: log.encode()},
      );

      expect(store.load().countFor(DateTime(2026, 8, 18)), 42);
    });
  });
}
