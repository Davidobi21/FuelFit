import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/presentation/food_detail_screen.dart';
import 'package:opennutritracker/features/nigerian_foods/data/nigerian_foods_data_source.dart';
import 'package:opennutritracker/features/nigerian_foods/domain/entity/nigerian_food_entity.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class NigerianFoodsSuggestionsWidget extends StatefulWidget {
  final DateTime day;
  final AddMealType addMealType;
  final bool usesImperialUnits;

  const NigerianFoodsSuggestionsWidget({
    super.key,
    required this.day,
    required this.addMealType,
    required this.usesImperialUnits,
  });

  @override
  State<NigerianFoodsSuggestionsWidget> createState() =>
      _NigerianFoodsSuggestionsWidgetState();
}

class _NigerianFoodsSuggestionsWidgetState
    extends State<NigerianFoodsSuggestionsWidget> {
  final NigerianFoodsDataSource _dataSource =
      locator<NigerianFoodsDataSource>();
  List<NigerianFoodEntity> _foods = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSuggestedFoods();
  }

  Future<void> _loadSuggestedFoods() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final nigerianFoods = await _dataSource.getSuggestedFoods(limit: 30);

      setState(() {
        _foods = nigerianFoods;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      print('Error loading Nigerian foods: $e');
      print('Stack trace: $stackTrace');
      setState(() {
        _error = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;

    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 32),
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Error loading Nigerian foods',
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            context.responsive.heightBox(8, min: 6, max: 9),
            Text(
              _error!,
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            context.responsive.heightBox(16, min: 12, max: 18),
            ElevatedButton(
              onPressed: _loadSuggestedFoods,
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_foods.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'No Nigerian foods available',
          style: TextStyle(
            fontSize: context.responsive.fontSize(16, min: 12, max: 18),
            color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: AlwaysScrollableScrollPhysics(),
      itemCount: _foods.length + 1, // +1 for the header
      itemBuilder: (context, index) {
        if (index == 0) {
          // Header
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              'Suggestions',
              style: TextStyle(
                fontSize: context.responsive.fontSize(22, min: 16, max: 25),
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          );
        }
        // Food cards
        return _buildFoodCard(_foods[index - 1], textColor, cardColor, isDark);
      },
    );
  }

  Widget _buildFoodCard(
    NigerianFoodEntity food,
    Color textColor,
    Color cardColor,
    bool isDark,
  ) {
    final calories = food.calories.toInt();
    final servingSize = food.servingSize ?? '100g';

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(16, min: 14, max: 17)),
        border: Border.all(
          color: isDark ? Color(0xFF3A3D3A) : Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(
            context.responsive.radius(16, min: 14, max: 17)),
        onTap: () {
          Navigator.of(context).pushNamed(
            NavigationOptions.foodDetailRoute,
            arguments: FoodDetailScreenArguments(
              food,
              widget.day,
              widget.addMealType,
            ),
          );
        },
        child: Padding(
          padding: context.responsive.paddingSymmetric(
              horizontal: 20,
              vertical: 16,
              minH: 16,
              maxH: 23,
              minV: 12,
              maxV: 18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(17, min: 12, max: 19),
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    context.responsive.heightBox(4, min: 3, max: 4),
                    Row(
                      children: [
                        Text('🔥',
                            style: TextStyle(
                                fontSize: context.responsive
                                    .fontSize(14, min: 10, max: 16))),
                        SizedBox(width: 4),
                        Text(
                          '$calories cal',
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(14, min: 10, max: 16),
                            fontWeight: FontWeight.w400,
                            color:
                                isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                          ),
                        ),
                        Text(
                          ' • ',
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(14, min: 10, max: 16),
                            color:
                                isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                          ),
                        ),
                        Text(
                          servingSize,
                          style: TextStyle(
                            fontSize: context.responsive
                                .fontSize(14, min: 10, max: 16),
                            fontWeight: FontWeight.w400,
                            color:
                                isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              Icon(Icons.add, color: textColor, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
