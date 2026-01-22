import 'package:flutter/material.dart';

/// Animated number ticker widget that rolls/animates between values
/// like an odometer or ticker display
class AnimatedNumberTicker extends StatefulWidget {
  final double value;
  final TextStyle? style;
  final Duration duration;
  final String? suffix;

  const AnimatedNumberTicker({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 500),
    this.suffix,
  });

  @override
  State<AnimatedNumberTicker> createState() => _AnimatedNumberTickerState();
}

class _AnimatedNumberTickerState extends State<AnimatedNumberTicker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _previousValue = 0;

  @override
  void initState() {
    super.initState();
    _previousValue = widget.value;
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: _previousValue,
      end: widget.value,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void didUpdateWidget(AnimatedNumberTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _previousValue = oldWidget.value;
      _animation = Tween<double>(
        begin: _previousValue,
        end: widget.value,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final displayValue = _animation.value.toInt();
        return Text(
          '${displayValue}${widget.suffix ?? ''}',
          style: widget.style,
        );
      },
    );
  }
}
