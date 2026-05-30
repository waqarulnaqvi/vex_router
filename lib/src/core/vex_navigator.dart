// CHANGED: Import material package instead of widgets to get dialogs and bottom sheets
import 'package:flutter/material.dart';
import '../core/vex_route_info.dart';
import '../utils/vex_result.dart';

/// Programmatic navigation API.
///
/// Obtain via [VexNavigator.of(context)] inside widgets,
/// or [VexNavigator.root] anywhere (controllers, services, etc.).
class VexNavigator {
  VexNavigator.internal({
    required GlobalKey<NavigatorState> navigatorKey,
    required this.routeTree,
  }) : _navigatorKey = navigatorKey;

  final GlobalKey<NavigatorState> _navigatorKey;

  /// Flat name→path map used for lookups.
  final Map<String, VexRouteEntry> routeTree;

  // ── Singleton root navigator ──────────────────────────────────────────────

  static VexNavigator? _root;

  /// Global navigator — no BuildContext required.
  static VexNavigator get root {
    assert(
    _root != null,
    'VexNavigator.root accessed before VexRouter.init() was called.',
    );
    return _root!;
  }

  // ignore: use_setters_to_change_properties
  static void setRoot(VexNavigator nav) => _root = nav;

  // ── Context accessor ──────────────────────────────────────────────────────

  /// Obtain the nearest [VexNavigator] from [context].
  static VexNavigator of(BuildContext context) {
    final scope =
    context.dependOnInheritedWidgetOfExactType<VexNavigatorScope>();
    assert(scope != null,
    'VexNavigator.of() called outside a VexRouter widget tree.');
    return scope!.navigator;
  }

  /// Obtain without subscribing (maybeOf returns null if absent).
  static VexNavigator? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<VexNavigatorScope>()?.navigator;

  // ── Current route ─────────────────────────────────────────────────────────

  VexRouteInfo? get currentRoute =>
      _history.isEmpty ? null : _history.last;

  List<VexRouteInfo> get history => List.unmodifiable(_history);
  final List<VexRouteInfo> _history = [];

  NavigatorState? get _nav => _navigatorKey.currentState;

  // ── Push ──────────────────────────────────────────────────────────────────

  /// Push a route by [name].
  Future<VexResult<T>> push<T>(
      String name, {
        Map<String, String> params = const {},
        Map<String, String> query = const {},
        Object? extra,
      }) async {
    final info = _buildInfo(name, params, query, extra);
    final raw = await _nav?.pushNamed<T>(_toPath(info), arguments: info);
    if (raw == null) {
      return const VexCancelled();
    }
    return VexOk(raw);
  }

  /// Push and remove every existing route.
  Future<void> pushAndClearStack(
      String name, {
        Map<String, String> params = const {},
        Map<String, String> query = const {},
        Object? extra,
      }) async {
    final info = _buildInfo(name, params, query, extra);
    await _nav?.pushNamedAndRemoveUntil<void>(
      _toPath(info),
          (_) => false,
      arguments: info,
    );
  }

  /// Push and remove routes until [untilName] is on top.
  Future<void> pushAndRemoveUntil(
      String name,
      String untilName, {
        Map<String, String> params = const {},
        Object? extra,
      }) async {
    final info = _buildInfo(name, params, {}, extra);
    await _nav?.pushNamedAndRemoveUntil<void>(
      _toPath(info),
          (r) => r.settings.name == untilName,
      arguments: info,
    );
  }

  /// Replace the current route with [name].
  Future<VexResult<T>> replace<T>(
      String name, {
        Map<String, String> params = const {},
        Map<String, String> query = const {},
        Object? extra,
      }) async {
    final info = _buildInfo(name, params, query, extra);
    final raw = await _nav
        ?.pushReplacementNamed<T, void>(_toPath(info), arguments: info);
    if (raw == null) {
      return const VexCancelled();
    }
    return VexOk(raw);
  }

  // ── Pop ───────────────────────────────────────────────────────────────────

  void pop<T>([T? result]) => _nav?.pop<T>(result);

  void popUntil(String name) =>
      _nav?.popUntil((r) => r.settings.name == name);

  void popToRoot() => _nav?.popUntil((r) => r.isFirst);

  bool get canPop => _nav?.canPop() ?? false;

