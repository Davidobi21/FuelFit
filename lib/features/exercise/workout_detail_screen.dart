import 'package:flutter/material.dart';
import 'package:opennutritracker/core/services/health_data_service.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:health/health.dart';

class WorkoutDetailScreen extends StatefulWidget {
  const WorkoutDetailScreen({super.key});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  final HealthDataService _healthService = locator<HealthDataService>();
  List<HealthDataPoint> _workouts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 7)); // Last 7 days
    final workouts = await _healthService.getWorkouts(start, now);
    setState(() {
      _workouts = workouts;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Details'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _workouts.isEmpty
              ? const Center(child: Text('No workouts found'))
              : ListView.builder(
                  itemCount: _workouts.length,
                  itemBuilder: (context, index) {
                    final workout = _workouts[index];
                    return ListTile(
                      title: Text(_getWorkoutType(workout)),
                      subtitle: Text('${workout.dateFrom} - ${workout.dateTo}'),
                      trailing: Text('${_getDuration(workout)} min'),
                    );
                  },
                ),
    );
  }

  String _getWorkoutType(HealthDataPoint workout) {
    if (workout.value is WorkoutHealthValue) {
      final type = (workout.value as WorkoutHealthValue).workoutActivityType;
      return type.toString().split('.').last;
    }
    return 'Unknown';
  }

  String _getDuration(HealthDataPoint workout) {
    final duration = workout.dateTo.difference(workout.dateFrom);
    return duration.inMinutes.toString();
  }
}
