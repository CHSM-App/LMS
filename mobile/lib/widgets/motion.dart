import 'package:flutter/material.dart';

/// Fades in and rises a few pixels once, when first built. [index] staggers lists (40ms per item, capped).
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    // shortcut: plays on first build only, so a refreshed list does not replay; fine for a dashboard.
    if (MediaQuery.of(context).disableAnimations) return child;
    final delay = Duration(milliseconds: 40 * index.clamp(0, 8));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380) + delay,
      curve: Interval(delay.inMilliseconds / (380 + delay.inMilliseconds), 1, curve: Curves.easeOutCubic),
      builder: (_, t, c) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: c)),
      child: child,
    );
  }
}
