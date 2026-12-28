import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/navigation/sis_navigation_registry.dart';

class ErpBreadcrumbs extends StatelessWidget {
  const ErpBreadcrumbs({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final segments = breadcrumbsForPath(path);
    if (segments.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Icon(Icons.home_outlined, size: 16, color: scheme.onSurfaceVariant),
          for (var i = 0; i < segments.length; i++) ...[
            if (i > 0)
              Icon(Icons.chevron_right, size: 16, color: scheme.onSurfaceVariant),
            if (segments[i].route != null && i < segments.length - 1)
              InkWell(
                onTap: () => context.go(segments[i].route!),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    segments[i].label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              )
            else
              Text(
                segments[i].label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
              ),
          ],
        ],
      ),
    );
  }
}
