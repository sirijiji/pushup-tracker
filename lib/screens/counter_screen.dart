import 'dart:async';

import 'package:flutter/material.dart';

import '../models/workout_session.dart';
import '../services/progression.dart';
import '../services/rep_counter.dart';

/// The workout screen. Drives a [RepCounter] (proximity sensor by default) and
/// shows a live rep total while the user does push-ups with the phone flat on
/// the floor. On "Done", it converts the session into a [WorkoutSession], saves
/// the total to the day's log, and feeds the set reps into the [ProgressivePlan].
class CounterScreen extends StatefulWidget {
  const CounterScreen({
    super.key,
    required this.counter,
    required this.initialPlan,
    required this.onSessionComplete,
  });

  final RepCounter counter;
  final ProgressivePlan initialPlan;

  /// Called with the completed session and the updated plan when the user taps
  /// Done. The parent persists both.
  final void Function(WorkoutSession session, ProgressivePlan newPlan)
      onSessionComplete;

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  late final ProgressivePlan _plan = widget.initialPlan;
  StreamSubscription<int>? _sub;
  bool _running = false;
  bool _sensorReady = false;
  int _total = 0;
  int _setReps = 0;
  final List<int> _setHistory = [];

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final available = await widget.counter.available;
    if (!mounted) return;
    setState(() => _sensorReady = available);
    if (!available) return;
    _sub = widget.counter.reps.listen((_) => _onRep());
    await widget.counter.start();
    if (!mounted) return;
    setState(() => _running = true);
  }

  void _onRep() {
    setState(() {
      _total += 1;
      _setReps += 1;
    });
  }

  void _endSet() {
    if (_setReps <= 0) return;
    setState(() {
      _setHistory.add(_setReps);
      _setReps = 0;
    });
  }

  void _undoLast() {
    if (_total <= 0) return;
    setState(() {
      _total -= 1;
      _setReps = _setReps > 0 ? _setReps - 1 : 0;
    });
  }

  Future<void> _finish() async {
    await widget.counter.stop();
    _sub?.cancel();
    final reps = _setReps > 0 ? [..._setHistory, _setReps] : _setHistory;
    final session = WorkoutSession(day: DateTime.now(), setReps: reps);
    final newPlan = _plan.next(reps);
    widget.onSessionComplete(session, newPlan);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _sub?.cancel();
    widget.counter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Workout')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Place the phone flat, screen up. Do reps over the sensor.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              if (!_sensorReady)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Proximity sensor unavailable — use the buttons to log reps.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                '$_total',
                key: const Key('repTotal'),
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 96,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'reps  ·  set: $_setReps',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (var i = 0; i < _setHistory.length; i++)
                    Chip(label: Text('${i + 1}: ${_setHistory[i]}')),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: _running || _setReps > 0 ? _endSet : null,
                      child: const Text('End set'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _undoLast,
                      child: const Text('-1'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _finish,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Done'),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Target: ${_plan.currentReps} reps x ${_plan.sets} sets '
                '(${_plan.minReps}-${_plan.maxReps})',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

