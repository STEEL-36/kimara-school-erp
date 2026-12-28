import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Responsive KPI / stat grid for dashboards.
class AdaptiveDashboardGrid extends StatelessWidget {
  const AdaptiveDashboardGrid({
    super.key,
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 4,
    this.minTileWidth = 220,
    this.spacing = AppSpacing.md,
  });

  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double minTileWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = ErpBreakpoints.gridColumns(
          context,
          mobile: mobileColumns,
          tablet: tabletColumns,
          desktop: desktopColumns,
        );
        final width = constraints.maxWidth;
        final tileWidth = cols == 1
            ? width
            : ((width - spacing * (cols - 1)) / cols).clamp(minTileWidth, width);

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children
              .map(
                (child) => SizedBox(
                  width: cols == 1 ? width : tileWidth,
                  child: child,
                ),
              )
              .toList(),
        );
      },
    );
  }
}
