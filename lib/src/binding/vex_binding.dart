import 'package:flutter/widgets.dart';

/// Lifecycle callbacks for a controller bound to a route.
///
/// VexRouter does NOT depend on GetX. This abstraction lets you use GetX
/// controllers (or any other object) without forcing the entire app into
/// GetMaterialApp or any GetX-specific setup.
///
/// ```dart
/// class HomeBinding extends VexBinding {
///   @override
///   void onInit() => Get.put(HomeController());
///
///   @override
///   void onDispose() => Get.delete<HomeController>();
/// }
/// ```
abstract class VexBinding {
  const VexBinding();

  /// Called when the bound route is about to be shown.
  void onInit() {}

  /// Called when the bound route is removed from the stack.
  void onDispose() {}
}

/// A simple inline binding — no class needed.
///
/// ```dart
/// VexRoute(
///   name: 'home',
///   path: '/home',
///   builder: (_) => HomeScreen(),
///   binding: VexInlineBinding(
///     init: () => Get.put(HomeController()),
///     dispose: () => Get.delete<HomeController>(),
///   ),
/// )
/// ```
class VexInlineBinding extends VexBinding {
  const VexInlineBinding({this.init, this.dispose});

  final VoidCallback? init;
  final VoidCallback? dispose;

  @override
  void onInit() => init?.call();

  @override
  void onDispose() => dispose?.call();
}

/// A binding that initialises multiple controllers at once.
///
/// ```dart
/// VexMultiBinding([HomeBinding(), UserBinding()])
/// ```
class VexMultiBinding extends VexBinding {
  const VexMultiBinding(this.bindings);
  final List<VexBinding> bindings;

  @override
  void onInit() {
    for (final b in bindings) {
      b.onInit();
    }
  }

  @override
  void onDispose() {
    for (final b in bindings.reversed) {
      b.onDispose();
    }
  }
}
