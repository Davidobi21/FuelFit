import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class PDFEmailInputPage extends StatefulWidget {
  final String dateRange;

  const PDFEmailInputPage({
    super.key,
    required this.dateRange,
  });

  @override
  State<PDFEmailInputPage> createState() => _PDFEmailInputPageState();
}

class _PDFEmailInputPageState extends State<PDFEmailInputPage> {
  final TextEditingController _emailController = TextEditingController();
  bool _isValidEmail = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    setState(() {
      _isValidEmail = emailRegex.hasMatch(email);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFFFF9F0);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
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
              'Enter an email',
              style: TextStyle(
                fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
          centerTitle: false,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Text(
              'We\'ll send your summary report here. You can send it to yourself or someone else.',
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                color: subtitleColor,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              onChanged: _validateEmail,
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                color: textColor,
              ),
              decoration: InputDecoration(
                hintText: 'Email',
                hintStyle: TextStyle(
                  color: isDark ? Color(0xFF8B9389) : Colors.grey[400],
                ),
                filled: true,
                fillColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                  borderSide: BorderSide(
                    color: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                    width: 2,
                  ),
                ),
                contentPadding:
                    context.responsive.paddingSymmetric(horizontal: 20, vertical: 20, minH: 16, maxH: 23, minV: 16, maxV: 23),
              ),
            ),
          ),
          Spacer(),
          Padding(
            padding: context.responsive.paddingAll(24, min: 18, max: 27),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isValidEmail
                    ? () {
                        // TODO: Implement PDF generation and email sending
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'PDF will be sent to ${_emailController.text}'),
                            backgroundColor:
                                isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                          ),
                        );
                        // Navigate back to profile
                        Navigator.popUntil(context, (route) => route.isFirst);
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isValidEmail
                      ? (isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C))
                      : (isDark ? Color(0xFF3A3D3A) : Colors.grey[300]),
                  foregroundColor: _isValidEmail
                      ? (isDark ? Colors.black : Colors.white)
                      : (isDark ? Color(0xFF8B9389) : Colors.grey[500]),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Send',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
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
