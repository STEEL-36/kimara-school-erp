import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/src/shared/widgets/erp_scrollable_body.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Content-first page layout — minimal chrome (PowerSchool / Edudash pattern).
///
/// All shell routes render inside a bounded viewport. The scaffold keeps the
/// title row pinned and gives the body the remaining height so [Expanded],
/// [ListView], and long forms all lay out correctly without per-page flags.
class ErpPageScaffold extends StatelessWidget {
  const ErpPageScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.actions,
    required this.child,
    /// When true, the page title scrolls away with the body (long forms).
    this.scrollable = false,
    /// When true (default), the body scrolls inside the viewport — use for tall
    /// [Column] forms and dashboards. Set to false for flex layouts ([Expanded],
    /// [TabBarView], fill [ListView]) inside [child].
    this.scrollBody = true,
    this.showBack = false,
    this.headerPrefix,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final List<Widget>? actions;
  final Widget child;
  final bool scrollable;
  final bool scrollBody;
  final bool showBack;
  final Widget? headerPrefix;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final padding = isMobile ? AppSpacing.pageCompact : const EdgeInsets.fromLTRB(24, 8, 24, 24);
    final scheme = Theme.of(context).colorScheme;

    final header = Padding(
      padding: EdgeInsets.fromLTRB(padding.left, padding.top, padding.right, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headerPrefix != null) ...[headerPrefix!, const SizedBox(height: 8)],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showBack)
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 2),
                  child: Semantics(
                    button: true,
                    label: context.l10n.goBackLabel,
                    child: IconButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/dashboard');
                        }
                      },
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      style: IconButton.styleFrom(
                        backgroundColor: context.sisHoverFill,
                        foregroundColor: context.sisTextPrimary,
                      ),
                    ),
                  ),
                ),
              Expanded(child: _PageHeader(title: title, subtitle: subtitle, eyebrow: eyebrow)),
              if (actions != null && actions!.isNotEmpty) ...[
                const SizedBox(width: 16),
                Wrap(spacing: 8, runSpacing: 8, children: actions!),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 20),
        ],
      ),
    );

    final body = Padding(
      padding: EdgeInsets.fromLTRB(padding.left, 0, padding.right, padding.bottom),
      child: child,
    );

    if (scrollable) {
      return ErpScrollableScope(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [header, body],
          ),
        ),
      );
    }

    // [ListView]/[GridView] need a bounded viewport — never nest them in [ErpScrollableBody].
    final formScroll = scrollBody && !_usesFlexViewport(child);
    final slot = formScroll
        ? ErpScrollableBody(child: _wrapScrollChild(child))
        : child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(child: slot),
      ],
    );
  }
}

/// Ensures scroll bodies shrink-wrap instead of requesting unbounded flex space.
Widget _wrapScrollChild(Widget child) {
  if (child is Column) {
    return Column(
      key: child.key,
      mainAxisAlignment: child.mainAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: child.crossAxisAlignment,
      textDirection: child.textDirection,
      verticalDirection: child.verticalDirection,
      textBaseline: child.textBaseline,
      spacing: child.spacing,
      children: child.children,
    );
  }
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [child],
  );
}

/// True when [child] should fill the scaffold body (lists, grids, tabs).
bool _usesFlexViewport(Widget widget) {
  if (widget is ListView ||
      widget is GridView ||
      widget is CustomScrollView ||
      widget is TabBarView ||
      widget is PageView ||
      widget is Expanded ||
      widget is Flexible) {
    return true;
  }
  if (widget is Form) {
    return _usesFlexViewport(widget.child);
  }
  if (widget is Column) {
    for (final child in widget.children) {
      if (_usesFlexViewport(child)) return true;
    }
  }
  if (widget is Padding || widget is Semantics) {
    final child = widget is Padding ? widget.child : (widget as Semantics).child;
    if (child != null) return _usesFlexViewport(child);
  }
  if (widget is Center || widget is Align || widget is SizedBox) {
    final child = switch (widget) {
      Center w => w.child,
      Align w => w.child,
      SizedBox w => w.child,
      _ => null,
    };
    if (child != null) return _usesFlexViewport(child);
  }
  return false;
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, this.subtitle, this.eyebrow});
  final String title;
  final String? subtitle;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      label: subtitle == null ? title : '$title. $subtitle',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: context.sisPrimaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                eyebrow!.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w700,
                  color: context.sisOnPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: context.sisTextPrimary,
              height: 1.2,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.sisTextSecondary,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
