/// Greyskull-style double progression for a bodyweight push-up plan.
///
/// A plan is: [sets] working sets in a [minReps]..[maxReps] rep range, with a
/// [currentReps] working target that the user aims to hit on every set.
///
/// After a session, [next] recomputes the working target:
///  - every set hit the top of the range   -> bump target by [repStep]
///  - every set cleared the bottom         -> target stays
///  - any set missed the bottom of range   -> drop target by [repStep]
///
/// The "working sets" are [setReps]. This is pure Dart, no Flutter imports.
class ProgressivePlan {
  const ProgressivePlan({
    this.sets = 3,
    this.minReps = 8,
    this.maxReps = 12,
    this.currentReps = 8,
    this.repStep = 1,
  });

  final int sets;
  final int minReps;
  final int maxReps;
  final int currentReps;
  final int repStep;

  /// Applies double progression after a session with [setReps] (the working
  /// sets, in order). Returns a new [ProgressivePlan] with an updated target.
  ProgressivePlan next(List<int> setReps) {
    if (setReps.isEmpty) return this;
    if (setReps.every((r) => r >= maxReps)) {
      return copyWith(currentReps: currentReps + repStep);
    }
    if (setReps.any((r) => r < minReps)) {
      // Missed the bottom of the range: reset toward the floor (Greyskull
      // resets a full 10% down; keep it simple and step by repStep).
      final dropped = (currentReps - repStep).clamp(minReps, maxReps);
      return copyWith(currentReps: dropped);
    }
    return this; // stayed in range — no change
  }

  ProgressivePlan copyWith({int? currentReps}) => ProgressivePlan(
        sets: sets,
        minReps: minReps,
        maxReps: maxReps,
        currentReps: currentReps ?? this.currentReps,
        repStep: repStep,
      );
}
