import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Brand column for the login screen — platform logo and copy only.
class LoginHeroPanel extends ConsumerWidget {
  const LoginHeroPanel({
    super.key,
    this.logoHeight = 280,
    this.lightText = false,
    this.maxContentWidth = 400,
    this.compact = false,
  });

  final double logoHeight;
  final bool lightText;
  final double maxContentWidth;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final onHero = lightText ? Colors.white : scheme.onSurface;
    final onHeroMuted = lightText ? Colors.white.withValues(alpha: 0.82) : scheme.onSurfaceVariant;

    final crossAlign = compact ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = compact ? TextAlign.center : TextAlign.start;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxContentWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAlign,
        children: [
          _LoginHeroLogo(height: logoHeight, centered: compact),
          SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xl),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: lightText
                  ? Colors.white.withValues(alpha: 0.14)
                  : scheme.primaryContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: lightText
                    ? Colors.white.withValues(alpha: 0.22)
                    : scheme.primary.withValues(alpha: 0.12),
              ),
            ),
            child: Text(
              l10n.signInHeroTitle,
              textAlign: textAlign,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.15,
                  ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            DeploymentConfig.systemName,
            textAlign: textAlign,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: onHero,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  letterSpacing: -0.3,
                ),
          ),
          if (!compact) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.signInHeroSubtitle,
              textAlign: textAlign,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: onHeroMuted,
                    height: 1.55,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoginHeroLogo extends StatelessWidget {
  const _LoginHeroLogo({required this.height, this.centered = false});

  final double height;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final alignment = centered ? Alignment.center : Alignment.centerLeft;

    return Align(
      alignment: alignment,
      child: Image.asset(
        DeploymentConfig.systemLogoAsset,
        height: height,
        fit: BoxFit.contain,
        alignment: alignment,
        errorBuilder: (_, __, ___) => Icon(Icons.school_outlined, size: height * 0.5),
      ),
    );
  }
}
