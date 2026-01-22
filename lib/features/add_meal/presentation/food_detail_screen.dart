import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/nigerian_foods/domain/entity/nigerian_food_entity.dart';
import 'package:opennutritracker/features/daily_tracking/data/daily_tracking_data_source.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class FoodDetailScreen extends StatefulWidget {
  const FoodDetailScreen({super.key});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  late NigerianFoodEntity _food;
  late DateTime _day;
  late AddMealType _mealType;

  FoodPortion? _selectedPortion;
  int _servings = 1;
  bool _isExpanded = false;
  bool _isBookmarked = false;
  bool _isLogging = false;

  final _dailyTrackingDataSource = locator<DailyTrackingDataSource>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as FoodDetailScreenArguments;
    _food = args.food;
    _day = args.day;
    _mealType = args.mealType;

    // Set default portion to first available portion
    if (_food.portions.isNotEmpty && _selectedPortion == null) {
      _selectedPortion = _food.portions.first;
    }

    // Debug: Print food data
    print('=== FOOD DETAIL DEBUG ===');
    print('Food name: ${_food.name}');
    print('Calories: ${_food.calories}');
    print('Protein: ${_food.protein}');
    print('Carbs: ${_food.carbohydrates}');
    print('Fat: ${_food.fat}');
    print('Portions available: ${_food.portions.length}');
    for (var portion in _food.portions) {
      print(
          '  - ${portion.label}: ${portion.grams}g (${portion.calories} cal)');
    }
    print('========================');
  }

  // Calculate values using the selected portion's pre-calculated nutritional data
  double _calculateCalories() {
    if (_selectedPortion == null) {
      return _food.calories * _servings; // Fallback to per 100g
    }
    return _selectedPortion!.calories * _servings;
  }

  double _calculateProtein() {
    if (_selectedPortion == null) {
      return _food.protein * _servings;
    }
    return _selectedPortion!.protein * _servings;
  }

  double _calculateCarbs() {
    if (_selectedPortion == null) {
      return _food.carbohydrates * _servings;
    }
    return _selectedPortion!.carbs * _servings;
  }

  double _calculateFat() {
    if (_selectedPortion == null) {
      return _food.fat * _servings;
    }
    return _selectedPortion!.fat * _servings;
  }

  // For micronutrients, we still need to calculate based on portion grams
  double _calculateMicronutrient(double per100g) {
    if (_selectedPortion == null) {
      return per100g * _servings;
    }
    return per100g * (_selectedPortion!.grams / 100.0) * _servings;
  }

  Future<void> _logFood() async {
    setState(() {
      _isLogging = true;
    });

    try {
      await _dailyTrackingDataSource.logFood(
        itemName: _food.name,
        calories: _calculateCalories().toInt(),
        protein: _calculateProtein().toInt(),
        carbs: _calculateCarbs().toInt(),
        fats: _calculateFat().toInt(),
      );

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_food.name} logged successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Navigate back
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error logging food: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLogging = false;
        });
      }
    }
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
          toolbarHeight: 120,
          backgroundColor: bgColor,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(top: 0, left: 8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: textColor),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          title: Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Text(
              'Selected food',
              style: TextStyle(
                fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(top: 0, right: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.more_horiz, color: textColor),
                  onPressed: () {
                    // TODO: Show options menu
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Food name with bookmark
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _food.name,
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(32, min: 24, max: 36),
                        fontWeight: FontWeight.w900,
                        color: textColor,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      size: 32,
                      color: textColor,
                    ),
                    onPressed: () {
                      setState(() {
                        _isBookmarked = !_isBookmarked;
                      });
                    },
                  ),
                ],
              ),
              context.responsive.heightBox(24, min: 20, max: 27),

              // Measurement toggles (portions)
              Text(
                'Portion Size',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              context.responsive.heightBox(12, min: 9, max: 13),
              if (_food.portions.isNotEmpty)
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _food.portions
                      .map((portion) => _buildPortionButton(portion, textColor))
                      .toList(),
                )
              else
                // Fallback: Show default 100g option when no portions available
                Text(
                  'Using default 100g serving (no portions defined for this food)',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              context.responsive.heightBox(24, min: 20, max: 27),

              // Number of servings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Number of Servings',
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(18, min: 13, max: 20),
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8),
                  Row(
                    children: [
                      // Minus button
                      GestureDetector(
                        onTap: () {
                          if (_servings > 1) {
                            setState(() {
                              _servings--;
                            });
                          }
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color:
                                isDark ? Color(0xFF3A3D3A) : Color(0xFFF0F0F0),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.remove,
                            color: textColor,
                            size: 20,
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      // Servings number (tappable to edit)
                      GestureDetector(
                        onTap: () =>
                            _editServings(textColor, cardColor, isDark),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(context
                                .responsive
                                .radius(28, min: 26, max: 30)),
                            border: Border.all(
                              color: isDark
                                  ? Color(0xFF3A3D3A)
                                  : Color(0xFFE0E0E0),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '$_servings',
                                style: TextStyle(
                                  fontSize: context.responsive
                                      .fontSize(18, min: 13, max: 20),
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.edit, size: 18, color: textColor),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      // Plus button
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _servings++;
                          });
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color:
                                isDark ? Color(0xFF3A3D3A) : Color(0xFFF0F0F0),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add,
                            color: textColor,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              context.responsive.heightBox(32, min: 28, max: 36),

              // Calories card
              Container(
                width: double.infinity,
                padding: context.responsive.paddingAll(24, min: 18, max: 27),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(
                      context.responsive.radius(20, min: 18, max: 22)),
                  border: Border.all(
                    color: isDark ? Color(0xFF3A3D3A) : Color(0xFFE0E0E0),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Calories',
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(16, min: 12, max: 18),
                        color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                      ),
                    ),
                    context.responsive.heightBox(8, min: 6, max: 9),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '🔥',
                          style: TextStyle(
                              fontSize: context.responsive
                                  .fontSize(32, min: 24, max: 36)),
                        ),
                        SizedBox(width: 12),
                        Text(
                          '${_calculateCalories().toInt()}',
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(48, min: 36, max: 55),
                            fontWeight: FontWeight.w900,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              context.responsive.heightBox(16, min: 12, max: 18),

              // Macros row
              Row(
                children: [
                  Expanded(
                    child: _buildMacroCard(
                      '🍖',
                      'Protein',
                      '${_calculateProtein().toInt()}g',
                      textColor,
                      cardColor,
                      isDark,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildMacroCard(
                      '🌾',
                      'Carbs',
                      '${_calculateCarbs().toInt()}g',
                      textColor,
                      cardColor,
                      isDark,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildMacroCard(
                      '🧈',
                      'Fats',
                      '${_calculateFat().toInt()}g',
                      textColor,
                      cardColor,
                      isDark,
                    ),
                  ),
                ],
              ),
              context.responsive.heightBox(16, min: 12, max: 18),

              // Page indicator dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: textColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xFF3A3D3A) : Color(0xFFE0E0E0),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              context.responsive.heightBox(32, min: 28, max: 36),

              // Other nutrition facts
              InkWell(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Other nutrition facts',
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(20, min: 15, max: 23),
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_right,
                        color: textColor,
                      ),
                    ],
                  ),
                ),
              ),

              // Expandable nutrition facts
              if (_isExpanded) ...[
                _buildNutritionRow('Saturated Fat', _food.saturatedFat, 'g',
                    textColor, cardColor, isDark),
                _buildNutritionRow(
                    'Polyunsaturated Fat',
                    _food.polyunsaturatedFat,
                    'g',
                    textColor,
                    cardColor,
                    isDark),
                _buildNutritionRow(
                    'Monounsaturated Fat',
                    _food.monounsaturatedFat,
                    'g',
                    textColor,
                    cardColor,
                    isDark),
                _buildNutritionRow('Cholesterol', _food.cholesterol, 'mg',
                    textColor, cardColor, isDark),
                _buildNutritionRow(
                    'Sodium', _food.sodium, 'mg', textColor, cardColor, isDark),
                _buildNutritionRow(
                    'Fiber', _food.fiber, 'g', textColor, cardColor, isDark),
                _buildNutritionRow(
                    'Sugar', _food.sugar, 'g', textColor, cardColor, isDark),
                _buildNutritionRow('Potassium', _food.potassium, 'mg',
                    textColor, cardColor, isDark),
                _buildNutritionRow('Vitamin A', _food.vitaminA, 'µg', textColor,
                    cardColor, isDark),
                _buildNutritionRow('Vitamin C', _food.vitaminC, 'mg', textColor,
                    cardColor, isDark),
                _buildNutritionRow('Calcium', _food.calcium, 'mg', textColor,
                    cardColor, isDark),
                _buildNutritionRow(
                    'Iron', _food.iron, 'mg', textColor, cardColor, isDark),
              ],

              context.responsive
                  .heightBox(100, min: 96, max: 104), // Space for bottom button
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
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
            onPressed: _isLogging ? null : _logFood,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1C1C1C),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                    context.responsive.radius(28, min: 26, max: 30)),
              ),
            ),
            child: _isLogging
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Log',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(18, min: 13, max: 20),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  void _editServings(Color textColor, Color cardColor, bool isDark) {
    final controller = TextEditingController(text: _servings.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              context.responsive.radius(20, min: 18, max: 22)),
        ),
        title: Text(
          'Edit Servings',
          style: TextStyle(
            fontSize: context.responsive.fontSize(20, min: 15, max: 23),
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: TextStyle(
            fontSize: context.responsive.fontSize(24, min: 18, max: 27),
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
          decoration: InputDecoration(
            suffix: Text(
              'servings',
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
              ),
            ),
            filled: true,
            fillColor: isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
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
                color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final newServings = int.tryParse(controller.text);
              if (newServings != null && newServings > 0) {
                setState(() {
                  _servings = newServings;
                });
              }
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

  Widget _buildPortionButton(FoodPortion portion, Color textColor) {
    final isSelected = _selectedPortion == portion;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPortion = portion;
        });
      },
      child: Container(
        padding: context.responsive.paddingSymmetric(
            horizontal: 20,
            vertical: 16,
            minH: 16,
            maxH: 23,
            minV: 12,
            maxV: 18),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(
              context.responsive.radius(28, min: 26, max: 30)),
          border: Border.all(
            color: isSelected ? Colors.black : Color(0xFFE0E0E0),
            width: 1,
          ),
        ),
        child: Text(
          portion.label,
          style: TextStyle(
            fontSize: context.responsive.fontSize(16, min: 12, max: 18),
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildMacroCard(
    String emoji,
    String label,
    String value,
    Color textColor,
    Color cardColor,
    bool isDark,
  ) {
    return Container(
      padding: context.responsive.paddingAll(16, min: 12, max: 18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(16, min: 14, max: 17)),
        border: Border.all(
          color: isDark ? Color(0xFF3A3D3A) : Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(emoji,
              style: TextStyle(
                  fontSize: context.responsive.fontSize(24, min: 18, max: 27))),
          context.responsive.heightBox(8, min: 6, max: 9),
          Text(
            label,
            style: TextStyle(
              fontSize: context.responsive.fontSize(12, min: 9, max: 13),
              color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
            ),
          ),
          context.responsive.heightBox(4, min: 3, max: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: context.responsive.fontSize(18, min: 13, max: 20),
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionRow(
    String label,
    double? value,
    String unit,
    Color textColor,
    Color cardColor,
    bool isDark,
  ) {
    final displayValue = value != null ? _calculateMicronutrient(value) : 0.0;
    final formattedValue = displayValue < 1
        ? displayValue.toStringAsFixed(2)
        : displayValue.toInt().toString();

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: context.responsive.paddingAll(20, min: 15, max: 23),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(16, min: 14, max: 17)),
        border: Border.all(
          color: isDark ? Color(0xFF3A3D3A) : Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          Text(
            '$formattedValue$unit',
            style: TextStyle(
              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class FoodDetailScreenArguments {
  final NigerianFoodEntity food;
  final DateTime day;
  final AddMealType mealType;

  FoodDetailScreenArguments(this.food, this.day, this.mealType);
}
