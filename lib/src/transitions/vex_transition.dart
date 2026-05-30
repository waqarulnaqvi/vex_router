import 'package:flutter/material.dart';
import 'vex_transition_type.dart';

/// Applies a [VexTransitionType] to a page widget.
class VexTransition {
  const VexTransition._();

  /// Wrap [child] in the appropriate transition widget.
  static Widget build({
    required VexTransitionType type,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
    required Widget child,
    Widget Function(
      BuildContext,
      Animation<double>,
      Animation<double>,
      Widget,
    )?
        customBuilder,
  }) {
    if (type == VexTransitionType.custom && customBuilder != null) {
      return Builder(
        builder: (ctx) => customBuilder(ctx, animation, secondaryAnimation, child),
      );
    }

    switch (type) {
      case VexTransitionType.fade:
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
          child: child,
        );

      case VexTransitionType.scale:
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );

      case VexTransitionType.slideUp:
        return SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        );

      case VexTransitionType.slideLeft:
        return SlideTransition(
          position: Tween(begin: const Offset(-1, 0), end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        );

      case VexTransitionType.slideRight:
        return SlideTransition(
          position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        );

      case VexTransitionType.rotation:
        return RotationTransition(
          turns: Tween(begin: 0.5, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: FadeTransition(opacity: animation, child: child),
        );

      case VexTransitionType.size:
        return Align(
          child: SizeTransition(
            sizeFactor: CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic),
            child: child,
          ),
        );

      case VexTransitionType.none:
        return child;

      case VexTransitionType.cupertino:
        return SlideTransition(
          position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: const Cubic(0.25, 0.46, 0.45, 0.94),
            ),
          ),
          child: child,
        );

      case VexTransitionType.material:
      case VexTransitionType.custom:
      return FadeTransition(opacity: animation, child: child);
    }
  }
}
