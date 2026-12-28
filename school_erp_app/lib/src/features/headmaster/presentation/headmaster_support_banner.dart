import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/headmaster/providers/headmaster_support_provider.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HeadmasterSupportBanner extends ConsumerWidget {
  const HeadmasterSupportBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(headmasterSupportSessionProvider);
    if (session == null) return const SizedBox.shrink();

    return Material(
      color: AppColors.warning.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            const Icon(Icons.support_agent_outlined, color: AppColors.warning, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Supporting ${session.staffFullName} (${session.moduleTitle})',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            TextButton(
              onPressed: () {
                ref.read(headmasterSupportSessionProvider.notifier).state = null;
                context.go('/headmaster/modules');
              },
              child: Text(context.l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
