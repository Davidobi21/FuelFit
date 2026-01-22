import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class LogoutConfirmationDialog extends StatelessWidget {
  const LogoutConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;
    final closeButtonBg = isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!;
    final closeIconColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;
    final borderColor = isDark ? Color(0xFF3A3D3A) : Colors.grey[300]!;

    return Dialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
      ),
      child: Padding(
        padding: context.responsive.paddingAll(24, min: 18, max: 27),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Log out?',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context, false),
                  child: Container(
                    padding: context.responsive.paddingAll(8, min: 6, max: 9),
                    decoration: BoxDecoration(
                      color: closeButtonBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: 20,
                      color: closeIconColor,
                    ),
                  ),
                ),
              ],
            ),
            context.responsive.heightBox(16, min: 12, max: 18),
            Text(
              'Are you sure you want to log out?',
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                color: subtitleColor,
              ),
            ),
            context.responsive.heightBox(24, min: 20, max: 27),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                      ),
                      side: BorderSide(color: borderColor),
                      foregroundColor: textColor,
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Color(0xFFEF5350),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Log out',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DeleteAccountConfirmationDialog extends StatelessWidget {
  const DeleteAccountConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;
    final closeButtonBg = isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!;
    final closeIconColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;
    final borderColor = isDark ? Color(0xFF3A3D3A) : Colors.grey[300]!;

    return Dialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
      ),
      child: Padding(
        padding: context.responsive.paddingAll(24, min: 18, max: 27),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Delete Account?',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context, false),
                  child: Container(
                    padding: context.responsive.paddingAll(8, min: 6, max: 9),
                    decoration: BoxDecoration(
                      color: closeButtonBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: 20,
                      color: closeIconColor,
                    ),
                  ),
                ),
              ],
            ),
            context.responsive.heightBox(16, min: 12, max: 18),
            Text(
              'Are you sure you want to permanently delete your account? This action cannot be undone.',
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                color: subtitleColor,
              ),
            ),
            context.responsive.heightBox(24, min: 20, max: 27),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                      ),
                      side: BorderSide(color: borderColor),
                      foregroundColor: textColor,
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Color(0xFFEF5350),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Delete',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
