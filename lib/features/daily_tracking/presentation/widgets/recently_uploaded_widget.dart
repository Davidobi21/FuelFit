import 'package:flutter/material.dart';
import 'package:opennutritracker/features/daily_tracking/domain/entity/logged_item_entity.dart';
import 'package:intl/intl.dart';

class RecentlyUploadedWidget extends StatelessWidget {
  final List<LoggedItemEntity> recentItems;
  final VoidCallback? onRefresh;

  const RecentlyUploadedWidget({
    super.key,
    required this.recentItems,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Recently uploaded',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ),
        SizedBox(height: 16),
        if (recentItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Color(0xFF3A3D3A) : Color(0xFFE0E0E0),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  'No items logged yet. Tap + to add your first meal or workout!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                  ),
                ),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16),
            itemCount: recentItems.length,
            itemBuilder: (context, index) {
              final item = recentItems[index];
              return _buildRecentItemCard(item, textColor, cardColor, isDark);
            },
          ),
      ],
    );
  }

  Widget _buildRecentItemCard(
    LoggedItemEntity item,
    Color textColor,
    Color cardColor,
    bool isDark,
  ) {
    final timeFormat = DateFormat('h:mm a');
    final timeString = timeFormat.format(item.loggedAt);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Color(0xFF3A3D3A) : Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: item.isFood
          ? _buildFoodCard(item, textColor, timeString, isDark)
          : _buildWorkoutCard(item, textColor, timeString, isDark),
    );
  }

  Widget _buildFoodCard(
    LoggedItemEntity item,
    Color textColor,
    String timeString,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                item.itemName,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
            ),
            Text(
              timeString,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Text(
              '🔥',
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(width: 8),
            Text(
              '${item.calories} calories',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            _buildMacroChip('🍖', '${item.protein ?? 0}g', isDark),
            SizedBox(width: 8),
            _buildMacroChip('🌾', '${item.carbs ?? 0}g', isDark),
            SizedBox(width: 8),
            _buildMacroChip('💧', '${item.fats ?? 0}g', isDark),
          ],
        ),
      ],
    );
  }

  Widget _buildWorkoutCard(
    LoggedItemEntity item,
    Color textColor,
    String timeString,
    bool isDark,
  ) {
    return Row(
      children: [
        // Workout icon
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.directions_run,
            size: 28,
            color: textColor,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.itemName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                      ),
                    ),
                  ),
                  Text(
                    timeString,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '🔥',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(width: 6),
                  Text(
                    '${item.calories} calories',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Row(
                children: [
                  if (item.intensity != null) ...[
                    Icon(
                      Icons.wb_sunny_outlined,
                      size: 16,
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Intensity: ${item.intensity}',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                      ),
                    ),
                  ],
                  if (item.durationMinutes != null) ...[
                    SizedBox(width: 16),
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                    SizedBox(width: 4),
                    Text(
                      '${item.durationMinutes} Mins',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMacroChip(String emoji, String value, bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: TextStyle(fontSize: 14)),
          SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Color(0xFFE2E3DD) : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
