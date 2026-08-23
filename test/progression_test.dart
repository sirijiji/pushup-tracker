import 'package:flutter_test/flutter_test.dart';
import 'package:pushup_tracker/services/progression.dart';
import 'package:pushup_tracker/models/workout_session.dart';

void main() {
  group('ProgressivePlan', () {
    test('stays unchanged when sets land inside the range', () {
      final plan = ProgressivePlan(minReps: 8, maxReps: 12, currentReps: 10);
      final next = plan.next([10, 11, 9]);
      expect(next.currentReps, 10);
    });

    test('bumps the target when every set hits the top of the range', () {
      final plan = ProgressivePlan(minReps: 8, maxReps: 12, currentReps: 12);
      final next = plan.next([12, 12, 12]);
      expect(next.currentReps, 13);
    });

    test('drops the target when any set misses the bottom', () {
      final plan = ProgressivePlan(minReps: 8, maxReps: 12, currentReps: 10);
      final next = plan.next([10, 7, 9]);
      expect(next.currentReps, 9);
    });

    test('clamps the dropped target to the floor', () {
      final plan = ProgressivePlan(minReps: 8, maxReps: 12, currentReps: 8);
      final next = plan.next([8, 5, 6]);
      expect(next.currentReps, 8); // cannot go below minReps
    });

    test('no-op on an empty set list', () {
      final plan = ProgressivePlan(minReps: 8, maxReps: 12, currentReps: 10);
      expect(plan.next([]).currentReps, 10);
    });

    test('is immutable: next() returns a new plan', () {
      final plan = ProgressivePlan(minReps: 8, maxReps: 12, currentReps: 12);
      final next = plan.next([12, 12, 12]);
      expect(identical(plan, next), isFalse);
      expect(plan.currentReps, 12); // original unchanged
    });
  });

  group('WorkoutSession', () {
    test('sums totalReps and groups working sets', () {
      final s = WorkoutSession(day: DateTime(2026, 1, 1), setReps: [10, 9, 8]);
      expect(s.totalReps, 27);
      expect(s.workingSets, [10, 9, 8]);
    });

    test('round-trips through JSON', () {
      final s = WorkoutSession(day: DateTime(2026, 1, 1), setReps: [12, 11]);
      final back = WorkoutSession.fromJson(s.toJson());
      expect(back.day, DateTime(2026, 1, 1));
      expect(back.setReps, [12, 11]);
    });
  });
}
