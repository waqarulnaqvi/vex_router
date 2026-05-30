

/// Carries all information about the current route — path params, query params,
/// extra data, and the full URI — without requiring code generation.
///
/// Accessible anywhere via [VexNavigator.of(context).currentRoute].
class VexRouteInfo {
  const VexRouteInfo({
    required this.path,
    required this.name,
    this.pathParams = const {},
    this.queryParams = const {},
    this.extra,
    this.uri,
  });

  /// The matched path template, e.g. `/user/:id`.
  final String path;

  /// The symbolic name for this route, e.g. `userProfile`.
  final String name;

  /// Path parameters extracted from the URL, e.g. `{'id': '42'}`.
  final Map<String, String> pathParams;

  /// Query parameters from the URL, e.g. `{'tab': 'settings'}`.
  final Map<String, String> queryParams;

  /// Arbitrary in-memory object passed during programmatic navigation.
  /// Not serialised — only available within the same app session.
  final Object? extra;

  /// The full URI as parsed from the URL bar / deep link.
  final Uri? uri;

  // ── Typed accessors ───────────────────────────────────────────────────────

  /// Returns a path param as [String], throwing if absent.
  String requireParam(String key) {
    final v = pathParams[key];
    if (v == null) {
      throw VexRouteParamError(key, 'pathParams');
    }
    return v;
  }

  /// Returns a path param as [int], throwing if absent or non-numeric.
  int requireIntParam(String key) {
    final v = requireParam(key);
    return int.parse(v);
  }

  /// Returns a path param as [String] or null.
  String? param(String key) => pathParams[key];

  /// Returns a query param as [String] or null.
  String? query(String key) => queryParams[key];

  /// Returns a query param as [String], throwing if absent.
  String requireQuery(String key) {
    final v = queryParams[key];
    if (v == null) {
      throw VexRouteParamError(key, 'queryParams');
    }
    return v;
  }

  /// Returns a query param as [bool] (`'true'` / `'1'` → `true`).
  bool queryBool(String key, {bool fallback = false}) {
    final v = queryParams[key];
    if (v == null) {
      return fallback;
    }
    return v == 'true' || v == '1';
  }

  /// Cast [extra] to [T]. Throws if the cast fails.
  T requireExtra<T>() {
    if (extra is T) {
      return extra as T;
    }
    throw VexRouteParamError('extra', 'extra (expected $T, got ${extra.runtimeType})');
  }

  /// Cast [extra] to [T] or return null.
  T? extraAs<T>() => extra is T ? extra as T : null;

  VexRouteInfo copyWith({
    String? path,
    String? name,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
    Object? extra,
    Uri? uri,
  }) {
    return VexRouteInfo(
      path: path ?? this.path,
      name: name ?? this.name,
      pathParams: pathParams ?? this.pathParams,
      queryParams: queryParams ?? this.queryParams,
      extra: extra ?? this.extra,
      uri: uri ?? this.uri,
    );
  }

  @override
  String toString() =>
      'VexRouteInfo(name: $name, path: $path, '
      'params: $pathParams, query: $queryParams)';
}

/// Thrown when a required route parameter is missing.
class VexRouteParamError extends Error {
  VexRouteParamError(this.key, this.source);
  final String key;
  final String source;

  @override
  String toString() =>
      'VexRouteParamError: required key "$key" not found in $source.';
}
