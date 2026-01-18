import 'package:flutter/material.dart';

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
                fontSize: 20,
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
                fontSize: 16,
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
                fontSize: 16,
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
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                    width: 2,
                  ),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              ),
            ),
          ),
          Spacer(),
          Padding(
            padding: const EdgeInsets.all(24),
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
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Send',
                  style: TextStyle(
                    fontSize: 16,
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
