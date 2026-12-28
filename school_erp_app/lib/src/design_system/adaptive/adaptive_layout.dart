import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';

/// Picks mobile / tablet / desktop child without duplicating screen logic.
class AdaptiveLayout extends StatelessWidget {
  const AdaptiveLayout({
    super.key,
    required this.child,
    this.mobile,
    this.tablet,
    this.desktop,
  });

  final Widget child;
  final Widget? mobile;
  final Widget? tablet;
  final Widget? desktop;

  @override
  Widget build(BuildContext context) {
    if (ErpBreakpoints.isMobile(context) && mobile != null) return mobile!;
    if (ErpBreakpoints.isTablet(context) && tablet != null) return tablet!;
    if (ErpBreakpoints.isDesktop(context) && desktop != null) return desktop!;
    return child;
  }
}

/// Two-panel split on desktop; stacked on mobile/tablet.
class AdaptiveSplitView extends StatelessWidget {
  const AdaptiveSplitView({
    super.key,
    required this.primary,
    required this.secondary,
    this.primaryFlex = 2,
    this.secondaryFlex = 1,
    this.spacing = 16,
  });

  final Widget primary;
  final Widget secondary;
  final int primaryFlex;
  final int secondaryFlex;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (ErpBreakpoints.isDesktop(context)) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: primaryFlex, child: primary),
          SizedBox(width: spacing),
          Expanded(flex: secondaryFlex, child: secondary),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        primary,
        SizedBox(height: spacing),
        secondary,
      ],
    );
  }
}
