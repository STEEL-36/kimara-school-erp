import 'package:flutter/material.dart';
import 'package:school_erp_app/src/shared/widgets/erp_scrollable_body.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class SisModuleListTile extends StatelessWidget {
  const SisModuleListTile({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.sisSurface,
      borderRadius: SisTheme.radiusMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: SisTheme.radiusMd,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: SisTheme.radiusMd,
            border: Border.all(color: context.sisBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: context.isDarkMode ? 0.22 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: context.sisTextPrimary,
                          ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: context.sisTextSecondary,
                            ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 24,
                child: Icon(Icons.chevron_right, color: context.sisTextSecondary, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FedenaModuleTile extends StatefulWidget {
  const FedenaModuleTile({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  State<FedenaModuleTile> createState() => _FedenaModuleTileState();
}

class _FedenaModuleTileState extends State<FedenaModuleTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: context.sisSurface,
          borderRadius: SisTheme.radiusMd,
          border: Border.all(
            color: _hovered ? widget.color.withValues(alpha: 0.35) : context.sisBorder,
          ),
          boxShadow: _hovered ? context.sisCardShadow : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: SisTheme.radiusMd,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(widget.icon, color: widget.color, size: 24),
                  const Spacer(),
                  Text(
                    widget.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.sisTextPrimary,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FedenaModuleGrid extends StatelessWidget {
  const FedenaModuleGrid({
    super.key,
    required this.modules,
    required this.onModuleTap,
    this.title = 'Modules',
    this.showTitle = true,
    this.useListLayout = true,
  });

  final List<({String label, IconData icon, String route, String? subtitle})> modules;
  final ValueChanged<String> onModuleTap;
  final String title;
  final bool showTitle;
  final bool useListLayout;

  @override
  Widget build(BuildContext context) {
    if (useListLayout) {
      // Inside scrollables (or [ErpScrollableBody]) height is unbounded — never use [Expanded].
      final embedded = ErpScrollableScope.of(context);
      return LayoutBuilder(
        builder: (context, constraints) {
          final shrink = embedded || !constraints.hasBoundedHeight;
          final list = shrink
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < modules.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      SisModuleListTile(
                        label: modules[i].label,
                        icon: modules[i].icon,
                        color: SisTheme.moduleColor(i),
                        subtitle: modules[i].subtitle,
                        onTap: () => onModuleTap(modules[i].route),
                      ),
                    ],
                  ],
                )
              : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: modules.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => SisModuleListTile(
                    label: modules[i].label,
                    icon: modules[i].icon,
                    color: SisTheme.moduleColor(i),
                    subtitle: modules[i].subtitle,
                    onTap: () => onModuleTap(modules[i].route),
                  ),
                );
          if (!showTitle) return list;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: shrink ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.sisTextPrimary,
                    ),
              ),
              const SizedBox(height: 12),
              if (shrink) list else Expanded(child: list),
            ],
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTitle) ...[
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.sisTextPrimary,
                ),
          ),
          const SizedBox(height: 16),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width > 1000 ? 4 : (width > 700 ? 3 : 2);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: modules.length,
              itemBuilder: (context, index) {
                final m = modules[index];
                return FedenaModuleTile(
                  label: m.label,
                  icon: m.icon,
                  color: SisTheme.moduleColor(index),
                  onTap: () => onModuleTap(m.route),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
