import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

/// Centers page content with a comfortable max width on large screens.
class ErpContentContainer extends StatelessWidget {
  const ErpContentContainer({super.key, required this.child, this.maxWidth = 1280});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    if (!isWide) return child;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
