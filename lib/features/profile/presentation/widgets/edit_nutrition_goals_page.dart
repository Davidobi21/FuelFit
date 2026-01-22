import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class EditNutritionGoalsPage extends StatefulWidget {
  const EditNutritionGoalsPage({super.key});

  @override
  State<EditNutritionGoalsPage> createState() => _EditNutritionGoalsPageState();
}

class _EditNutritionGoalsPageState extends State<EditNutritionGoalsPage> {
  final _calorieController = TextEditingController(text: '1569');
  final _proteinController = TextEditingController(text: '108');
  final _carbController = TextEditingController(text: '185');
  final _fatController = TextEditingController(text: '43');
  final _fiberController = TextEditingController(text: '38');
  final _sugarController = TextEditingController(text: '58');
  final _sodiumController = TextEditingController(text: '2300');

  bool _showMicronutrients = false;

  @override
  void dispose() {
    _calorieController.dispose();
    _proteinController.dispose();
    _carbController.dispose();
    _fatController.dispose();
    _fiberController.dispose();
    _sugarController.dispose();
    _sodiumController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFFFF9F0);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120),
        child: AppBar(
          backgroundColor: bgColor,
          elevation: 0,
          toolbarHeight: 120,
          leading: Padding(
            padding: const EdgeInsets.only(top: 0, left: 8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF3A3D3A) : Color(0xFFF0F0F0),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: textColor),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          title: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Text(
              'Edit nutrition goals',
              style: TextStyle(
                fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
          centerTitle: true,
        ),
      ),
      body: ListView(
        padding: context.responsive.paddingAll(16, min: 12, max: 18),
        children: [
          context.responsive.heightBox(32, min: 28, max: 36),
          _buildGoalField(
            icon: '🔥',
            label: 'Calorie goal',
            controller: _calorieController,
            color: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
            cardColor: cardColor,
            textColor: textColor,
            isDark: isDark,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildGoalField(
            icon: '🍖',
            label: 'Protein goal',
            controller: _proteinController,
            color: Color(0xFFE57373),
            cardColor: cardColor,
            textColor: textColor,
            isDark: isDark,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildGoalField(
            icon: '🌾',
            label: 'Carb goal',
            controller: _carbController,
            color: Color(0xFFD4A373),
            cardColor: cardColor,
            textColor: textColor,
            isDark: isDark,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildGoalField(
            icon: '💧',
            label: 'Fat goal',
            controller: _fatController,
            color: Color(0xFF64B5F6),
            cardColor: cardColor,
            textColor: textColor,
            isDark: isDark,
          ),
          context.responsive.heightBox(24, min: 20, max: 27),
          TextButton(
            onPressed: () {
              setState(() {
                _showMicronutrients = !_showMicronutrients;
              });
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _showMicronutrients
                      ? 'Hide micronutrients'
                      : 'View micronutrients',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  _showMicronutrients
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                  size: 20,
                ),
              ],
            ),
          ),
          if (_showMicronutrients) ...[
            context.responsive.heightBox(16, min: 12, max: 18),
            _buildGoalField(
              icon: '🍇',
              label: 'Fiber goal',
              controller: _fiberController,
              color: Color(0xFF9C7FBD),
              cardColor: cardColor,
              textColor: textColor,
              isDark: isDark,
            ),
            context.responsive.heightBox(16, min: 12, max: 18),
            _buildGoalField(
              icon: '🍬',
              label: 'Sugar goal',
              controller: _sugarController,
              color: Color(0xFFFF88A8),
              cardColor: cardColor,
              textColor: textColor,
              isDark: isDark,
            ),
            context.responsive.heightBox(16, min: 12, max: 18),
            _buildGoalField(
              icon: '🧂',
              label: 'Sodium goal',
              controller: _sodiumController,
              color: Color(0xFFD4A373),
              cardColor: cardColor,
              textColor: textColor,
              isDark: isDark,
            ),
          ],
          context.responsive.heightBox(80, min: 76, max: 84),
        ],
      ),
      floatingActionButton: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            backgroundColor: cardColor,
            foregroundColor: textColor,
            padding: EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.responsive.radius(32, min: 30, max: 34)),
            ),
            side: BorderSide(
              color: isDark ? Color(0xFF3A3D3A) : Colors.grey[300]!,
              width: 1,
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star_outline, size: 22, color: textColor),
              SizedBox(width: 10),
              Text(
                'Auto Generate Goals',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(17, min: 12, max: 19),
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildGoalField({
    required String icon,
    required String label,
    required TextEditingController controller,
    required Color color,
    required Color cardColor,
    required Color textColor,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: cardColor,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 4),
          ),
          child: Center(
            child: Text(
              icon,
              style: TextStyle(fontSize: context.responsive.fontSize(24, min: 18, max: 27)),
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: context.responsive.paddingAll(20, min: 15, max: 23),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                  ),
                ),
                context.responsive.heightBox(4, min: 3, max: 4),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
