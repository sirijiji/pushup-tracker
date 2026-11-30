import 'package:flutter_test/flutter_test.dart';
import 'package:pushup_tracker/services/log_store.dart';
import 'package:pushup_tracker/services/progression.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LogStore plan persistence', () {
    test(
      'defaults to 3 sets x 8-12, target 8 when nothing is stored',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final store = LogStore(prefs);
        final plan = store.loadPlan();
        expect(plan.sets, 3);
        expect(plan.minReps, 8);
        expect(plan.maxReps, 12);
        expect(plan.currentReps, 8);
      },
    );

    test('round-trips a saved plan through SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LogStore(prefs);
      await store.setPlan(
        const ProgressivePlan(sets: 4, minReps: 5, maxReps: 10, currentReps: 9),
      );
      final plan = store.loadPlan();
      expect(plan.sets, 4);
      expect(plan.minReps, 5);
      expect(plan.maxReps, 10);
      expect(plan.currentReps, 9);
    });

    test('clamps an invalid persisted plan to sane defaults', () async {
      SharedPreferences.setMockInitialValues({
        LogStore.planSetsKey: 0,
        LogStore.planMinKey: 5,
        LogStore.planMaxKey: 3, // max < min
        LogStore.planCurrentKey: 2, // current < min
      });
      final prefs = await SharedPreferences.getInstance();
      final store = LogStore(prefs);
      final plan = store.loadPlan();
      expect(plan.sets, 3); // clamped from 0
      expect(plan.minReps, 5);
      expect(plan.maxReps, 5); // clamped up to min
      expect(plan.currentReps, 5); // clamped up to min
    });
  });
}
