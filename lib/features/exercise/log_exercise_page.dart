import 'package:flutter/material.dart';
import 'package:opennutritracker/features/exercise/run_workout_page.dart';
import 'package:opennutritracker/features/exercise/weight_lifting_page.dart';
import 'package:opennutritracker/features/exercise/describe_workout_page.dart';
import 'package:opennutritracker/features/exercise/manual_calories_page.dart';

class LogExercisePage extends StatelessWidget {
  const LogExercisePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? Color(0xFFFFF9F0)
          : Theme.of(context).scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(100),
        child: AppBar(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? Color(0xFFFFF9F0)
              : Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          toolbarHeight: 100,
          leading: Padding(
            padding: const EdgeInsets.only(top: 0, left: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Color(0xFFF0F0F0)
                    : Color(0xFF3A3D3A),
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
          title: Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Text(
              'Exercise',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
          centerTitle: true,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Text(
                'Log Exercise',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  letterSpacing: -1.0,
                ),
              ),
              SizedBox(height: 32),
              _buildExerciseOption(
                context,
                Icons.directions_run,
                'Run',
                'Running, jogging, sprinting, etc.',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RunWorkoutPage(),
                    ),
                  );
                },
              ),
              SizedBox(height: 16),
              _buildExerciseOption(
                context,
                Icons.fitness_center,
                'Weight lifting',
                'Machines, free weights, etc.',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const WeightLiftingPage(),
                    ),
                  );
                },
              ),
              SizedBox(height: 16),
              _buildExerciseOption(
                context,
                Icons.edit,
                'Describe',
                'Write your workout in text',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DescribeWorkoutPage(),
                    ),
                  );
                },
              ),
              SizedBox(height: 16),
              _buildExerciseOption(
                context,
                Icons.local_fire_department,
                'Manual',
                'Enter exactly how many calories you burned',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManualCaloriesPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseOption(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Color(0xFFF5F5F5)
                    : Color(0xFF3A3D3A),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                size: 28,
                color: Theme.of(context).brightness == Brightness.light
                    ? Color(0xFF1C1C1C)
                    : Color(0xFFE2E3DD),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
