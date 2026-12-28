import 'dart:math' as math;

import 'package:flutter/material.dart';

/// WCAG 2.1 relative luminance contrast ratio (1–21).
double brandContrastRatio(Color foreground, Color background) {
  final l1 = _relativeLuminance(foreground);
  final l2 = _relativeLuminance(background);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

double _relativeLuminance(Color color) {
  double channel(double c) {
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = channel(color.r);
  final g = channel(color.g);
  final b = channel(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

bool brandMeetsWcagAa(Color foreground, Color background, {bool largeText = false}) {
  final ratio = brandContrastRatio(foreground, background);
  return ratio >= (largeText ? 3.0 : 4.5);
}

String brandContrastLabel(Color foreground, Color background) {
  final ratio = brandContrastRatio(foreground, background);
  final aa = brandMeetsWcagAa(foreground, background);
  final aaa = ratio >= 7.0;
  if (aaa) return 'AAA ${ratio.toStringAsFixed(1)}:1';
  if (aa) return 'AA ${ratio.toStringAsFixed(1)}:1';
  return '${ratio.toStringAsFixed(1)}:1';
}
