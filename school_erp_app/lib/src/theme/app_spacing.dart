import 'package:flutter/material.dart';

/// Consistent spacing scale (8pt grid).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const page = EdgeInsets.fromLTRB(24, 20, 24, 24);
  static const pageCompact = EdgeInsets.fromLTRB(16, 16, 16, 20);
  static const card = EdgeInsets.all(20);
}
