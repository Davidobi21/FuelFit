import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class AddFoodScreen extends StatefulWidget {
  const AddFoodScreen({super.key});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final _brandController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _servingSizeController = TextEditingController();
  final _servingPerContainerController = TextEditingController();

  @override
  void dispose() {
    _brandController.dispose();
    _descriptionController.dispose();
    _servingSizeController.dispose();
    _servingPerContainerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFFFF9F0);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120),
        child: AppBar(
          toolbarHeight: 120,
          backgroundColor: bgColor,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(top: 8, left: 8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF3A3D3A) : Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: textColor,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          title: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Text(
              'Add Food',
              style: TextStyle(
                fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
          centerTitle: true,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                context.responsive.heightBox(40, min: 36, max: 44),
                // Brand name field
                TextField(
                  controller: _brandController,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Brand name',
                    hintText: 'ex. Campbell\'s',
                    hintStyle: TextStyle(
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[400],
                    ),
                    labelStyle: TextStyle(
                      fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                    filled: true,
                    fillColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF69FF89) : Color(0xFF4CAF50),
                        width: 2,
                      ),
                    ),
                    contentPadding:
                        context.responsive.paddingSymmetric(horizontal: 20, vertical: 20, minH: 16, maxH: 23, minV: 16, maxV: 23),
                  ),
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                // Description field
                TextField(
                  controller: _descriptionController,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Description*',
                    hintText: '',
                    labelStyle: TextStyle(
                      fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                    filled: true,
                    fillColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF69FF89) : Color(0xFF4CAF50),
                        width: 2,
                      ),
                    ),
                    contentPadding:
                        context.responsive.paddingSymmetric(horizontal: 20, vertical: 20, minH: 16, maxH: 23, minV: 16, maxV: 23),
                  ),
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                // Serving size field
                TextField(
                  controller: _servingSizeController,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Serving size*',
                    hintText: 'ex. 1 cup',
                    hintStyle: TextStyle(
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[400],
                    ),
                    labelStyle: TextStyle(
                      fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                    filled: true,
                    fillColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF69FF89) : Color(0xFF4CAF50),
                        width: 2,
                      ),
                    ),
                    contentPadding:
                        context.responsive.paddingSymmetric(horizontal: 20, vertical: 20, minH: 16, maxH: 23, minV: 16, maxV: 23),
                  ),
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                // Serving per container field
                TextField(
                  controller: _servingPerContainerController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Serving per container*',
                    hintText: 'ex. 1',
                    hintStyle: TextStyle(
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[400],
                    ),
                    labelStyle: TextStyle(
                      fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
                    ),
                    filled: true,
                    fillColor: isDark ? Color(0xFF2A2D2A) : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200]!,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                      borderSide: BorderSide(
                        color: isDark ? Color(0xFF69FF89) : Color(0xFF4CAF50),
                        width: 2,
                      ),
                    ),
                    contentPadding:
                        context.responsive.paddingSymmetric(horizontal: 20, vertical: 20, minH: 16, maxH: 23, minV: 16, maxV: 23),
                  ),
                ),
                context.responsive.heightBox(100, min: 96, max: 104),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        decoration: BoxDecoration(
          color: bgColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isFormValid() ? _handleNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isFormValid()
                  ? (isDark ? Color(0xFF69FF89) : Color(0xFF1C1C1C))
                  : (isDark ? Color(0xFFB8C1B5) : Color(0xFFD3D3D3)),
              foregroundColor: _isFormValid()
                  ? (isDark ? Color(0xFF1C1C1C) : Colors.white)
                  : (isDark ? Color(0xFF3A3D3A) : Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
              ),
              elevation: 0,
              disabledBackgroundColor:
                  isDark ? Color(0xFFB8C1B5) : Color(0xFFD3D3D3),
              disabledForegroundColor:
                  isDark ? Color(0xFF3A3D3A) : Colors.white,
            ),
            child: Text(
              'Next',
              style: TextStyle(
                fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _isFormValid() {
    return _descriptionController.text.isNotEmpty &&
        _servingSizeController.text.isNotEmpty &&
        _servingPerContainerController.text.isNotEmpty;
  }

  void _handleNext() {
    // TODO: Navigate to nutrition details page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nutrition details page coming soon!')),
    );
  }
}
