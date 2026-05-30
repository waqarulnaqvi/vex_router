import 'package:flutter/widgets.dart';
import '../core/vex_navigator.dart';
import '../core/vex_route_info.dart';
import '../utils/vex_result.dart';

/// Convenience extensions on [BuildContext].
extension VexContextExtensions on BuildContext {
  /// Access the nearest [VexNavigator].
  VexNavigator get vex => VexNavigator.of(this);

  /// Current route info from the nearest navigator.
  VexRouteInfo? get currentRoute => VexNavigator.of(this).currentRoute;

  /// Push a named route.
  Future<VexResult<T>> vexPush<T>(
    String name, {
    Map<String, String> params = const {},
    Map<String, String> query = const {},
    Object? extra,
  }) =>
      VexNavigator.of(this).push<T>(
        name,
        params: params,
        query: query,
        extra: extra,
      );

  /// Pop the current route.
  void vexPop<T>([T? result]) => VexNavigator.of(this).pop<T>(result);

  /// Replace the current route.
  Future<VexResult<T>> vexReplace<T>(
    String name, {
    Map<String, String> params = const {},
    Object? extra,
  }) =>
      VexNavigator.of(this).replace<T>(name, params: params, extra: extra);

  /// Push and clear the entire stack.
  Future<void> vexPushAndClear(
    String name, {
    Map<String, String> params = const {},
    Object? extra,
  }) =>
      VexNavigator.of(this)
          .pushAndClearStack(name, params: params, extra: extra);

  /// Navigate by raw URL path.
  Future<void> vexPushPath(String path) =>
      VexNavigator.of(this).pushPath(path);
}

/// Convenience extensions on [String] for semantic route names.
///
/// ```dart
/// 'profile'.vexPush(context, params: {'id': '42'});
/// ```
extension VexStringRouteExtensions on String {
  /// Push this route name.
  Future<VexResult<T>> vexPush<T>(
    BuildContext context, {
    Map<String, String> params = const {},
    Map<String, String> query = const {},
    Object? extra,
  }) =>
      VexNavigator.of(context).push<T>(
        this,
        params: params,
        query: query,
        extra: extra,
      );

  /// Replace with this route name.
  Future<VexResult<T>> vexReplace<T>(
    BuildContext context, {
    Map<String, String> params = const {},
    Object? extra,
  }) =>
      VexNavigator.of(context).replace<T>(this, params: params, extra: extra);

  /// Push this route and clear the stack.
  Future<void> vexPushAndClear(
    BuildContext context, {
    Map<String, String> params = const {},
    Object? extra,
  }) =>
      VexNavigator.of(context)
          .pushAndClearStack(this, params: params, extra: extra);
}
