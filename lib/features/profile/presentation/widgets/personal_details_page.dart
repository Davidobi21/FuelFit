import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class PersonalDetailsPage extends StatelessWidget {
  const PersonalDetailsPage({super.key});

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
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
          title: Padding(
            padding: EdgeInsets.only(top: 60),
            child: Text(
              'Personal Details',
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
          // Goal Weight Card
          Container(
            padding: context.responsive.paddingAll(20, min: 15, max: 23),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Goal Weight',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    context.responsive.heightBox(4, min: 3, max: 4),
                    Text(
                      '110 lbs',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    // TODO: Implement goal weight editing
                    _showEditDialog(context, 'Goal Weight', '110 lbs');
                  },
                  child: Container(
                    padding: context.responsive.paddingSymmetric(horizontal: 24, vertical: 12, minH: 20, maxH: 27, minV: 9, maxV: 13),
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                      borderRadius: BorderRadius.circular(context.responsive.radius(20, min: 18, max: 22)),
                    ),
                    child: Text(
                      'Change Goal',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                        fontWeight: FontWeight.w600,
                        color: isDark ? Color(0xFF1A1C19) : Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),

          // Details Card
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
            ),
            child: Column(
              children: [
                _buildDetailRow(context, 'Current weight', '120 lbs'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(height: 1),
                ),
                _buildDetailRow(context, 'Height', '5 ft 6 in'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(height: 1),
                ),
                _buildDetailRow(context, 'Date of birth', '12/1/2003'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(height: 1),
                ),
                _buildDetailRow(context, 'Gender', 'Male'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(height: 1),
                ),
                _buildDetailRow(context, 'Daily step goal', '10000 steps',
                    isLast: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value,
      {bool isLast = false}) {
    return GestureDetector(
      onTap: () {
        // TODO: Implement editing for each field
        _showEditDialog(context, label, value);
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: context.responsive.paddingSymmetric(horizontal: 16, vertical: 16, minH: 12, maxH: 18, minV: 12, maxV: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Color(0xFFE2E3DD)
                    : Colors.black,
              ),
            ),
            Row(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Color(0xFFB8C1B5)
                        : Colors.grey[600],
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Color(0xFF8B9389)
                      : Colors.grey[400],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(
      BuildContext context, String field, String currentValue) {
    // Use specific pickers for certain fields
    if (field == 'Gender') {
      _showGenderPicker(context, currentValue);
    } else if (field == 'Height') {
      _showHeightPicker(context, currentValue);
    } else if (field == 'Date of birth') {
      _showDatePicker(context, currentValue);
    } else {
      // Default text input for other fields
      _showTextInputDialog(context, field, currentValue);
    }
  }

  void _showGenderPicker(BuildContext context, String currentValue) {
    final genders = ['Male', 'Female', 'Other'];
    int selectedIndex = genders.indexOf(currentValue);
    if (selectedIndex == -1) selectedIndex = 0;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26)),
        ),
        child: Padding(
          padding: context.responsive.paddingAll(24, min: 18, max: 27),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Gender',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                  fontWeight: FontWeight.w700,
                  color: isDark ? Color(0xFFE2E3DD) : Colors.black,
                ),
              ),
              context.responsive.heightBox(20, min: 16, max: 23),
              SizedBox(
                height: 200,
                child: CupertinoPicker(
                  scrollController:
                      FixedExtentScrollController(initialItem: selectedIndex),
                  itemExtent: 40,
                  onSelectedItemChanged: (index) {
                    selectedIndex = index;
                  },
                  children: genders
                      .map((gender) => Center(
                            child: Text(
                              gender,
                              style: TextStyle(
                                fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                                fontWeight: FontWeight.w600,
                                color:
                                    isDark ? Color(0xFFE2E3DD) : Colors.black,
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
              context.responsive.heightBox(24, min: 20, max: 27),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13)),
                        ),
                        side: BorderSide(color: Colors.grey[300]!),
                      ),
                      child: Text('Cancel',
                          style: TextStyle(
                              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark ? Color(0xFFE2E3DD) : Colors.black)),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Save selected gender
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                        foregroundColor:
                            isDark ? Color(0xFF1A1C19) : Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13))),
                        elevation: 0,
                      ),
                      child: Text('Save',
                          style: TextStyle(
                              fontSize: context.responsive.fontSize(16, min: 12, max: 18), fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHeightPicker(BuildContext context, String currentValue) {
    int feet = 5;
    int inches = 6;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26))),
        child: Padding(
          padding: context.responsive.paddingAll(24, min: 18, max: 27),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Select Height',
                  style: TextStyle(
                      fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                      fontWeight: FontWeight.w700,
                      color: isDark ? Color(0xFFE2E3DD) : Colors.black)),
              context.responsive.heightBox(20, min: 16, max: 23),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 200,
                      child: CupertinoPicker(
                        scrollController:
                            FixedExtentScrollController(initialItem: feet - 3),
                        itemExtent: 40,
                        onSelectedItemChanged: (index) => feet = index + 3,
                        children: List.generate(
                            5,
                            (i) => Center(
                                child: Text('${i + 3} ft',
                                    style: TextStyle(
                                        fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                                        fontWeight: FontWeight.w600)))),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      height: 200,
                      child: CupertinoPicker(
                        scrollController:
                            FixedExtentScrollController(initialItem: inches),
                        itemExtent: 40,
                        onSelectedItemChanged: (index) => inches = index,
                        children: List.generate(
                            12,
                            (i) => Center(
                                child: Text('$i in',
                                    style: TextStyle(
                                        fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                                        fontWeight: FontWeight.w600)))),
                      ),
                    ),
                  ),
                ],
              ),
              context.responsive.heightBox(24, min: 20, max: 27),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13))),
                          side: BorderSide(color: Colors.grey[300]!)),
                      child: Text('Cancel',
                          style: TextStyle(
                              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark ? Color(0xFFE2E3DD) : Colors.black)),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                          foregroundColor:
                              isDark ? Color(0xFF1A1C19) : Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13))),
                          elevation: 0),
                      child: Text('Save',
                          style: TextStyle(
                              fontSize: context.responsive.fontSize(16, min: 12, max: 18), fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context, String currentValue) {
    DateTime selectedDate = DateTime(2003, 1, 12);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26))),
        child: Padding(
          padding: context.responsive.paddingAll(24, min: 18, max: 27),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Select Date of Birth',
                  style: TextStyle(
                      fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                      fontWeight: FontWeight.w700,
                      color: isDark ? Color(0xFFE2E3DD) : Colors.black)),
              context.responsive.heightBox(20, min: 16, max: 23),
              SizedBox(
                height: 200,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: selectedDate,
                  minimumYear: 1900,
                  maximumYear: DateTime.now().year,
                  onDateTimeChanged: (date) => selectedDate = date,
                ),
              ),
              context.responsive.heightBox(24, min: 20, max: 27),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13))),
                          side: BorderSide(color: Colors.grey[300]!)),
                      child: Text('Cancel',
                          style: TextStyle(
                              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark ? Color(0xFFE2E3DD) : Colors.black)),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                          foregroundColor:
                              isDark ? Color(0xFF1A1C19) : Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13))),
                          elevation: 0),
                      child: Text('Save',
                          style: TextStyle(
                              fontSize: context.responsive.fontSize(16, min: 12, max: 18), fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTextInputDialog(
      BuildContext context, String field, String currentValue) {
    final controller = TextEditingController(text: currentValue);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.responsive.radius(24, min: 22, max: 26))),
        elevation: 8,
        child: Padding(
          padding: context.responsive.paddingAll(24, min: 18, max: 27),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit $field',
                  style: TextStyle(
                      fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                      fontWeight: FontWeight.w700,
                      color: isDark ? Color(0xFFE2E3DD) : Colors.black)),
              context.responsive.heightBox(20, min: 16, max: 23),
              TextField(
                controller: controller,
                autofocus: true,
                style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: isDark ? Color(0xFFE2E3DD) : Colors.black),
                decoration: InputDecoration(
                  hintText: currentValue,
                  hintStyle: TextStyle(
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[400]),
                  filled: true,
                  fillColor: isDark ? Color(0xFF1A1C19) : Colors.grey[50],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13)),
                      borderSide: BorderSide.none),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13)),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13)),
                      borderSide: BorderSide(
                          color: isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                          width: 2)),
                  contentPadding:
                      context.responsive.paddingSymmetric(horizontal: 16, vertical: 16, minH: 12, maxH: 18, minV: 12, maxV: 18),
                ),
              ),
              context.responsive.heightBox(24, min: 20, max: 27),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13))),
                          side: BorderSide(color: Colors.grey[300]!, width: 1)),
                      child: Text('Cancel',
                          style: TextStyle(
                              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark ? Color(0xFFE2E3DD) : Colors.black)),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C),
                          foregroundColor:
                              isDark ? Color(0xFF1A1C19) : Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13))),
                          elevation: 0),
                      child: Text('Save',
                          style: TextStyle(
                              fontSize: context.responsive.fontSize(16, min: 12, max: 18), fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
