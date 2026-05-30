/// vex_router — The ultimate Flutter Navigation 2.0 router.
///
/// No code generation. No GetMaterialApp lock-in.
/// Type-safe, declarative, deep-link-ready, GetX-friendly.
library vex_router;

// ── GetX binding bridge ───────────────────────────────────────────────────────
export 'src/binding/vex_binding.dart';
export 'src/binding/vex_controller_scope.dart';
export 'src/core/vex_navigator.dart';
export 'src/core/vex_page.dart';
export 'src/core/vex_route.dart';
// ── Route result & params ─────────────────────────────────────────────────────
export 'src/core/vex_route_info.dart';
// ── Core ──────────────────────────────────────────────────────────────────────
export 'src/core/vex_router.dart';
export 'src/core/vex_shell.dart';
export 'src/guards/vex_auth_guard.dart';
// ── Guards ────────────────────────────────────────────────────────────────────
export 'src/guards/vex_guard.dart';
// ── Observer ──────────────────────────────────────────────────────────────────
export 'src/observer/vex_observer.dart';
// ── Transitions ───────────────────────────────────────────────────────────────
export 'src/transitions/vex_transition.dart';
export 'src/transitions/vex_transition_type.dart';
// ── Extensions ────────────────────────────────────────────────────────────────
export 'src/utils/vex_extensions.dart';
export 'src/utils/vex_result.dart';
