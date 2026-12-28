import 'package:flutter/material.dart';

/// Enterprise palette — deep neutrals, restrained accents (Stripe / Linear tone).
abstract final class AppColors {
  // Brand — modern SIS indigo
  static const seed = Color(0xFF2563EB);
  static const accent = Color(0xFF0EA5E9);
  static const secondary = Color(0xFF10B981);

  // Light surfaces
  static const lightCanvas = Color(0xFFF1F5F9);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE4E7EC);

  // Dark surfaces
  static const darkCanvas = Color(0xFF090B0F);
  static const darkSurface = Color(0xFF12151A);
  static const darkElevated = Color(0xFF1A1F27);
  static const darkBorder = Color(0xFF2A313C);

  // Semantic
  static const success = Color(0xFF16A34A);
  static const successMuted = Color(0xFFDCFCE7);
  static const warning = Color(0xFFD97706);
  static const warningMuted = Color(0xFFFEF3C7);
  static const danger = Color(0xFFDC2626);
  static const dangerMuted = Color(0xFFFEE2E2);
  static const info = Color(0xFF2563EB);
  static const infoMuted = Color(0xFFDBEAFE);

  static Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'COMPLETED':
        return success;
      case 'PENDING':
      case 'IN_REVIEW':
        return warning;
      case 'REJECTED':
      case 'CANCELLED':
        return danger;
      default:
        return info;
    }
  }

  static Color statusMuted(String status, Brightness brightness) {
    final base = statusColor(status);
    if (brightness == Brightness.dark) {
      return base.withValues(alpha: 0.18);
    }
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'COMPLETED':
        return successMuted;
      case 'PENDING':
      case 'IN_REVIEW':
        return warningMuted;
      case 'REJECTED':
      case 'CANCELLED':
        return dangerMuted;
      default:
        return infoMuted;
    }
  }
}
