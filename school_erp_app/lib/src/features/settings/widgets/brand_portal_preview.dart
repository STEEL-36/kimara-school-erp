import 'package:flutter/material.dart';
import 'package:school_erp_app/src/features/settings/widgets/brand_color_field.dart';
import 'package:school_erp_app/src/features/white_label/domain/school_branding.dart';
import 'package:school_erp_app/src/features/white_label/utils/branding_asset_url.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/branded_theme.dart';

/// Mini portal mockup — industry-standard live brand preview.
class BrandPortalPreview extends StatelessWidget {
  const BrandPortalPreview({
    super.key,
    required this.primaryHex,
    required this.secondaryHex,
    required this.portalName,
    this.logoUrl,
    this.brightness = Brightness.light,
  });

  final String primaryHex;
  final String secondaryHex;
  final String portalName;
  final String? logoUrl;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final branding = SchoolBranding(
      schoolId: 'preview',
      schoolName: portalName,
      appName: portalName,
      primaryColor: primaryHex,
      secondaryColor: secondaryHex,
      logoUrl: logoUrl ?? '',
    );
    final base = brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light();
    final theme = buildBrandedTheme(base: base, branding: branding, brightness: brightness);
    final resolvedLogo = resolveBrandingAssetUrl(logoUrl);

    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
              color: scheme.surfaceContainerLowest,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: scheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      if (resolvedLogo.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            resolvedLogo,
                            key: ValueKey(resolvedLogo),
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            gaplessPlayback: false,
                            errorBuilder: (_, __, ___) => CircleAvatar(
                              radius: 14,
                              backgroundColor: scheme.onPrimary.withValues(alpha: 0.15),
                              child: Icon(Icons.school_outlined, size: 16, color: scheme.onPrimary),
                            ),
                          ),
                        )
                      else
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: scheme.onPrimary.withValues(alpha: 0.15),
                          child: Icon(Icons.school_outlined, size: 16, color: scheme.onPrimary),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          portalName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.onPrimary),
                        ),
                      ),
                      Icon(Icons.notifications_outlined, size: 18, color: scheme.onPrimary),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 56,
                        color: scheme.surface,
                        child: Column(
                          children: [
                            const SizedBox(height: 12),
                            _NavDot(icon: Icons.home_outlined, active: true, scheme: scheme),
                            _NavDot(icon: Icons.groups_outlined, scheme: scheme),
                            _NavDot(icon: Icons.payments_outlined, scheme: scheme),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Dashboard',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: scheme.surface,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: scheme.outlineVariant),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: scheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(Icons.people_outline, color: scheme.primary, size: 20),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Staff', style: Theme.of(context).textTheme.labelLarge),
                                          Text(
                                            '42 active',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton(onPressed: () {}, child: const Text('Send notice')),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {},
                                      child: Text(
                                        'Reports',
                                        style: TextStyle(color: parseBrandHexColor(secondaryHex)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NavDot extends StatelessWidget {
  const _NavDot({required this.icon, required this.scheme, this.active = false});
  final IconData icon;
  final ColorScheme scheme;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Icon(
        icon,
        size: 20,
        color: active ? scheme.primary : scheme.onSurfaceVariant,
      ),
    );
  }
}
