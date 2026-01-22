import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:opennutritracker/core/presentation/widgets/meal_value_unit_text.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class MealItemCard extends StatelessWidget {
  final DateTime day;
  final AddMealType addMealType;
  final MealEntity mealEntity;
  final bool usesImperialUnits;

  const MealItemCard(
      {super.key,
      required this.day,
      required this.mealEntity,
      required this.addMealType,
      required this.usesImperialUnits});

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    // Calculate calories from meal entity
    final calories = mealEntity.nutriments.energyKcal100?.toInt() ?? 0;
    final servingSize = mealEntity.mealQuantity ?? mealEntity.servingSize ?? '';

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
        onTap: () => _onItemPressed(context),
        child: Padding(
          padding: context.responsive.paddingSymmetric(horizontal: 20, vertical: 16, minH: 16, maxH: 23, minV: 12, maxV: 18),
          child: Row(
            children: [
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mealEntity.name ?? "?",
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(17, min: 12, max: 19),
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    context.responsive.heightBox(4, min: 3, max: 4),
                    Row(
                      children: [
                        Text(
                          '🔥',
                          style: TextStyle(fontSize: context.responsive.fontSize(14, min: 10, max: 16)),
                        ),
                        SizedBox(width: 4),
                        Text(
                          '$calories cal',
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                            fontWeight: FontWeight.w400,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (servingSize.isNotEmpty) ...[
                          Text(
                            ' • ',
                            style: TextStyle(
                              fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            servingSize,
                            style: TextStyle(
                              fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                              fontWeight: FontWeight.w400,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              // Add button
              Icon(
                Icons.add,
                color: Colors.black,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onItemPressed(BuildContext context) {
    Navigator.of(context).pushNamed(NavigationOptions.mealDetailRoute,
        arguments: MealDetailScreenArguments(
            mealEntity, addMealType.getIntakeType(), day, usesImperialUnits));
  }
}
