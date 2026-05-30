import 'package:flutter/material.dart';

/// Configuration for a tab inside a [VexShell].
class VexShellTab {
  const VexShellTab({
    required this.rootRouteName,
    this.label,
    this.icon,
    this.activeIcon,
  });

  /// The named route that is the root of this tab's stack.
  final String rootRouteName;

  /// Label shown in the bottom bar.
  final String? label;

  /// Icon shown in the bottom bar.
  final Widget? icon;

  /// Icon shown when this tab is selected.
  final Widget? activeIcon;
}

/// A shell that wraps child routes in a persistent scaffold
/// (e.g. a bottom navigation bar), keeping each tab's state alive.
///
/// ```dart
/// VexShell(
///   tabs: [
///     VexShellTab(rootRouteName: 'feed',    label: 'Feed',    icon: Icon(Icons.home)),
///     VexShellTab(rootRouteName: 'search',  label: 'Search',  icon: Icon(Icons.search)),
///     VexShellTab(rootRouteName: 'profile', label: 'Profile', icon: Icon(Icons.person)),
///   ],
///   builder: (context, tabIndex, body, onTabChanged) => Scaffold(
///     body: body,
///     bottomNavigationBar: BottomNavigationBar(
///       currentIndex: tabIndex,
///       onTap: onTabChanged,
///       items: tabs.map((t) => BottomNavigationBarItem(
///         icon: t.icon ?? const Icon(Icons.circle),
///         label: t.label ?? '',
///       )).toList(),
///     ),
///   ),
/// )
/// ```
class VexShell extends StatefulWidget {
  const VexShell({
    super.key,
    required this.tabs,
    required this.navigators,
    required this.builder,
    this.initialTabIndex = 0,
    this.keepAlive = true,
  });

  final List<VexShellTab> tabs;

  /// One [Navigator] widget per tab — provided by VexRouter.
  final List<Widget> navigators;

  /// Builds the shell scaffold.
  ///
  /// tabIndex      — currently active tab index
  /// body          — the active tab's navigator
  /// onTabChanged  — call with the new index to switch tabs
  final Widget Function(
    BuildContext context,
    int tabIndex,
    Widget body,
    void Function(int) onTabChanged,
  ) builder;

  final int initialTabIndex;

  /// Keep inactive tab stacks alive (state preserved when switching tabs).
  final bool keepAlive;

  @override
  State<VexShell> createState() => _VexShellState();
}

class _VexShellState extends State<VexShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTabIndex;
  }

  void _onTabChanged(int index) {
    if (index == _currentIndex) {
      return;
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final body = widget.keepAlive
        ? IndexedStack(
            index: _currentIndex,
            children: widget.navigators,
          )
        : widget.navigators[_currentIndex];

    return widget.builder(context, _currentIndex, body, _onTabChanged);
  }
}
