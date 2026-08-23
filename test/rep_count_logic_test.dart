import 'package:flutter_test/flutter_test.dart';
import 'package:pushup_tracker/services/rep_counter.dart';

void main() {
  group('RepCountLogic', () {
    test('counts one rep per near->far edge', () {
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      final logic = RepCountLogic(clock: () => now);

      // far (user up) -> near (nose touches screen) -> far (pushed back up)
      expect(logic.addReading(5), isFalse); // far
      expect(logic.addReading(0), isFalse); // near (down) — no rep yet
      expect(logic.addReading(5), isTrue); // far (up) — rep complete
    });

    test('does not count a rep until it has seen a near', () {
      final logic = RepCountLogic(clock: () => DateTime(2026, 1, 1));
      // First reading far with no prior state: must NOT count (no bottom seen).
      expect(logic.addReading(5), isFalse);
      // A later far edge without an intervening near: must NOT count.
      expect(logic.addReading(5), isFalse);
    });

    test('ignores sensor flutter at the bottom (debounce)', () {
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      final logic = RepCountLogic(clock: () => now);

      logic.addReading(5); // far
      logic.addReading(0); // near
      // A fast near/far blip from sensor jitter — same "clock instant".
      expect(logic.addReading(5), isTrue); // this one counts (enters far)
      now = now.add(const Duration(milliseconds: 50)); // still within minGap
      expect(logic.addReading(0), isFalse); // near again
      expect(logic.addReading(5), isFalse); // too soon — swallowed by debounce
    });

    test('counts again after the minGap elapses', () {
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      final logic = RepCountLogic(clock: () => now);

      logic.addReading(5); // far
      logic.addReading(0); // near
      expect(logic.addReading(5), isTrue); // rep 1
      now = now.add(const Duration(milliseconds: 400)); // >= minGap (350ms)
      expect(logic.addReading(0), isFalse); // near (down)
      expect(logic.addReading(5), isTrue); // rep 2
    });

    test('treats a threshold-as-near reading correctly', () {
      final logic = RepCountLogic(
        nearThreshold: 1,
        clock: () => DateTime(2026, 1, 1),
      );
      logic.addReading(2); // far (2 > 1)
      expect(logic.addReading(1), isFalse); // near (1 <= threshold)
      expect(logic.addReading(2), isTrue); // far -> rep
    });

    test('reset clears state so a fresh session starts clean', () {
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      final logic = RepCountLogic(clock: () => now);
      logic.addReading(5);
      logic.addReading(0);
      expect(logic.addReading(5), isTrue);

      logic.reset();
      // After reset, a far-first reading must not count (no prior near).
      expect(logic.addReading(5), isFalse);
    });
  });
}