  Future<bool> maybePop() => _nav?.maybePop() ?? Future.value(false);

  // ── URL navigation ────────────────────────────────────────────────────────

  /// Navigate by raw URL string, e.g. `/user/42?tab=posts`.
  Future<void> pushPath(String path) async {
    final uri = Uri.parse(path);
    final query = Map<String, String>.from(uri.queryParameters);

    for (final e in routeTree.entries) {
      final extracted = <String, String>{};
      if (_matchPath(e.value.path, uri.path, extracted)) {
        final info = VexRouteInfo(
          name: e.key,
          path: e.value.path,
          pathParams: extracted,
          queryParams: query,
          uri: uri,
        );
        await _nav?.pushNamed<void>(_toPath(info), arguments: info);
        return;
      }
    }
    assert(false, 'VexRouter: no route matched path "$path".');
  }

  // ── Bottom sheet & dialog ─────────────────────────────────────────────────

  Future<Object> showBottomSheet<T>(
      String name, {
        Map<String, String> params = const {},
        Object? extra,
        bool isDismissible = true,
        bool enableDrag = true,
        bool isScrollControlled = true,
      }) async
  {
    final ctx = _navigatorKey.currentContext;
    if (ctx == null) {
      return const VexCancelled();
    }
    final entry = routeTree[name];
    assert(entry != null, 'VexRouter: no route named "$name".');
    if (entry == null) {
      return const VexCancelled();
    }
    final info = _buildInfo(name, params, {}, extra);

    // Now correctly resolves to Material's showModalBottomSheet implementation
    final result = await showModalBottomSheet<T>(
      context: ctx,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: isScrollControlled,
      builder: (_) => entry.build(info),
    );
    return result == null ? const VexCancelled() : VexOk(result);
  }

  Future<Object> showDialog<T>(
      String name, {
        Map<String, String> params = const {},
        Object? extra,
        bool barrierDismissible = true,
      }) async
  {
    final ctx = _navigatorKey.currentContext;
    if (ctx == null) {
      return const VexCancelled();
    }
    final entry = routeTree[name];
    assert(entry != null, 'VexRouter: no route named "$name".');
    if (entry == null) {
      return const VexCancelled();
    }
    final info = _buildInfo(name, params, {}, extra);

    // Now correctly resolves to Material's showAdaptiveDialog implementation
    final result = await showAdaptiveDialog<T>(
      context: ctx,
      barrierDismissible: barrierDismissible,
      builder: (_) => entry.build(info),
    );
    return result == null ? const VexCancelled() : VexOk(result);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  VexRouteInfo _buildInfo(
      String name,
      Map<String, String> params,
      Map<String, String> query,
      Object? extra,
      ) {
    final entry = routeTree[name];
    assert(entry != null, 'VexRouter: no route named "$name".');
    return VexRouteInfo(
      name: name,
      path: entry?.path ?? '/$name',
      pathParams: params,
      queryParams: query,
      extra: extra,
    );
  }

  String _toPath(VexRouteInfo info) {
    var p = info.path;
    for (final kv in info.pathParams.entries) {
      p = p.replaceFirst(':${kv.key}', kv.value);
    }
    if (info.queryParams.isNotEmpty) {
      final q = info.queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      p = '$p?$q';
    }
    return p;
  }

  bool _matchPath(
      String template,
      String actual,
      Map<String, String> extracted,
      ) {
    final tParts = template.split('/').where((s) => s.isNotEmpty).toList();
    final aParts = actual.split('/').where((s) => s.isNotEmpty).toList();
    if (tParts.length != aParts.length) {
      return false;
    }
    for (var i = 0; i < tParts.length; i++) {
      if (tParts[i].startsWith(':')) {
        extracted[tParts[i].substring(1)] = Uri.decodeComponent(aParts[i]);
      } else if (tParts[i] != aParts[i]) {
        return false;
      }
    }
    return true;
  }
}

class VexRouteEntry {
  const VexRouteEntry({required this.path, required this.build});
  final String path;
  final Widget Function(VexRouteInfo) build;
}

class VexNavigatorScope extends InheritedWidget {
  const VexNavigatorScope({
    super.key,
    required this.navigator,
    required super.child,
  });

  final VexNavigator navigator;

  @override
  bool updateShouldNotify(VexNavigatorScope old) =>
      old.navigator != navigator;
}