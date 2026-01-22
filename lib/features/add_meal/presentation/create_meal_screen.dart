import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class CreateMealScreen extends StatefulWidget {
  const CreateMealScreen({super.key});

  @override
  State<CreateMealScreen> createState() => _CreateMealScreenState();
}

class _CreateMealScreenState extends State<CreateMealScreen> {
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController(text: '0');
  final _proteinController = TextEditingController(text: '0');
  final _carbsController = TextEditingController(text: '0');
  final _fatsController = TextEditingController(text: '0');

  final _nameFocusNode = FocusNode();
  final _caloriesFocusNode = FocusNode();
  final _proteinFocusNode = FocusNode();
  final _carbsFocusNode = FocusNode();
  final _fatsFocusNode = FocusNode();

  final List<Map<String, dynamic>> _mealItems = [];

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    _nameFocusNode.dispose();
    _caloriesFocusNode.dispose();
    _proteinFocusNode.dispose();
    _carbsFocusNode.dispose();
    _fatsFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFFFF9F0);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120),
        child: AppBar(
          toolbarHeight: 120,
          backgroundColor: bgColor,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(top: 8, left: 8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: textColor,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          title: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Text(
              'Create Meal',
              style: TextStyle(
                fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
          centerTitle: true,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                context.responsive.heightBox(40, min: 36, max: 44),
                // Tap to Name card - inline editable
                Container(
                  width: double.infinity,
                  padding: context.responsive.paddingAll(24, min: 18, max: 27),
                  decoration: BoxDecoration(
                    color: isDark ? Color(0xFF2A2D2A) : Colors.white,
                    borderRadius: BorderRadius.circular(context.responsive.radius(20, min: 18, max: 22)),
                    border: Border.all(
                      color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          focusNode: _nameFocusNode,
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(28, min: 21, max: 32),
                            fontWeight: FontWeight.w900,
                            color: textColor,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Tap to Name',
                            hintStyle: TextStyle(
                              fontSize: context.responsive.fontSize(28, min: 21, max: 32),
                              fontWeight: FontWeight.w900,
                              color:
                                  isDark ? Color(0xFF3A3D3A) : Colors.grey[300],
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.edit_outlined,
                        color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                      ),
                    ],
                  ),
                ),
                context.responsive.heightBox(24, min: 20, max: 27),
                // Nutrition summary card - inline editable
                Container(
                  width: double.infinity,
                  padding: context.responsive.paddingAll(20, min: 15, max: 23),
                  decoration: BoxDecoration(
                    color: isDark ? Color(0xFF2A2D2A) : Colors.white,
                    borderRadius: BorderRadius.circular(context.responsive.radius(20, min: 18, max: 22)),
                    border: Border.all(
                      color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Calories - inline editable
                      Row(
                        children: [
                          Text(
                            '🔥',
                            style: TextStyle(fontSize: context.responsive.fontSize(24, min: 18, max: 27)),
                          ),
                          SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Calories',
                                style: TextStyle(
                                  fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                                  color: isDark
                                      ? Color(0xFFB8C1B5)
                                      : Colors.grey[600],
                                ),
                              ),
                              SizedBox(
                                width: 100,
                                child: TextField(
                                  controller: _caloriesController,
                                  focusNode: _caloriesFocusNode,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: TextStyle(
                                    fontSize: context.responsive.fontSize(32, min: 24, max: 36),
                                    fontWeight: FontWeight.w900,
                                    color: textColor,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      context.responsive.heightBox(16, min: 12, max: 18),
                      // Macros row - inline editable
                      Row(
                        children: [
                          Expanded(
                            child: _buildEditableMacroCard(
                              '🍗',
                              'Protein',
                              _proteinController,
                              _proteinFocusNode,
                              textColor,
                              isDark,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _buildEditableMacroCard(
                              '🌾',
                              'Carbs',
                              _carbsController,
                              _carbsFocusNode,
                              textColor,
                              isDark,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _buildEditableMacroCard(
                              '🥑',
                              'Fats',
                              _fatsController,
                              _fatsFocusNode,
                              textColor,
                              isDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                context.responsive.heightBox(32, min: 28, max: 36),
                // Meal Items section
                Center(
                  child: Column(
                    children: [
                      Text(
                        '🍽️',
                        style: TextStyle(fontSize: context.responsive.fontSize(48, min: 36, max: 55)),
                      ),
                      context.responsive.heightBox(16, min: 12, max: 18),
                      Text(
                        'Meal Items',
                        style: TextStyle(
                          fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                context.responsive.heightBox(24, min: 20, max: 27),
                // Add items button
                GestureDetector(
                  onTap: () {
                    // TODO: Navigate to food selection
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Add items functionality coming soon!')),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xFF2A2D2A) : Colors.white,
                      borderRadius: BorderRadius.circular(context.responsive.radius(20, min: 18, max: 22)),
                      border: Border.all(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add,
                          color: textColor,
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Add items to this meal',
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                context.responsive.heightBox(100, min: 96, max: 104),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        decoration: BoxDecoration(
          color: bgColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              // TODO: Save meal
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Save meal functionality coming soon!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? Color(0xFFB8C1B5) : Color(0xFFD3D3D3),
              foregroundColor: isDark ? Color(0xFF1C1C1C) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
              ),
              elevation: 0,
            ),
            child: Text(
              'Create Meal',
              style: TextStyle(
                fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditableMacroCard(
      String emoji,
      String label,
      TextEditingController controller,
      FocusNode focusNode,
      Color textColor,
      bool isDark) {
    return Container(
      padding: context.responsive.paddingAll(12, min: 9, max: 13),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[50],
        borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13)),
      ),
      child: Column(
        children: [
          Text(emoji, style: TextStyle(fontSize: context.responsive.fontSize(20, min: 15, max: 23))),
          context.responsive.heightBox(4, min: 3, max: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: context.responsive.fontSize(12, min: 9, max: 13),
              color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
            ),
          ),
          SizedBox(
            width: 60,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                suffix: Text(
                  'g',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
