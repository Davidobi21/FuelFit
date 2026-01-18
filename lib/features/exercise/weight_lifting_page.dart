import 'package:flutter/material.dart';
import 'package:opennutritracker/features/exercise/workout_summary_page.dart';

class WeightLiftingPage extends StatefulWidget {
  const WeightLiftingPage({super.key});

  @override
  State<WeightLiftingPage> createState() => _WeightLiftingPageState();
}

class _WeightLiftingPageState extends State<WeightLiftingPage> {
  int _selectedIntensity = 0; // 0=High, 1=Medium, 2=Low
  int _selectedDuration = 0; // 0=15, 1=30, 2=60, 3=90
  final TextEditingController _durationController =
      TextEditingController(text: '15');

  @override
  void initState() {
    super.initState();
    _durationController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  int _calculateCalories() {
    final duration = int.tryParse(_durationController.text) ?? 15;
    // Simple calorie calculation based on intensity and duration
    final caloriesPerMinute = [8.0, 6.0, 3.0]; // High, Medium, Low
    return (duration * caloriesPerMinute[_selectedIntensity]).round();
  }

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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.fitness_center, size: 24),
                SizedBox(width: 8),
                Text(
                  'Weight lifting',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
          centerTitle: true,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(Icons.wb_sunny_outlined, size: 28),
                        SizedBox(width: 12),
                        Text(
                          'Set intensity',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32),
                    _buildIntensityCard(
                      'High',
                      'Training to failure, breathing heavily',
                      0,
                    ),
                    SizedBox(height: 12),
                    _buildIntensityCard(
                      'Medium',
                      'Breaking a sweat, many reps',
                      1,
                    ),
                    SizedBox(height: 12),
                    _buildIntensityCard(
                      'Low',
                      'Not breaking a sweat, giving little effort',
                      2,
                    ),
                    SizedBox(height: 40),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 28),
                        SizedBox(width: 12),
                        Text(
                          'Duration',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Row(
                      children: [
                        _buildDurationChip('15 mins', 0),
                        SizedBox(width: 12),
                        _buildDurationChip('30 mins', 1),
                        SizedBox(width: 12),
                        _buildDurationChip('60 mins', 2),
                        SizedBox(width: 12),
                        _buildDurationChip('90 mins', 3),
                      ],
                    ),
                    SizedBox(height: 24),
                    TextField(
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor:
                            Theme.of(context).brightness == Brightness.light
                                ? Colors.white
                                : Color(0xFF2A2D2A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.black
                                    : Color(0xFF69FF89),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.black
                                    : Color(0xFF69FF89),
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.black
                                    : Color(0xFF69FF89),
                            width: 2,
                          ),
                        ),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkoutSummaryPage(
                          caloriesBurned: _calculateCalories(),
                          workoutType: 'Weight lifting',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1C1C1C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 18,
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

  Widget _buildIntensityCard(String title, String subtitle, int index) {
    final isSelected = _selectedIntensity == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final borderColor = isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C);
    final textColor = isDark ? Color(0xFFE2E3DD) : Color(0xFF1C1C1C);
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;
    final checkBgColor = isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C);
    final checkIconColor = isDark ? Color(0xFF1A1C19) : Colors.white;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIntensity = index;
        });
      },
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? borderColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: checkBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, color: checkIconColor, size: 16),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationChip(String label, int index) {
    final isSelected = _selectedDuration == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isSelected
        ? (isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C))
        : (isDark ? Color(0xFF2A2D2A) : Colors.white);
    final borderColor = isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C);
    final textColor = isSelected
        ? (isDark ? Color(0xFF1A1C19) : Colors.white)
        : (isDark ? Color(0xFFE2E3DD) : Color(0xFF1C1C1C));

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedDuration = index;
            final durations = ['15', '30', '60', '90'];
            _durationController.text = durations[index];
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: borderColor,
              width: 2,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
