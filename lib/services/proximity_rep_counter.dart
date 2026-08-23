import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:proximity_sensor/proximity_sensor.dart';

import 'rep_counter.dart';

/// Production [RepCounter] backed by the proximity_sensor plugin.
///
/// It feeds each integer reading from [ProximitySensor.events] into a
/// [RepCountLogic] instance and translates a "count this rep" decision into a
/// `1` on the [reps] broadcast stream.
///
/// Android-only in practice: iOS exposes no proximity sensor to third-party
/// apps, and on other platforms the plugin's `events` getter returns a
/// never-firing fake stream. [available] reflects that (and swallows a
/// MissingPluginException into `false`, so a non-plugin host isn't a crash).
class ProximityRepCounter implements RepCounter {
  ProximityRepCounter({RepCountLogic? logic})
      : _logic = logic ?? RepCountLogic();

  final RepCountLogic _logic;

  final _reps = StreamController<int>.broadcast();
  StreamSubscription<int>? _sub;

  @override
  Stream<int> get reps => _reps.stream;

  @override
  Future<bool> get available async {
    if (kIsWeb) return false;
    try {
      return await ProximitySensor.isProximitySensorAvailable();
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> start() async {
    _logic.reset();
    _sub ??= ProximitySensor.events.listen((int value) {
      if (_logic.addReading(value)) _reps.add(1);
    });
  }

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }

  @override
  void dispose() {
    _sub?.cancel();
    _reps.close();
    _sub = null;
  }
}

/// A test double: a manually-driven [RepCounter]. Widget tests push reps via
/// [emitRep] with no sensor, platform channel, or timers involved.
class FakeRepCounter implements RepCounter {
  final _reps = StreamController<int>.broadcast();
  final bool isAvailable;

  FakeRepCounter({this.isAvailable = true}) {
    _reps.onListen = () {};
  }

  @override
  Stream<int> get reps => _reps.stream;

  @override
  Future<bool> get available async => isAvailable;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  void dispose() {
    _reps.close();
  }

  /// Emit one completed rep (push a `1` onto the stream).
  void emitRep() => _reps.add(1);
}
