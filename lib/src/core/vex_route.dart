import 'package:flutter/widgets.dart';

import '../../vex_router.dart' show VexRouter;
import '../binding/vex_binding.dart';
import '../guards/vex_guard.dart';
import '../transitions/vex_transition_type.dart';
// import 'vex_navigator.dart' show VexNavigator;
import 'vex_route_info.dart';
// import 'vex_router.dart' show VexRouter;

/// Defines a single route in the VexRouter tree.
///
/// ```dart
/// VexRoute(
///   name: 'home',
///   path: '/home',
///   builder: (info) => HomeScreen(),
/// )
/// ```
///
/// With children (nested / shell navigation):
/// ```dart
/// VexRoute(
///   name: 'dashboard',
///   path: '/dashboard',
///   builder: (info) => DashboardShell(),
///   children: [
///     VexRoute(name: 'feed',     path: 'feed',     builder: (_) => FeedScreen()),
///     VexRoute(name: 'profile',  path: 'profile',  builder: (_) => ProfileScreen()),
///   ],
/// )
/// ```
class VexRoute {
  const VexRoute({
    required this.name,
    required this.path,
    required this.builder,
    this.children = const [],
    this.guards = const [],
    this.binding,
    this.transition,
    this.transitionDuration,
    this.reverseTransitionDuration,
    this.customTransitionBuilder,
    this.redirect,
    this.fullscreenDialog = false,
    this.maintainState = true,
    this.opaque = true,
    this.pageTitle,
    this.restorationId,
  });

  /// Unique name for this route. Used with VexNavigator.pushNamed.
  final String name;

  /// URL path segment. Use `:param` for path parameters.
  ///
  /// Examples: `/home`, `/user/:id`, `/user/:id/posts/:postId`
  final String path;

  /// Builds the screen widget for this route.
  final Widget Function(VexRouteInfo info) builder;

  /// Child routes rendered within this route (nested navigation).
  final List<VexRoute> children;

  /// Guards evaluated before this route is shown.
  ///
  /// Guards are evaluated in order; the first non-Allow result wins.
  final List<VexGuard> guards;

  /// Controller / dependency binding for this route.
  final VexBinding? binding;

  /// Page transition override. Inherits from [VexRouter.defaultTransition] if null.
  final VexTransitionType? transition;

  /// Entrance animation duration override.
  final Duration? transitionDuration;

  /// Exit animation duration override.
  final Duration? reverseTransitionDuration;

  /// Custom transition builder. Only used when [transition] is
  /// [VexTransitionType.custom].
  final Widget Function(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  )? customTransitionBuilder;

  /// Declarative redirect: evaluated on every navigation attempt to this route.
  ///
  /// Return a route name to redirect, or `null` to allow.
  ///
  /// ```dart
  /// redirect: (info) => AuthService.isLoggedIn ? null : 'login',
  /// ```
  final String? Function(VexRouteInfo info)? redirect;

  /// Whether to present as a fullscreen dialog (modal).
  final bool fullscreenDialog;

  /// Whether to keep the route's state when covered by another route.
  final bool maintainState;

  /// Whether the route is opaque (hides routes beneath it).
  final bool opaque;

  /// Document/tab title used on web.
  final String? pageTitle;

  /// Restoration ID for state restoration.
  final String? restorationId;

  // ── Path matching ─────────────────────────────────────────────────────────

  static final _paramPattern = RegExp(r':([a-zA-Z_][a-zA-Z0-9_]*)');

  /// Returns `true` if [segment] matches this route's path segment and
  /// populates [extracted] with path parameters.
  bool matchSegment(String segment, Map<String, String> extracted) {
    final pathParts = _normalisedPath.split('/');
    final segmentParts = segment.split('/');

    if (pathParts.length != segmentParts.length) {
      return false;
    }

    for (var i = 0; i < pathParts.length; i++) {
      final pp = pathParts[i];
      final sp = segmentParts[i];
      if (pp.startsWith(':')) {
        extracted[pp.substring(1)] = Uri.decodeComponent(sp);
      } else if (pp != sp) {
        return false;
      }
    }
    return true;
  }

  /// Builds the full path by substituting [params].
  String buildPath(Map<String, String> params) {
    var result = path;
    for (final m in _paramPattern.allMatches(path)) {
      final key = m.group(1)!;
      final val = params[key];
      if (val != null) {
        result = result.replaceFirst(':$key', val);
      }
    }
    return result;
  }

  String get _normalisedPath =>
      path.startsWith('/') ? path.substring(1) : path;

  /// All named parameters declared in [path].
  List<String> get paramNames =>
      _paramPattern.allMatches(path).map((m) => m.group(1)!).toList();

  @override
  String toString() => 'VexRoute(name: $name, path: $path)';
}
