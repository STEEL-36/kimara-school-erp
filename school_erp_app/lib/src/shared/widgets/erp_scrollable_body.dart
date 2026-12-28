import 'package:flutter/material.dart';

/// True when the widget tree is inside [ErpScrollableBody] (a parent scroll view).
class ErpScrollableScope extends InheritedWidget {
  const ErpScrollableScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ErpScrollableScope>() != null;

  @override
  bool updateShouldNotify(ErpScrollableScope oldWidget) => false;
}

/// Scrollable body slot for [ErpPageScaffold] when content is a tall [Column]
/// (dashboards, welcome banners, module grids) rather than flex + [ListView].
class ErpScrollableBody extends StatelessWidget {
  const ErpScrollableBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ErpScrollableScope(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
