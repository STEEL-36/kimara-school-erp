import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/features/white_label/utils/branding_asset_url.dart';
import 'package:school_erp_app/src/shared/widgets/school_erp_logo.dart';

/// Compact logo mark.
///
/// By default uses the **platform** (KIMARA) logo. Pass [useSchoolBranding]
/// for school-scoped documents (receipts, admissions, letterheads).
class BrandedLogoMark extends ConsumerWidget {
  const BrandedLogoMark({
    super.key,
    this.size = 40,
    this.borderRadius,
    this.fallbackIconColor,
    this.useSchoolBranding = false,
  });

  final double size;
  final double? borderRadius;
  final Color? fallbackIconColor;
  final bool useSchoolBranding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = fallbackIconColor ?? Theme.of(context).colorScheme.primary;
    final radius = borderRadius ?? size * 0.2;

    if (useSchoolBranding) {
      final branding = ref.watch(schoolBrandingProvider);
      if (branding != null && branding.logoUrl.isNotEmpty) {
        final logoUrl = resolveBrandingAssetUrl(branding.logoUrl);
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.network(
            logoUrl,
            key: ValueKey(logoUrl),
            width: size,
            height: size,
            fit: BoxFit.contain,
            gaplessPlayback: false,
            errorBuilder: (_, __, ___) => _platformMark(radius),
          ),
        );
      }
    }

    return _platformMark(radius);
  }

  Widget _platformMark(double radius) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        DeploymentConfig.systemLogoAsset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: (fallbackIconColor ?? const Color(0xFF4F46E5)).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Icon(
            Icons.school_outlined,
            color: fallbackIconColor ?? const Color(0xFF4F46E5),
            size: size * 0.5,
          ),
        ),
      ),
    );
  }
}

/// Platform logo + name (KIMARA). School names belong on school-scoped pages only.
class BrandedSchoolLogo extends ConsumerWidget {
  const BrandedSchoolLogo({
    super.key,
    this.size = 48,
    this.showName = true,
    this.showWordmark = false,
    this.lightText = false,
  });

  final double size;
  /// Vertical layout: logo above platform name.
  final bool showName;
  /// Horizontal layout: logo beside platform name (sidebar).
  final bool showWordmark;
  /// Light text for dark backgrounds.
  final bool lightText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nameColor = lightText ? Colors.white : null;

    // Sidebar (wordmark): short name. Centered headers: full platform name.
    final useCompact = showWordmark && !showName;
    return SchoolErpLogo(
      size: size,
      showWordmark: showWordmark || showName,
      compactWordmark: useCompact,
      monochromeLight: lightText,
      vertical: showName && !showWordmark,
      nameColor: nameColor,
    );
  }
}
