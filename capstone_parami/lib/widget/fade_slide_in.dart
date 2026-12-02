import 'package:flutter/material.dart';

/// Fades + slides its child up when it first appears.
/// Give each item a growing [index] for a staggered entrance.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;
  final double dy;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.dy = 16,
  });

  @override
  Widget build(BuildContext context) {
    final delayMs = (index > 12 ? 12 : index) * 45;
    final totalMs = 380 + delayMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(delayMs / totalMs, 1.0, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * dy),
          child: child,
        ),
      ),
    );
  }
}