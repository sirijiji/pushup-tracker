import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/day_log.dart';
import '../models/workout_session.dart';
import '../services/log_store.dart';
import '../services/progression.dart';
import '../services/proximity_rep_counter.dart';
import 'counter_screen.dart';

/// The single screen of the app: today's counter, quick-add buttons, the
/// editable daily goal, and the last 7 days.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});

  final LogStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DayLog _log;
  late int _goal;
  late ProgressivePlan _plan;
  late final TextEditingController _goalController;

  DateTime get _todayKey => DayLog.dateKey(DateTime.now());

  @override
  void initState() {
    super.initState();
    _log = widget.store.load();
    _goal = widget.store.loadGoal();
    _plan = widget.store.loadPlan();
    _goalController = TextEditingController(text: '$_goal');
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  void _addPushUps(int delta) {
    setState(() => _log.add(_todayKey, delta));
    widget.store.addPushUps(_todayKey, delta);
  }

  Future<void> _startWorkout() async {
    final counter = ProximityRepCounter();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CounterScreen(
          counter: counter,
          initialPlan: _plan,
          onSessionComplete: (session, newPlan) {
            _applySession(session, newPlan);
          },
        ),
      ),
    );
  }

  void _applySession(WorkoutSession session, ProgressivePlan newPlan) {
    final count = session.totalReps;
    if (count > 0) {
      setState(() => _log.add(_todayKey, count));
      widget.store.addPushUps(_todayKey, count);
    }
    setState(() => _plan = newPlan);
    widget.store.setPlan(newPlan);
  }

  Future<void> _resetToday() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset today?'),
        content: const Text("This clears today's push-up count."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _log.reset(_todayKey));
      widget.store.resetDay(_todayKey);
    }
  }

  Future<void> _editGoal() async {
    _goalController.text = '$_goal';
    final goal = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Today's goal"),
        content: TextField(
          controller: _goalController,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Push-ups per day'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              int.tryParse(_goalController.text.trim()),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (goal != null && goal > 0) {
      setState(() => _goal = goal);
      widget.store.setGoal(goal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final todayCount = _log.countFor(_todayKey);
    final goalReached = _goal > 0 && todayCount >= _goal;
    return Scaffold(
      appBar: AppBar(title: const Text('Push-up Tracker')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Today',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '$todayCount',
                key: const Key('todayCount'),
                textAlign: TextAlign.center,
                style: theme.textTheme.displayLarge,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _startWorkout,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.sensors),
                  label: const Text('Start workout'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _addPushUps(1),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('+1 push-up'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => _addPushUps(10),
                      child: const Text('+10'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Center(
                child: TextButton(
                  onPressed: _resetToday,
                  child: const Text('Reset today'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text("Today's goal", style: theme.textTheme.titleSmall),
                  const Spacer(),
                  Text('$todayCount / $_goal'),
                  IconButton(
                    onPressed: _editGoal,
                    icon: const Icon(Icons.edit),
                    tooltip: 'Edit goal',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: _goal > 0 ? (todayCount / _goal).clamp(0.0, 1.0) : 0,
              ),
              if (goalReached) ...[
                const SizedBox(height: 8),
                Text(
                  'Goal reached! 💪',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Progression: ${_plan.currentReps} reps x ${_plan.sets} sets '
                '(${_plan.minReps}-${_plan.maxReps})',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Text('Last 7 days', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Expanded(child: _buildLast7Days(theme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLast7Days(ThemeData theme) {
    final todayKey = _todayKey;
    final days = List.generate(
      7,
      (index) => DayLog.dateKey(todayKey.subtract(Duration(days: index))),
    );
    return ListView.builder(
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final isToday = day == todayKey;
        return ListTile(
          dense: true,
          selected: isToday,
          title: Text(DateFormat('E d').format(day)),
          trailing: Text('${_log.countFor(day)}'),
        );
      },
    );
  }
}
