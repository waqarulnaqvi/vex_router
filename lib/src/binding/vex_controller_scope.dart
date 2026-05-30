import 'package:flutter/widgets.dart';
import 'vex_binding.dart';

/// Wraps a route's widget tree and manages its [VexBinding] lifecycle.
///
/// Automatically calls [VexBinding.onInit] on mount and
/// [VexBinding.onDispose] on unmount — no manual wiring needed.
class VexControllerScope extends StatefulWidget {
  const VexControllerScope({
    super.key,
    required this.binding,
    required this.child,
  });

  final VexBinding binding;
  final Widget child;

  @override
  State<VexControllerScope> createState() => _VexControllerScopeState();
}

class _VexControllerScopeState extends State<VexControllerScope> {
  @override
  void initState() {
    super.initState();
    widget.binding.onInit();
  }

  @override
  void dispose() {
    widget.binding.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
