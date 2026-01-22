import 'package:flutter/material.dart';
import 'package:opennutritracker/features/exercise/workout_summary_page.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class ManualCaloriesPage extends StatefulWidget {
  const ManualCaloriesPage({super.key});

  @override
  State<ManualCaloriesPage> createState() => _ManualCaloriesPageState();
}

class _ManualCaloriesPageState extends State<ManualCaloriesPage> {
  final TextEditingController _caloriesController = TextEditingController();

  @override
  void dispose() {
    _caloriesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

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
              'Manual Entry',
              style: TextStyle(
                fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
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
                padding: context.responsive.paddingAll(24, min: 18, max: 27),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    context.responsive.heightBox(20, min: 16, max: 23),
                    Text(
                      'Enter calories burned',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(36, min: 27, max: 41),
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        letterSpacing: -1.0,
                      ),
                    ),
                    context.responsive.heightBox(16, min: 12, max: 18),
                    Text(
                      'Enter exactly how many calories you burned during your workout',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                        color: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.color
                            ?.withOpacity(0.7),
                      ),
                    ),
                    context.responsive.heightBox(48, min: 44, max: 52),
                    TextField(
                      controller: _caloriesController,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(48, min: 36, max: 55),
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? Colors.grey[300]
                                  : Color(0xFF3A3D3A),
                        ),
                        suffix: Text(
                          'cals',
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                            fontWeight: FontWeight.w600,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.grey[600]
                                    : Color(0xFFB8C1B5),
                          ),
                        ),
                        filled: true,
                        fillColor:
                            Theme.of(context).brightness == Brightness.light
                                ? Colors.white
                                : Color(0xFF2A2D2A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                          borderSide: BorderSide(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Color(0xFF1C1C1C)
                                    : Color(0xFF69FF89),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                          borderSide: BorderSide(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Color(0xFF1C1C1C)
                                    : Color(0xFF69FF89),
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                          borderSide: BorderSide(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Color(0xFF1C1C1C)
                                    : Color(0xFF69FF89),
                            width: 3,
                          ),
                        ),
                        contentPadding:
                            context.responsive.paddingSymmetric(horizontal: 24, vertical: 28, minH: 20, maxH: 27, minV: 24, maxV: 32),
                      ),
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
                  onPressed: () {
                    final calories =
                        int.tryParse(_caloriesController.text) ?? 0;
                    if (calories > 0) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WorkoutSummaryPage(
                            caloriesBurned: calories,
                            workoutType: 'Manual',
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1C1C1C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(30, min: 28, max: 32)),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: context.responsive.fontSize(18, min: 13, max: 20),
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
