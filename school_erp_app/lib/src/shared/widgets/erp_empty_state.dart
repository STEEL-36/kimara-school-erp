import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ErpEmptyState extends StatelessWidget {
  const ErpEmptyState({
    super.key,
    required this.title,
    this.message,
    this.error,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String title;
  final String? message;
  /// When set, shown instead of [message] (formatted for API/network failures).
  final Object? error;
  final IconData icon;
  final Widget? action;

  String? get _displayMessage {
    if (error != null) return apiErrorMessage(error!);
    return message;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final displayMessage = _displayMessage;
    final isOffline = error != null && isApiConnectionError(error!);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                child: Icon(isOffline ? Icons.cloud_off_outlined : icon, size: 40, color: scheme.primary),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                isOffline ? context.l10n.apiServerOffline : title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: scheme.onSurface),
                textAlign: TextAlign.center,
              ),
              if (displayMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  displayMessage,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
