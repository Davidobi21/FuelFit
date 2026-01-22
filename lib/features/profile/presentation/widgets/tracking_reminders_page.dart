import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class TrackingRemindersPage extends StatefulWidget {
  const TrackingRemindersPage({super.key});

  @override
  State<TrackingRemindersPage> createState() => _TrackingRemindersPageState();
}

class _TrackingRemindersPageState extends State<TrackingRemindersPage> {
  bool _breakfastEnabled = true;
  bool _lunchEnabled = true;
  bool _snackEnabled = false;
  bool _dinnerEnabled = true;
  bool _endOfDayEnabled = false;
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkNotificationPermission();
  }

  Future<void> _checkNotificationPermission() async {
    final status = await Permission.notification.status;
    setState(() {
      _notificationsEnabled = status.isGranted;
    });
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.request();
    setState(() {
      _notificationsEnabled = status.isGranted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFFFF9F0);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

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
              'Tracking Reminders',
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

          // Notification Banner - only show if notifications are disabled
          if (!_notificationsEnabled)
            Container(
              padding: context.responsive.paddingAll(16, min: 12, max: 18),
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF3A3D3A) : Colors.blue[50],
                borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifications are currently disabled for FuelFit. To enable, tap below to open settings.',
                    style: TextStyle(
                      fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                      color: isDark ? Color(0xFFE2E3DD) : Colors.black87,
                    ),
                  ),
                  context.responsive.heightBox(8, min: 6, max: 9),
                  TextButton(
                    onPressed: _requestNotificationPermission,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Request Permission',
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                            fontWeight: FontWeight.w600,
                            color: isDark ? Color(0xFF69FF89) : Colors.blue,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: isDark ? Color(0xFF69FF89) : Colors.blue,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (!_notificationsEnabled) context.responsive.heightBox(24, min: 20, max: 27),

          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
            ),
            child: Column(
              children: [
                _buildReminderTile(
                    'Breakfast',
                    '8:30 AM',
                    _breakfastEnabled,
                    (v) => setState(() => _breakfastEnabled = v),
                    isDark,
                    textColor,
                    subtitleColor),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(height: 1),
                ),
                _buildReminderTile(
                    'Lunch',
                    '11:30 AM',
                    _lunchEnabled,
                    (v) => setState(() => _lunchEnabled = v),
                    isDark,
                    textColor,
                    subtitleColor),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(height: 1),
                ),
                _buildReminderTile(
                    'Snack',
                    '4:00 PM',
                    _snackEnabled,
                    (v) => setState(() => _snackEnabled = v),
                    isDark,
                    textColor,
                    subtitleColor),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(height: 1),
                ),
                _buildReminderTile(
                    'Dinner',
                    '6:00 PM',
                    _dinnerEnabled,
                    (v) => setState(() => _dinnerEnabled = v),
                    isDark,
                    textColor,
                    subtitleColor),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(height: 1),
                ),
                _buildEndOfDayTile(isDark, textColor, subtitleColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderTile(
      String title,
      String time,
      bool enabled,
      ValueChanged<bool> onChanged,
      bool isDark,
      Color textColor,
      Color subtitleColor) {
    return Padding(
      padding: context.responsive.paddingSymmetric(horizontal: 16, vertical: 16, minH: 12, maxH: 18, minV: 12, maxV: 18),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
          Container(
            padding: context.responsive.paddingSymmetric(horizontal: 16, vertical: 8, minH: 12, maxH: 18, minV: 6, maxV: 9),
            decoration: BoxDecoration(
              color: isDark ? Color(0xFF3A3D3A) : Colors.grey[100],
              borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
            ),
            child: Text(
              time,
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                fontWeight: FontWeight.w600,
                color: subtitleColor,
              ),
            ),
          ),
          SizedBox(width: 12),
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: enabled,
              onChanged: onChanged,
              activeColor: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEndOfDayTile(bool isDark, Color textColor, Color subtitleColor) {
    return Padding(
      padding: context.responsive.paddingAll(20, min: 15, max: 23),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'End of Day',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
              Container(
                padding: context.responsive.paddingSymmetric(horizontal: 16, vertical: 8, minH: 12, maxH: 18, minV: 6, maxV: 9),
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF3A3D3A) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                ),
                child: Text(
                  '9:00 PM',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    fontWeight: FontWeight.w600,
                    color: subtitleColor,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Transform.scale(
                scale: 0.9,
                child: Switch(
                  value: _endOfDayEnabled,
                  onChanged: (v) => setState(() => _endOfDayEnabled = v),
                  activeColor: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                ),
              ),
            ],
          ),
          context.responsive.heightBox(8, min: 6, max: 9),
          Text(
            'Get one daily reminder and log all your meals at once.',
            style: TextStyle(
              fontSize: context.responsive.fontSize(14, min: 10, max: 16),
              color: subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}
