import 'package:flutter/material.dart';

/// Keeps the previous route visible during GoRouter transitions instead of a
/// full-screen spinner (avoids the UI feeling "stuck" on navigation).
class RouteTransitionShell extends StatefulWidget {
  const RouteTransitionShell({super.key, this.child});

  final Widget? child;

  @override
  State<RouteTransitionShell> createState() => _RouteTransitionShellState();
}

class _RouteTransitionShellState extends State<RouteTransitionShell> {
  Widget? _lastChild;

  @override
  void didUpdateWidget(RouteTransitionShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child != null) {
      _lastChild = widget.child;
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child ?? _lastChild;
    if (child != null) return child;
    return const ColoredBox(
      color: Color(0xFFF8FAFC),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
