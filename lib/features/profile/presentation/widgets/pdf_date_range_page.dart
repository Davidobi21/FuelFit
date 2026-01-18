import 'package:flutter/material.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/pdf_email_input_page.dart';

class PDFDateRangePage extends StatefulWidget {
  const PDFDateRangePage({super.key});

  @override
  State<PDFDateRangePage> createState() => _PDFDateRangePageState();
}

class _PDFDateRangePageState extends State<PDFDateRangePage> {
  String? _selectedRange = 'Last 7 Days';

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
              'Select date range',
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
              'Choose the time range for your report.',
              style: TextStyle(
                fontSize: 16,
                color: subtitleColor,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _buildRangeOption('Last 7 Days'),
                  SizedBox(height: 16),
                  _buildRangeOption('Last 30 Days'),
                  SizedBox(height: 16),
                  _buildRangeOption('All Time'),
                  SizedBox(height: 16),
                  _buildRangeOption('Custom Date Range'),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedRange != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PDFEmailInputPage(
                              dateRange: _selectedRange!,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Next',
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

  Widget _buildRangeOption(String range) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _selectedRange == range;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRange = range;
        });
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? Color(0xFF1C1C1C) : Color(0xFF1C1C1C))
              : (isDark ? Color(0xFF2A2D2A) : Colors.white),
          borderRadius: BorderRadius.circular(24),
          border: isSelected
              ? null
              : Border.all(
                  color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                  width: 1,
                ),
        ),
        child: Text(
          range,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : textColor,
          ),
        ),
      ),
    );
  }
}
