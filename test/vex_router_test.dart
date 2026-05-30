import 'package:flutter_test/flutter_test.dart';
import 'package:vex_router/vex_router.dart';

void main() {
  // ── VexRouteInfo ───────────────────────────────────────────────────────────
  group('VexRouteInfo', () {
    const info = VexRouteInfo(
      name: 'profile',
      path: '/profile/:id',
      pathParams: {'id': '42'},
      queryParams: {'tab': 'posts', 'active': 'true'},
    );

    test('requireParam returns value', () => expect(info.requireParam('id'), '42'));

    test('requireParam throws when missing', () {
      expect(() => info.requireParam('missing'), throwsA(isA<VexRouteParamError>()));
    });

    test('requireIntParam parses correctly', () {
      expect(info.requireIntParam('id'), 42);
    });

    test('param returns null for missing key', () {
      expect(info.param('ghost'), isNull);
    });

    test('query returns string value', () {
      expect(info.query('tab'), 'posts');
    });

    test('queryBool parses true', () {
      expect(info.queryBool('active'), isTrue);
    });

    test('queryBool returns fallback for missing key', () {
      expect(info.queryBool('missing', fallback: false), isFalse);
    });

    test('extraAs returns null when type mismatches', () {
      final withExtra = info.copyWith(extra: 'hello');
      expect(withExtra.extraAs<int>(), isNull);
    });

    test('requireExtra throws when type mismatches', () {
      final withExtra = info.copyWith(extra: 'hello');
      expect(() => withExtra.requireExtra<int>(), throwsA(isA<VexRouteParamError>()));
    });

    test('requireExtra returns value when type matches', () {
      final withExtra = info.copyWith(extra: 42);
      expect(withExtra.requireExtra<int>(), 42);
    });

    test('copyWith preserves unchanged fields', () {
      final copy = info.copyWith(name: 'other');
      expect(copy.pathParams, info.pathParams);
      expect(copy.queryParams, info.queryParams);
    });

    test('toString contains name and path', () {
      expect(info.toString(), contains('profile'));
      expect(info.toString(), contains('/profile/:id'));
    });
  });

  // ── VexResult ──────────────────────────────────────────────────────────────
  group('VexResult', () {
    test('VexOk.isOk is true', () => expect(const VexOk(1).isOk, isTrue));
    test('VexOk.isErr is false', () => expect(const VexOk(1).isErr, isFalse));
    test('VexOk.value returns value', () => expect(const VexOk('hi').value, 'hi'));

    test('VexErr.isErr is true', () => expect(const VexErr<int>('err').isErr, isTrue));
    test('VexErr.value throws', () {
      expect(() => const VexErr<int>('e').value, throwsStateError);
    });

    test('VexCancelled.isCancelled is true', () {
      expect(const VexCancelled<int>().isCancelled, isTrue);
    });

    test('VexOk.valueOrNull returns value', () {
      expect(const VexOk('x').valueOrNull, 'x');
    });

    test('VexCancelled.valueOrNull returns null', () {
      expect(const VexCancelled<String>().valueOrNull, isNull);
    });

    test('when() dispatches to onOk', () {
      final r = const VexOk(99).when(
        onOk: (v) => 'ok:$v',
        onErr: (_) => 'err',
        onCancelled: () => 'cancelled',
      );
      expect(r, 'ok:99');
    });

    test('when() dispatches to onErr', () {
      final r = const VexErr<int>('boom').when(
        onOk: (v) => 'ok',
        onErr: (e) => 'err:$e',
        onCancelled: () => 'cancelled',
      );
      expect(r, 'err:boom');
    });

    test('when() dispatches to onCancelled', () {
      final r = const VexCancelled<int>().when(
        onOk: (_) => 'ok',
        onErr: (_) => 'err',
        onCancelled: () => 'cancelled',
      );
      expect(r, 'cancelled');
    });
  });

  // ── VexRoute path matching ─────────────────────────────────────────────────
  group('VexRoute.matchSegment', () {
    test('static path matches', () {
      final r = VexRoute(name: 'home', path: '/home', builder: (_) => throw UnimplementedError());
      final out = <String, String>{};
      expect(r.matchSegment('home', out), isTrue);
      expect(out, isEmpty);
    });

    test('parameterised path extracts value', () {
      final r = VexRoute(name: 'p', path: '/profile/:id', builder: (_) => throw UnimplementedError());
      final out = <String, String>{};
      expect(r.matchSegment('profile/42', out), isTrue);
      expect(out['id'], '42');
    });

    test('non-matching path returns false', () {
      final r = VexRoute(name: 'p', path: '/home', builder: (_) => throw UnimplementedError());
      expect(r.matchSegment('settings', <String, String>{}), isFalse);
    });

    test('buildPath substitutes params', () {
      final r = VexRoute(name: 'p', path: '/user/:id/post/:pid', builder: (_) => throw UnimplementedError());
      expect(r.buildPath({'id': '5', 'pid': '10'}), '/user/5/post/10');
    });

    test('paramNames lists all :params', () {
      final r = VexRoute(name: 'p', path: '/a/:x/b/:y', builder: (_) => throw UnimplementedError());
      expect(r.paramNames, ['x', 'y']);
    });
  });

  // ── VexGuard results ───────────────────────────────────────────────────────
  group('VexGuard result types', () {
    test('VexGuardAllow is VexGuardAllow', () {
      expect(const VexGuardAllow(), isA<VexGuardAllow>());
    });
    test('VexGuardRedirect carries name', () {
      const r = VexGuardRedirect('login');
      expect(r.routeName, 'login');
    });
    test('VexGuardBlock carries optional reason', () {
      const b = VexGuardBlock(reason: 'no access');
      expect(b.reason, 'no access');
    });
  });

  // ── VexAuthGuard ───────────────────────────────────────────────────────────
  group('VexAuthGuard', () {
    const info = VexRouteInfo(name: 'home', path: '/home');

    test('allows when authenticated', () async {
      final guard = VexAuthGuard(
        isAuthenticated: () => true,
        loginRoute: 'login',
      );
      final result = await guard.canNavigate(info);
      expect(result, isA<VexGuardAllow>());
    });

    test('redirects when not authenticated', () async {
      final guard = VexAuthGuard(
        isAuthenticated: () => false,
        loginRoute: 'login',
      );
      final result = await guard.canNavigate(info);
      expect(result, isA<VexGuardRedirect>());
      expect((result as VexGuardRedirect).routeName, 'login');
    });

    test('allows excluded routes without auth', () async {
      final guard = VexAuthGuard(
        isAuthenticated: () => false,
        loginRoute: 'login',
        excludedRoutes: ['onboarding'],
      );
      const excluded = VexRouteInfo(name: 'onboarding', path: '/onboarding');
      final result = await guard.canNavigate(excluded);
      expect(result, isA<VexGuardAllow>());
    });
  });

  // ── VexBinding ─────────────────────────────────────────────────────────────
  group('VexBinding', () {
    test('VexInlineBinding calls init and dispose', () {
      var inited = false;
      var disposed = false;
      final b = VexInlineBinding(
        init: () => inited = true,
        dispose: () => disposed = true,
      );
      b.onInit();
      expect(inited, isTrue);
      b.onDispose();
      expect(disposed, isTrue);
    });

    test('VexMultiBinding calls all in order', () {
      final log = <String>[];
      final b = VexMultiBinding([
        VexInlineBinding(init: () => log.add('init_a'), dispose: () => log.add('dispose_a')),
        VexInlineBinding(init: () => log.add('init_b'), dispose: () => log.add('dispose_b')),
      ]);
      b.onInit();
      b.onDispose();
      // Dispose order is reversed
      expect(log, ['init_a', 'init_b', 'dispose_b', 'dispose_a']);
    });
  });

  // ── VexObserver (no-op) ───────────────────────────────────────────────────
  group('VexNopObserver', () {
    test('does not throw when called', () {
      const obs = VexNopObserver();
      const info = VexRouteInfo(name: 'x', path: '/x');
      expect(() => obs.onNavigate(null, info), returnsNormally);
      expect(() => obs.onPop(info, null), returnsNormally);
      expect(() => obs.onDeepLink(Uri.parse('/test')), returnsNormally);
    });
  });
}
