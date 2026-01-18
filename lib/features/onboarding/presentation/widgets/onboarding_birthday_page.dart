import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 80),
          Text(
            'When were you born?',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1C1C),
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'This will be used to calibrate your custom plan.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 48),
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
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
