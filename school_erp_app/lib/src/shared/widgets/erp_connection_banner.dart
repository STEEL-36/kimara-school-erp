import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/services/network/connectivity_service.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Offline / connection recovery banner for shell layouts.
class ErpConnectionBanner extends ConsumerWidget {
  const ErpConnectionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider).value ?? true;
    if (online) return const SizedBox.shrink();

    return Semantics(
      label: context.l10n.connectionIssueA11y,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        color: AppColors.warning.withValues(alpha: 0.18),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_outlined, color: AppColors.warning, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(context.l10n.connectionIssueRetrying),
            ),
            TextButton(
              onPressed: () => ref.read(connectivityServiceProvider).reportApiSuccess(),
              child: Text(context.l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
