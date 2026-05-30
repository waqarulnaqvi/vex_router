import '../core/vex_route_info.dart';

/// Result returned by a [VexGuard].
sealed class VexGuardResult {
  const VexGuardResult();
}

/// Allow navigation to proceed.
final class VexGuardAllow extends VexGuardResult {
  const VexGuardAllow();
}

/// Redirect to a different named route.
final class VexGuardRedirect extends VexGuardResult {
  const VexGuardRedirect(this.routeName, {this.extra});
  final String routeName;
  final Object? extra;
}

/// Redirect to a path string (e.g. `/login?from=/profile`).
final class VexGuardRedirectPath extends VexGuardResult {
  const VexGuardRedirectPath(this.path);
  final String path;
}

/// Block navigation entirely (show nothing / stay put).
final class VexGuardBlock extends VexGuardResult {
  const VexGuardBlock({this.reason});
  final String? reason;
}

/// Implement this interface to intercept navigation.
///
/// ```dart
/// class AuthGuard extends VexGuard {
///   @override
///   Future<VexGuardResult> canNavigate(VexRouteInfo to) async {
///     if (AuthService.isLoggedIn) return const VexGuardAllow();
///     return const VexGuardRedirect('login');
///   }
/// }
/// ```
abstract class VexGuard {
  const VexGuard();

  /// Called before navigation to [to] is committed.
  ///
  /// Return [VexGuardAllow] to proceed, [VexGuardRedirect] to go elsewhere,
  /// or [VexGuardBlock] to cancel.
  Future<VexGuardResult> canNavigate(VexRouteInfo to);
}
