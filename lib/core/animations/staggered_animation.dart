import 'package:flutter/material.dart';

import 'slide_animation.dart';
import '../constants/app_durations.dart';

class StaggeredAnimation extends StatelessWidget {
  final int index;
  final Widget child;
  final SlideDirection direction;
  final Duration baseDelay;
  final Duration duration;

  const StaggeredAnimation({
    super.key,
    required this.index,
    required this.child,
    this.direction = SlideDirection.bottomToTop,
    this.baseDelay = Duration.zero,
    this.duration = AppDurations.medium,
  });

  @override
  Widget build(BuildContext context) {
    final delay = baseDelay +
        Duration(milliseconds: index * 60);

    return SlideAnimation(
      duration: duration,
      delay: delay,
      direction: direction,
      offsetValue: 20,
      child: child,
    );
  }
}