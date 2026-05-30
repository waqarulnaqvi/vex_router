
import 'package:flutter/material.dart';

import '../binding/vex_controller_scope.dart';
import '../guards/vex_guard.dart';
import '../observer/vex_observer.dart';
import '../transitions/vex_transition_type.dart';
import 'vex_navigator.dart';
import 'vex_page.dart';
import 'vex_route.dart';
import 'vex_route_info.dart';

// ─────────────────────────────────────────────────────────────────────────────
// VexRouter
// ─────────────────────────────────────────────────────────────────────────────

/// The root router. Use [config] with [MaterialApp.router].
///
/// ```dart
/// final _router = VexRouter(
///   initialRoute: 'home',
///   routes: [
///     VexRoute(name: 'home',    path: '/home',        builder: (_) => HomeScreen()),
///     VexRoute(name: 'profile', path: '/profile/:id', builder: (i) => ProfileScreen(id: i.requireParam('id'))),
///     VexRoute(name: 'login',   path: '/login',       builder: (_) => LoginScreen()),
///   ],
///   guards: [AuthGuard()],
/// );
///
/// @override
/// Widget build(BuildContext context) => MaterialApp.router(
///   routerConfig: _router.config,
/// );
/// ```
class VexRouter {
  VexRouter({
    required this.initialRoute,
    required this.routes,
    this.guards = const [],
    this.observers = const [],
    this.defaultTransition = VexTransitionType.material,
    this.defaultTransitionDuration = const Duration(milliseconds: 300),
    this.errorBuilder,
    this.notFoundBuilder,
    GlobalKey<NavigatorState>? navigatorKey,
  }) {
    _navKey = navigatorKey ?? GlobalKey<NavigatorState>(debugLabel: 'VexRoot');
    _buildFlatTree(routes, '');
    _delegate = _VexDelegate(router: this, navKey: _navKey);
    _parser = _VexParser();
    _config = RouterConfig(
      routerDelegate: _delegate,
      routeInformationParser: _parser,
      routeInformationProvider: PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(
          uri: Uri.parse(_flatTree[initialRoute]?.path ?? '/'),
        ),
      ),
    );
    _navigator = VexNavigator.internal(
      navigatorKey: _navKey,
      routeTree: _flatTree,
    );
    VexNavigator.setRoot(_navigator);
  }

  // ── Public ────────────────────────────────────────────────────────────────
  final String initialRoute;
  final List<VexRoute> routes;
  final List<VexGuard> guards;
  final List<VexObserver> observers;
  final VexTransitionType defaultTransition;
  final Duration defaultTransitionDuration;
  final Widget Function(Object error, VexRouteInfo info)? errorBuilder;
  final Widget Function(String path)? notFoundBuilder;

  // ── Internal ──────────────────────────────────────────────────────────────
  late final GlobalKey<NavigatorState> _navKey;
  late final _VexDelegate _delegate;
  late final _VexParser _parser;
  late final RouterConfig<RouteState> _config;
  late final VexNavigator _navigator;
  final Map<String, VexRouteEntry> _flatTree = {};

  void _buildFlatTree(List<VexRoute> list, String prefix) {
    for (final r in list) {
      final full = _join(prefix, r.path);
      _flatTree[r.name] = VexRouteEntry(
        path: full,
        build: (info) => _buildWidget(r, info),
      );
      if (r.children.isNotEmpty) {
        _buildFlatTree(r.children, full);
      }
    }
  }

  static String _join(String prefix, String segment) {
    if (prefix.isEmpty) {
      return segment.startsWith('/') ? segment : '/$segment';
    }
    final p = prefix.endsWith('/') ? prefix.substring(0, prefix.length - 1) : prefix;
    final s = segment.startsWith('/') ? segment : '/$segment';
    return '$p$s';
  }

  /// The [RouterConfig] to pass to [MaterialApp.router].
  RouterConfig<RouteState> get config => _config;

  /// Programmatic navigation API — no BuildContext required.
  VexNavigator get navigator => _navigator;

  // ── Guard evaluation ──────────────────────────────────────────────────────

  // Future<VexGuardResult> _runGuards(
  //     VexRoute route, VexRouteInfo info) async {
  //   for (final g in [...guards, ...route.guards]) {
  //     final r = await g.canNavigate(info);
  //     if (r is! VexGuardAllow) {
  //       return r;
  //     }
  //   }
  //   return const VexGuardAllow();
  // }

  // ── Path matching ─────────────────────────────────────────────────────────

  _RouteMatch? _match(String uriString) {
    final uri = Uri.parse(uriString);
    final query = Map<String, String>.from(uri.queryParameters);
    for (final e in _flatTree.entries) {
      final extracted = <String, String>{};
      if (_matchPath(e.value.path, uri.path, extracted)) {
        return _RouteMatch(
          entry: e.value,
          name: e.key,
          pathParams: extracted,
          queryParams: query,
          uri: uri,
        );
      }
    }
    return null;
  }

  static bool _matchPath(
      String template, String actual, Map<String, String> out) {
    final tp = template.split('/').where((s) => s.isNotEmpty).toList();
    final ap = actual.split('/').where((s) => s.isNotEmpty).toList();
    if (tp.length != ap.length) {
      return false;
    }
    for (var i = 0; i < tp.length; i++) {
      if (tp[i].startsWith(':')) {
        out[tp[i].substring(1)] = Uri.decodeComponent(ap[i]);
      } else if (tp[i] != ap[i]) {
        return false;
      }
    }
    return true;
  }

  // ── Widget construction ───────────────────────────────────────────────────

  Widget _buildWidget(VexRoute route, VexRouteInfo info) {
    Widget w;
    try {
      w = route.builder(info);
    } catch (e) {
      w = errorBuilder != null
          ? errorBuilder!(e, info)
          : _ErrorScreen(error: e, info: info);
    }
    if (route.binding != null) {
      w = VexControllerScope(binding: route.binding!, child: w);
    }
    return w;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// RouterDelegate
// ─────────────────────────────────────────────────────────────────────────────

class _VexDelegate extends RouterDelegate<RouteState>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<RouteState> {
  _VexDelegate({required this.router, required this.navKey});

  final VexRouter router;

  final GlobalKey<NavigatorState> navKey;

  @override
  GlobalKey<NavigatorState> get navigatorKey => navKey;

  RouteState _state = const RouteState('/');

  @override
  RouteState get currentConfiguration => _state;

  @override
  Future<void> setNewRoutePath(RouteState state) async {
    _state = state;
    notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    final match = router._match(_state.path);

    if (match == null) {
      return VexNavigatorScope(
        navigator: router._navigator,
        child: Navigator(
          key: navKey,
          pages: [
            MaterialPage<void>(
              child: router.notFoundBuilder != null
                  ? router.notFoundBuilder!(_state.path)
                  : _NotFoundScreen(path: _state.path),
            ),
          ],
          onDidRemovePage: (_) {},
        ),
      );
    }

    final info = VexRouteInfo(
      name: match.name,
      path: match.entry.path,
      pathParams: match.pathParams,
      queryParams: match.queryParams,
      uri: match.uri,
    );

    final r = _findRoute(match.name)!;
    final transition = r.transition ?? router.defaultTransition;

    final page = VexPage<void>(
      routeInfo: info,
      name: info.path,
      key: ValueKey('${match.name}${match.pathParams}'),
      transitionType: transition,
      transitionDuration:
          r.transitionDuration ?? router.defaultTransitionDuration,
      reverseTransitionDuration:
          r.reverseTransitionDuration ?? router.defaultTransitionDuration,
      customTransitionBuilder: r.customTransitionBuilder,
      fullscreenDialog: r.fullscreenDialog,
      maintainState: r.maintainState,
      opaque: r.opaque,
      child: match.entry.build(info),
    );

    return VexNavigatorScope(
      navigator: router._navigator,
      child: Navigator(
        key: navKey,
        pages: [page],
        onDidRemovePage: (_) {},
        observers: router.observers
            .map(_ObserverAdapter.new)
            .toList(),
      ),
    );
  }

  VexRoute? _findRoute(String name) {
    VexRoute? walk(List<VexRoute> list) {
      for (final r in list) {
        if (r.name == name) {
          return r;
        }
        final c = walk(r.children);
        if (c != null) {
          return c;
        }
      }
      return null;
    }
    return walk(router.routes);
  }

  @override
  Future<bool> popRoute() async {
    final nav = navKey.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return true;
    }
    return false;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// RouteInformationParser
// ─────────────────────────────────────────────────────────────────────────────

class _VexParser extends RouteInformationParser<RouteState> {
  @override
  Future<RouteState> parseRouteInformation(
      RouteInformation info) async {
    final s = info.uri.toString();
    return RouteState(s.isEmpty ? '/' : s);
  }

  @override
  RouteInformation? restoreRouteInformation(RouteState state) =>
      RouteInformation(uri: Uri.parse(state.path));
}

// ─────────────────────────────────────────────────────────────────────────────
// Observer adapter
// ─────────────────────────────────────────────────────────────────────────────

class _ObserverAdapter extends NavigatorObserver {
  _ObserverAdapter(this.obs);
  final VexObserver obs;

  VexRouteInfo? _info(Route<dynamic>? r) =>
      r?.settings.arguments is VexRouteInfo
          ? r!.settings.arguments as VexRouteInfo
          : null;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? prev) {
    final to = _info(route);
    if (to != null) {
      obs.onNavigate(_info(prev), to);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? prev) {
    final popped = _info(route);
    if (popped != null) {
      obs.onPop(popped, _info(prev));
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Internal data models
// ─────────────────────────────────────────────────────────────────────────────

class RouteState {
  const RouteState(this.path);
  final String path;
}

class _RouteMatch {
  const _RouteMatch({
    required this.entry,
    required this.name,
    required this.pathParams,
    required this.queryParams,
    required this.uri,
  });
  final VexRouteEntry entry;
  final String name;
  final Map<String, String> pathParams;
  final Map<String, String> queryParams;
  final Uri uri;
}

// ─────────────────────────────────────────────────────────────────────────────
// Default screens
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.error, required this.info});
  final Object error;
  final VexRouteInfo info;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF1F2),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 56, color: Color(0xFFDC2626)),
                const SizedBox(height: 16),
                const Text('Route Error',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF991B1B))),
                const SizedBox(height: 8),
                Text('Route: ${info.name}\n$error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF7F1D1D))),
              ],
            ),
          ),
        ),
      );
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen({required this.path});
  final String path;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('404',
                  style: TextStyle(fontSize: 72, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('No route matched "$path"',
                  style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      );
}
