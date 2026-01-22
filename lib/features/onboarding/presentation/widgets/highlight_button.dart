import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class HighlightButton extends StatefulWidget {
  final String buttonLabel;
  final VoidCallback onButtonPressed;
  final bool buttonActive;

  const HighlightButton(
      {super.key,
      required this.buttonLabel,
      required this.onButtonPressed,
      required this.buttonActive});

  @override
  State<HighlightButton> createState() => _HighlightButtonState();
}

class _HighlightButtonState extends State<HighlightButton> {
  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
      child: SizedBox(
        width: double.infinity,
        height: 64,
        child: ElevatedButton(
          onPressed: widget.buttonActive ? widget.onButtonPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                widget.buttonActive ? Color(0xFF1C1C1C) : Colors.grey[400],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32.0),
            ),
            elevation: 0,
            disabledBackgroundColor: Colors.grey[400],
            disabledForegroundColor: Colors.white70,
          ),
          child: Text(
            widget.buttonLabel,
            style: TextStyle(
              fontSize: context.responsive.fontSize(18, min: 13, max: 20),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
