import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class SisQuickActions extends StatelessWidget {
  const SisQuickActions({super.key, required this.actions});

  final List<({IconData icon, String label, String route})> actions;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final a in actions)
          Material(
            color: context.sisSurface,
            borderRadius: SisTheme.radiusMd,
            child: InkWell(
              onTap: () => context.go(a.route),
              borderRadius: SisTheme.radiusMd,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: SisTheme.radiusMd,
                  border: Border.all(color: context.sisBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(a.icon, size: 20, color: context.sisPrimary),
                    const SizedBox(width: 10),
                    Text(
                      a.label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: context.sisTextPrimary,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
