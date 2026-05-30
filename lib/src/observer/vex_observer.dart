import '../../vex_router.dart' show VexRoute;
import '../core/vex_route.dart' show VexRoute;
import '../core/vex_route_info.dart';

/// Observe navigation events globally.
///
/// ```dart
/// class AnalyticsObserver extends VexObserver {
///   @override
///   void onNavigate(VexRouteInfo from, VexRouteInfo to) {
///     Analytics.screen(to.name);
///   }
/// }
/// ```
abstract class VexObserver {
  const VexObserver();

  /// Called after every navigation event.
  void onNavigate(VexRouteInfo? from, VexRouteInfo to) {}

  /// Called when the user navigates back.
  void onPop(VexRouteInfo popped, VexRouteInfo? revealed) {}

  /// Called when a guard blocks or redirects navigation.
  void onGuardBlocked(VexRouteInfo attempted, String reason) {}

  /// Called when a redirect occurs (guard or [VexRoute.redirect]).
  void onRedirect(VexRouteInfo from, String toName) {}

  /// Called when a deep link is received.
  void onDeepLink(Uri uri) {}
}

/// A no-op observer useful as a base class.
class VexNopObserver extends VexObserver {
  const VexNopObserver();
}
