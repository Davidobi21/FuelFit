import 'package:flutter/material.dart';
import 'package:health/health.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/services/health_data_service.dart';
import 'package:opennutritracker/features/daily_tracking/data/daily_tracking_data_source.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class WorkoutSummaryPage extends StatefulWidget {
  final int caloriesBurned;
  final String workoutType;
  final String? intensity;
  final int? durationMinutes;

  const WorkoutSummaryPage({
    super.key,
    required this.caloriesBurned,
    required this.workoutType,
    this.intensity,
    this.durationMinutes,
  });

  @override
  State<WorkoutSummaryPage> createState() => _WorkoutSummaryPageState();
}

class _WorkoutSummaryPageState extends State<WorkoutSummaryPage> {
  late int _caloriesBurned;
  final TextEditingController _caloriesController = TextEditingController();
  final _dailyTrackingDataSource = locator<DailyTrackingDataSource>();
  final _healthService = locator<HealthDataService>();
  bool _isLogging = false;

  @override
  void initState() {
    super.initState();
    _caloriesBurned = widget.caloriesBurned;
    _caloriesController.text = _caloriesBurned.toString();
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    super.dispose();
  }

  Future<void> _logWorkout() async {
    setState(() {
      _isLogging = true;
    });

    try {
      // Log to Supabase
      await _dailyTrackingDataSource.logWorkout(
        itemName: widget.workoutType,
        calories: _caloriesBurned,
        intensity: widget.intensity ?? 'Medium',
        durationMinutes: widget.durationMinutes ?? 30,
      );

      // Write to Health Connect / Apple Health
      final activityType = widget.workoutType.toLowerCase().contains('run')
          ? HealthWorkoutActivityType.RUNNING
          : HealthWorkoutActivityType.WALKING;

      final now = DateTime.now();
      final duration = Duration(minutes: widget.durationMinutes ?? 30);
      final start = now.subtract(duration);

      await _healthService.writeWorkout(
        activityType: activityType,
        start: start,
        end: now,
        calories: _caloriesBurned,
      );

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.workoutType} logged successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Navigate back to home and close all exercise screens
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error logging workout: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        setState(() {
          _isLogging = false;
        });
      }
    }
  }

  void _editCalories() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              context.responsive.radius(20, min: 18, max: 22)),
        ),
        title: Text(
          'Edit Calories',
          style: TextStyle(
            fontSize: context.responsive.fontSize(20, min: 15, max: 23),
            fontWeight: FontWeight.w700,
            color: Color(0xFF1C1C1C),
          ),
        ),
        content: TextField(
          controller: _caloriesController,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: TextStyle(
            fontSize: context.responsive.fontSize(24, min: 18, max: 27),
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            suffix: Text(
              'cals',
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                color: Colors.grey[600],
              ),
            ),
            filled: true,
            fillColor: Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(12, min: 10, max: 13)),
              borderSide: BorderSide(color: Color(0xFF1C1C1C), width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(12, min: 10, max: 13)),
              borderSide: BorderSide(color: Color(0xFF1C1C1C), width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(12, min: 10, max: 13)),
              borderSide: BorderSide(color: Color(0xFF1C1C1C), width: 2),
            ),
            contentPadding: context.responsive.paddingSymmetric(
                horizontal: 16,
                vertical: 16,
                minH: 12,
                maxH: 18,
                minV: 12,
                maxV: 18),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _caloriesBurned =
                    int.tryParse(_caloriesController.text) ?? _caloriesBurned;
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1C1C1C),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                    context.responsive.radius(12, min: 10, max: 13)),
              ),
              padding: context.responsive.paddingSymmetric(
                  horizontal: 24,
                  vertical: 12,
                  minH: 20,
                  maxH: 27,
                  minV: 9,
                  maxV: 13),
            ),
            child: Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? Color(0xFFFFF9F0)
          : Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? Color(0xFFFFF9F0)
            : Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? Color(0xFFF0F0F0)
                  : Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          'Burned Calories',
          style: TextStyle(
            fontSize: context.responsive.fontSize(18, min: 13, max: 20),
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Circular progress indicator
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(
                        children: [
                          // Background circle
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey[200],
                            ),
                          ),
                          // Progress circle
                          CircularProgressIndicator(
                            value: 0.75,
                            strokeWidth: 12,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF1C1C1C),
                            ),
                          ),
                          // Center flame icon
                          Center(
                            child: Icon(
                              Icons.local_fire_department,
                              size: 64,
                              color: Color(0xFF1C1C1C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    context.responsive.heightBox(48, min: 44, max: 52),
                    Text(
                      'Your workout burned',
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(28, min: 21, max: 32),
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    context.responsive.heightBox(16, min: 12, max: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$_caloriesBurned Cals',
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(48, min: 36, max: 55),
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        SizedBox(width: 12),
                        GestureDetector(
                          onTap: _editCalories,
                          child: Icon(
                            Icons.edit,
                            size: 32,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: context.responsive.paddingAll(24, min: 18, max: 27),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _isLogging ? null : _logWorkout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1C1C1C),
                    disabledBackgroundColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          context.responsive.radius(30, min: 28, max: 32)),
                    ),
                  ),
                  child: _isLogging
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Log',
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(18, min: 13, max: 20),
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
