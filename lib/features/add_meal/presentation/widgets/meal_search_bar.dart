import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/custom_icons.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class MealSearchBar extends StatelessWidget {
  final ValueNotifier<String> searchStringListener;
  final Function(String) onSearchSubmit;
  final Function() onBarcodePressed;

  final _searchTextController = TextEditingController();

  MealSearchBar(
      {super.key,
      required this.searchStringListener,
      required this.onSearchSubmit,
      required this.onBarcodePressed});

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
      ),
      child: TextField(
        controller: _searchTextController,
        textInputAction: TextInputAction.search,
        onChanged: (input) {
          searchStringListener.value = input;
        },
        onSubmitted: onSearchSubmit,
        decoration: InputDecoration(
          hintText: 'Describe what you ate',
          hintStyle: TextStyle(
            color: Colors.grey[500],
            fontSize: context.responsive.fontSize(16, min: 12, max: 18),
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: Colors.grey[500],
            size: 24,
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: context.responsive.paddingSymmetric(horizontal: 16, vertical: 16, minH: 12, maxH: 18, minV: 12, maxV: 18),
        ),
      ),
    );
  }
}
