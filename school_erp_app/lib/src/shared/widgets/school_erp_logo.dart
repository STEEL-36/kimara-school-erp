import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';

/// Platform mark for KIMARA (product chrome — not a school tenant).
class SchoolErpLogo extends StatelessWidget {
  const SchoolErpLogo({
    super.key,
    this.size = 40,
    this.showWordmark = false,
    this.compactWordmark = false,
    this.monochromeLight = false,
    this.vertical = false,
    this.nameColor,
  });

  final double size;
  final bool showWordmark;
  final bool compactWordmark;
  /// Light wordmark for dark sidebar.
  final bool monochromeLight;
  /// Stack logo above name (login / centered headers).
  final bool vertical;
  final Color? nameColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final titleColor = nameColor ?? (monochromeLight ? Colors.white : null);

    final mark = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.asset(
        DeploymentConfig.systemLogoAsset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => CustomPaint(
          size: Size(size, size),
          painter: _SchoolErpLogoPainter(
            primary: monochromeLight ? const Color(0xFF818CF8) : scheme.primary,
            secondary: monochromeLight ? const Color(0xFF6366F1) : scheme.secondary,
            onPrimary: monochromeLight ? Colors.white : scheme.onPrimary,
          ),
        ),
      ),
    );

    if (!showWordmark) return mark;

    final label = compactWordmark
        ? DeploymentConfig.systemShortName
        : DeploymentConfig.systemName;

    final title = Text(
      label,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: titleColor,
          ),
      overflow: TextOverflow.ellipsis,
      maxLines: vertical ? 2 : 1,
      textAlign: vertical ? TextAlign.center : TextAlign.start,
    );

    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(height: 8),
          title,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.28),
        Flexible(child: title),
      ],
    );
  }
}

class _SchoolErpLogoPainter extends CustomPainter {
  _SchoolErpLogoPainter({
    required this.primary,
    required this.secondary,
    required this.onPrimary,
  });

  final Color primary;
  final Color secondary;
  final Color onPrimary;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.22),
    );
    canvas.drawRRect(r, Paint()..color = primary);

    final shield = Path()
      ..moveTo(size.width * 0.5, size.height * 0.18)
      ..lineTo(size.width * 0.78, size.height * 0.32)
      ..lineTo(size.width * 0.78, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.78,
        size.width * 0.5,
        size.height * 0.88,
      )
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.78,
        size.width * 0.22,
        size.height * 0.55,
      )
      ..lineTo(size.width * 0.22, size.height * 0.32)
      ..close();
    canvas.drawPath(shield, Paint()..color = secondary.withValues(alpha: 0.9));

    final book = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.34,
        size.height * 0.38,
        size.width * 0.32,
        size.height * 0.28,
      ),
      Radius.circular(size.width * 0.04),
    );
    canvas.drawRRect(book, Paint()..color = onPrimary.withValues(alpha: 0.95));
  }

  @override
  bool shouldRepaint(covariant _SchoolErpLogoPainter oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary ||
      oldDelegate.onPrimary != onPrimary;
}
