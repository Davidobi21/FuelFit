import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/app_theme_entity.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/utils/theme_mode_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:provider/provider.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class PreferencesPage extends StatefulWidget {
  const PreferencesPage({super.key});

  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  String _selectedTheme = 'light';
  bool _badgeCelebrations = true;
  bool _liveActivity = false;
  bool _addBurnedCalories = true;
  bool _rolloverCalories = false;
  bool _autoAdjustMacros = true;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final configRepo = locator<ConfigRepository>();
    final appTheme = await configRepo.getConfigAppTheme();
    setState(() {
      _selectedTheme = _appThemeToString(appTheme);
    });
  }

  Future<void> _saveThemePreference(String theme) async {
    final appTheme = _stringToAppTheme(theme);
    final configRepo = locator<ConfigRepository>();
    await configRepo.setConfigAppTheme(appTheme);

    // Update the provider to apply changes immediately
    final themeProvider =
        Provider.of<ThemeModeProvider>(context, listen: false);
    themeProvider.updateTheme(appTheme);

    setState(() {
      _selectedTheme = theme;
    });
  }

  String _appThemeToString(AppThemeEntity appTheme) {
    switch (appTheme) {
      case AppThemeEntity.light:
        return 'light';
      case AppThemeEntity.dark:
        return 'dark';
      case AppThemeEntity.system:
        return 'system';
    }
  }

  AppThemeEntity _stringToAppTheme(String theme) {
    switch (theme) {
      case 'light':
        return AppThemeEntity.light;
      case 'dark':
        return AppThemeEntity.dark;
      case 'system':
        return AppThemeEntity.system;
      default:
        return AppThemeEntity.light;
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
          backgroundColor: bgColor,
          elevation: 0,
          toolbarHeight: 120,
          leading: Padding(
            padding: const EdgeInsets.only(top: 0),
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          title: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Text(
              'Preferences',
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
        padding: EdgeInsets.fromLTRB(16, 20, 16, 16),
        children: [
          // Appearance Section
          Container(
            padding: context.responsive.paddingAll(20, min: 15, max: 23),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                context.responsive.heightBox(8, min: 6, max: 9),
                Text(
                  'Choose light, dark, or system appearance',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                  ),
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                Row(
                  children: [
                    Expanded(
                      child: _buildThemeOption(
                          'system', 'System', Icons.brightness_auto),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildThemeOption(
                          'light', 'Light', Icons.wb_sunny_outlined),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildThemeOption(
                          'dark', 'Dark', Icons.dark_mode_outlined),
                    ),
                  ],
                ),
              ],
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),

          // Settings Section
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
            ),
            child: Column(
              children: [
                _buildSwitchTile(
                  'Badge celebrations',
                  'Show a full-screen badge animation when you unlock a new badge',
                  _badgeCelebrations,
                  (value) => setState(() => _badgeCelebrations = value),
                ),
                Divider(height: 1, indent: 20, endIndent: 20),
                _buildSwitchTile(
                  'Live activity',
                  'Show your daily calories and macros on your lock screen and dynamic island',
                  _liveActivity,
                  (value) => setState(() => _liveActivity = value),
                ),
                Divider(height: 1, indent: 20, endIndent: 20),
                _buildSwitchTile(
                  'Add burned calories',
                  'Add burned calories back to daily goal',
                  _addBurnedCalories,
                  (value) => setState(() => _addBurnedCalories = value),
                ),
                Divider(height: 1, indent: 20, endIndent: 20),
                _buildSwitchTile(
                  'Rollover calories',
                  'Add up to 200 left over calories from yesterday into today\'s daily goal',
                  _rolloverCalories,
                  (value) => setState(() => _rolloverCalories = value),
                ),
                Divider(height: 1, indent: 20, endIndent: 20),
                _buildSwitchTile(
                  'Auto adjust macros',
                  'When editing calories or macronutrients, automatically adjust the other values proportionally',
                  _autoAdjustMacros,
                  (value) => setState(() => _autoAdjustMacros = value),
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(String value, String label, IconData icon) {
    final isSelected = _selectedTheme == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C);
    final unselectedColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;
    final borderColor = isDark
        ? Color(0xFF69FF89)
        : (isSelected ? Color(0xFF1C1C1C) : Colors.grey[300]!);
    final bgColor = isDark ? Color(0xFF1A1C19) : Colors.white;

    return GestureDetector(
      onTap: () => _saveThemePreference(value),
      child: Container(
        padding: context.responsive.paddingAll(16, min: 12, max: 18),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? selectedColor : unselectedColor,
            ),
            context.responsive.heightBox(8, min: 6, max: 9),
            Text(
              label,
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? selectedColor : unselectedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
      String title, String subtitle, bool value, ValueChanged<bool> onChanged,
      {bool isLast = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: context.responsive.paddingSymmetric(horizontal: 20, vertical: 16, minH: 16, maxH: 23, minV: 12, maxV: 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: isDark ? Color(0xFFE2E3DD) : Colors.black,
                  ),
                ),
                context.responsive.heightBox(4, min: 3, max: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
            ),
          ),
        ],
      ),
    );
  }
}
