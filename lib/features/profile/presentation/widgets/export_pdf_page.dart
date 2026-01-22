import 'package:flutter/material.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/pdf_date_range_page.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class ExportPDFPage extends StatelessWidget {
  const ExportPDFPage({super.key});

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
              'Export PDF',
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
      body: SingleChildScrollView(
        child: Padding(
          padding: context.responsive.paddingAll(24, min: 18, max: 27),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              context.responsive.heightBox(32, min: 28, max: 36),

              // PDF Illustration
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF3A3D3A) : Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.picture_as_pdf,
                    size: 120,
                    color: isDark ? Color(0xFF69FF89) : Colors.grey[400],
                  ),
                ),
              ),
              context.responsive.heightBox(40, min: 36, max: 44),

              Text(
                'Get your PDF\nSummary Report',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.responsive.fontSize(32, min: 24, max: 36),
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  height: 1.2,
                ),
              ),
              context.responsive.heightBox(16, min: 12, max: 18),

              Text(
                'Here\'s what you\'ll get in your\nsummary report:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                  color: subtitleColor,
                ),
              ),
              context.responsive.heightBox(32, min: 28, max: 36),

              _buildFeatureItem(
                context,
                Icons.restaurant,
                'Meal history',
                'All logged meals and nutrition details',
              ),
              context.responsive.heightBox(16, min: 12, max: 18),

              _buildFeatureItem(
                context,
                Icons.fitness_center,
                'Exercise history',
                'Logged workouts and activity sessions',
              ),
              context.responsive.heightBox(16, min: 12, max: 18),

              _buildFeatureItem(
                context,
                Icons.trending_up,
                'Weight progress',
                'Weekly trend of recorded weight changes',
              ),
              context.responsive.heightBox(16, min: 12, max: 18),

              _buildFeatureItem(
                context,
                Icons.pie_chart,
                'Calorie & macros breakdown',
                'Historical breakdown of calories\nand macros',
              ),

              context.responsive.heightBox(40, min: 36, max: 44),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PDFDateRangePage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Next',
                    style: TextStyle(
                      fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              context.responsive.heightBox(16, min: 12, max: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(
      BuildContext context, IconData icon, String title, String subtitle) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Row(
      children: [
        Icon(icon, size: 32, color: textColor),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              context.responsive.heightBox(4, min: 3, max: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                  color: subtitleColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
