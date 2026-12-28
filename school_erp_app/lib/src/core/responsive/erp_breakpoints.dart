import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

/// Canonical ERP breakpoints — aligned with [ResponsiveBreakpoints] in app.dart.
abstract final class ErpBreakpoints {
  static const mobileMax = 599;
  static const tabletMax = 1023;
  static const desktopMin = 1024;

  static bool isMobile(BuildContext context) => ResponsiveBreakpoints.of(context).isMobile;

  static bool isTablet(BuildContext context) => ResponsiveBreakpoints.of(context).isTablet;

  static bool isDesktop(BuildContext context) => ResponsiveBreakpoints.of(context).largerThan(TABLET);

  /// Use drawer/full-page patterns below this width (notifications, sheets).
  static bool useCompactChrome(BuildContext context) =>
      MediaQuery.sizeOf(context).width <= mobileMax;

  static String searchShortcutLabel() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.macOS:
      case TargetPlatform.iOS:
        return '⌘K';
      default:
        return 'Ctrl+K';
    }
  }

  static int gridColumns(BuildContext context, {int mobile = 1, int tablet = 2, int desktop = 4}) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }
}
