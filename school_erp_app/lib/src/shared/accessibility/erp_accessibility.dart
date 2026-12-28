import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Accessibility helpers for WCAG-oriented ERP screens.
abstract final class ErpAccessibility {
  static void announce(BuildContext context, String message) {
    SemanticsService.announce(message, TextDirection.ltr);
  }

  static Widget labeledField({
    required String label,
    required Widget child,
    String? hint,
  }) {
    return Semantics(
      label: label,
      hint: hint,
      textField: true,
      child: child,
    );
  }

  static Widget dataTableRegion({required String label, required Widget child}) {
    return Semantics(
      container: true,
      label: label,
      child: child,
    );
  }
}
