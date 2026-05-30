import '../core/vex_route_info.dart';
import 'vex_guard.dart';

/// A ready-to-use authentication guard.
///
/// ```dart
/// VexAuthGuard(
///   isAuthenticated: () => AuthService.isLoggedIn,
///   loginRoute: 'login',
/// )
/// ```
class VexAuthGuard extends VexGuard {
  const VexAuthGuard({
    required this.isAuthenticated,
    required this.loginRoute,
    this.excludedRoutes = const [],
  });

  /// Returns `true` if the user is currently authenticated.
  final bool Function() isAuthenticated;

  /// Named route to redirect to when not authenticated.
  final String loginRoute;

  /// Routes that bypass this guard (e.g. onboarding, terms).
  final List<String> excludedRoutes;

  @override
  Future<VexGuardResult> canNavigate(VexRouteInfo to) async {
    if (excludedRoutes.contains(to.name)) {
      return const VexGuardAllow();
    }
    if (isAuthenticated()) {
      return const VexGuardAllow();
    }
    return VexGuardRedirect(loginRoute, extra: to);
  }
}
