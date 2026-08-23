import 'dart:async';

/// Pure, unit-testable rep-counting logic for the proximity sensor.
///
/// The phone lies flat on the floor, screen facing up. The front proximity
/// sensor reports an integer distance: `0` (or any value <= [nearThreshold])
/// when an object — your nose/chest — is in front of it, and a higher value
/// when it is clear. A push-up is the completion of the upward push, i.e. the
/// near -> far edge (you left the bottom and pushed back up).
///
/// This class only decides, from a raw reading, whether a rep was just
/// completed. It does not touch the sensor or the platform channels, so it is
/// trivially testable: feed it [addReading] values with an injected [clock]
/// and assert the returned bools.
class RepCountLogic {
  RepCountLogic({
    this.nearThreshold = 1,
    this.minGap = const Duration(milliseconds: 350),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Readings at or below this are "near" (object in front of the sensor).
  final int nearThreshold;

  /// Minimum time between two counted reps. Filters sensor flutter at the
  /// bottom of the rep (fast near/far/far blips) without swallowing a genuine
  /// rep — a real push-up takes well over a second.
  final Duration minGap;

  final DateTime Function() _clock;

  bool? _wasNear; // null until the first reading arms the state machine
  DateTime? _lastRep;

  /// Feed one raw proximity reading. Returns true exactly when a rep should be
  /// counted (a near -> far transition after at least [minGap]).
  bool addReading(int value) {
    final near = value <= nearThreshold;
    final now = _clock();
    var rep = false;
    if (_wasNear != null && _wasNear! && !near) {
      if (_lastRep == null || now.difference(_lastRep!) >= minGap) {
        _lastRep = now;
        rep = true;
      }
    }
    _wasNear = near;
    return rep;
  }

  /// Resets internal state (e.g. when a new workout starts).
  void reset() {
    _wasNear = null;
    _lastRep = null;
  }
}

/// The interface the counter screen depends on, so tests can inject a fake.
abstract class RepCounter {
  /// Emits `1` for every completed rep.
  Stream<int> get reps;

  /// Whether the underlying sensor is present and usable on this device.
  Future<bool> get available;

  /// Begin feeding sensor readings.
  Future<void> start();

  /// Stop feeding sensor readings.
  Future<void> stop();

  /// Release the stream.
  void dispose();
}
