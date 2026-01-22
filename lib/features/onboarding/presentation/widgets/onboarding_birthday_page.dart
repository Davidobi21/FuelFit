import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class OnboardingBirthdayPage extends StatefulWidget {
  final Function(bool active, DateTime? birthday) setPageContent;

  const OnboardingBirthdayPage({super.key, required this.setPageContent});

  @override
  State<OnboardingBirthdayPage> createState() => _OnboardingBirthdayPageState();
}

class _OnboardingBirthdayPageState extends State<OnboardingBirthdayPage> {
  DateTime _selectedDate = DateTime(2000, 1, 1);

  @override
  void initState() {
    super.initState();
    // Auto-activate since we always have a date selected
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.setPageContent(true, _selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          context.responsive.heightBox(80, min: 76, max: 84),
          Text(
            'When were you born?',
            style: TextStyle(
              fontSize: context.responsive.fontSize(48, min: 36, max: 55),
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1C1C),
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          Text(
            'This will be used to calibrate your custom plan.',
            style: TextStyle(
              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          context.responsive.heightBox(48, min: 44, max: 52),
          SizedBox(
            height: 250,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              initialDateTime: _selectedDate,
              minimumYear: 1900,
              maximumYear: DateTime.now().year,
              onDateTimeChanged: (DateTime newDate) {
                setState(() {
                  _selectedDate = newDate;
                });
                widget.setPageContent(true, newDate);
              },
            ),
          ),
          context.responsive.heightBox(20, min: 16, max: 23),
        ],
      ),
    );
  }
}
