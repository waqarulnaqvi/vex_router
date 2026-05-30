import 'package:flutter/material.dart';

import '../transitions/vex_transition.dart';
import '../transitions/vex_transition_type.dart';
import 'vex_route_info.dart';

/// A Navigation 2.0 [Page] that powers VexRouter's declarative page stack.
///
/// Each [VexPage] represents one entry in the navigator's history.
class VexPage<T> extends Page<T> {
  const VexPage({
    required this.routeInfo,
    required this.child,
    this.transitionType = VexTransitionType.material,
    this.transitionDuration = const Duration(milliseconds: 300),
    this.reverseTransitionDuration = const Duration(milliseconds: 250),
    this.customTransitionBuilder,
    this.fullscreenDialog = false,
    this.maintainState = true,
    this.opaque = true,
    super.name,
    super.key,
    super.arguments,
    super.restorationId,
  });

  final VexRouteInfo routeInfo;
  final Widget child;
  final VexTransitionType transitionType;
  final Duration transitionDuration;
  final Duration reverseTransitionDuration;
  final Widget Function(
    BuildContext,
    Animation<double>,
    Animation<double>,
    Widget,
  )? customTransitionBuilder;
  final bool fullscreenDialog;
  final bool maintainState;
  final bool opaque;

  @override
  Route<T> createRoute(BuildContext context) {
    if (transitionType == VexTransitionType.material) {
      return MaterialPageRoute<T>(
        settings: this,
        fullscreenDialog: fullscreenDialog,
        maintainState: maintainState,
        builder: (_) => child,
      );
    }
    if (transitionType == VexTransitionType.cupertino) {
      return _buildCustomRoute(context);
    }
    return _buildCustomRoute(context);
  }

  Route<T> _buildCustomRoute(BuildContext context) {
    return PageRouteBuilder<T>(
      settings: this,
      fullscreenDialog: fullscreenDialog,
      maintainState: maintainState,
      opaque: opaque,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: reverseTransitionDuration,
      pageBuilder: (_, __, ___) => child,
      transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
        return VexTransition.build(
          type: transitionType,
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
          customBuilder: customTransitionBuilder,
        );
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is VexPage &&
      other.routeInfo.name == routeInfo.name &&
      other.routeInfo.pathParams == routeInfo.pathParams;

  @override
  int get hashCode => Object.hash(routeInfo.name, routeInfo.pathParams);
}
