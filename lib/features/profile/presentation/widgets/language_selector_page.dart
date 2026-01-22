import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class LanguageSelectorPage extends StatefulWidget {
  const LanguageSelectorPage({super.key});

  @override
  State<LanguageSelectorPage> createState() => _LanguageSelectorPageState();
}

class _LanguageSelectorPageState extends State<LanguageSelectorPage> {
  String _selectedLanguage = 'en';

  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
    {'code': 'de', 'name': 'Deutsch', 'flag': '🇩🇪'},
    {'code': 'tr', 'name': 'Türkçe', 'flag': '🇹🇷'},
  ];

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A2D2A) : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(context.responsive.radius(2, min: 1, max: 2)),
            ),
          ),

          // Header
          Padding(
            padding: context.responsive.paddingAll(16, min: 12, max: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Language',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                    fontWeight: FontWeight.w700,
                    color: isDark ? Color(0xFFE2E3DD) : Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: context.responsive.paddingAll(8, min: 6, max: 9),
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: 20,
                      color: isDark ? Color(0xFFE2E3DD) : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1),

          // Language List
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: _languages.length,
            separatorBuilder: (context, index) => Divider(height: 1),
            itemBuilder: (context, index) {
              final lang = _languages[index];
              final isSelected = _selectedLanguage == lang['code'];

              return ListTile(
                contentPadding:
                    context.responsive.paddingSymmetric(horizontal: 24, vertical: 12, minH: 20, maxH: 27, minV: 9, maxV: 13),
                leading: Text(
                  lang['flag']!,
                  style: TextStyle(fontSize: context.responsive.fontSize(24, min: 18, max: 27)),
                ),
                title: Text(
                  lang['name']!,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isDark ? Color(0xFFE2E3DD) : Colors.black,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check_circle,
                        color: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C))
                    : null,
                onTap: () {
                  setState(() {
                    _selectedLanguage = lang['code']!;
                  });
                },
              );
            },
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
        ],
      ),
    );
  }
}
