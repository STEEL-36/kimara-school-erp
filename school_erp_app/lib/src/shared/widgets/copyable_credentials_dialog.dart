import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Displays an issued temporary password or credentials inside a selectable,
/// one-click copyable dialog with inline copy feedback.
Future<void> showCopyableCredentialsDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? email,
  String? temporaryPassword,
  VoidCallback? onDone,
}) {
  final hasPassword = temporaryPassword != null && temporaryPassword.trim().isNotEmpty;
  final passwordText = (temporaryPassword ?? '').trim();
  final hasEmail = email != null && email.trim().isNotEmpty;
  final emailText = (email ?? '').trim();

  return showDialog<void>(
    context: context,
    builder: (dialogCtx) {
      var copied = false;
      return StatefulBuilder(
        builder: (ctx, setDialogState) {
          final scheme = Theme.of(ctx).colorScheme;
          final isSw = ctx.l10n.localeName.startsWith('sw');
          final copyText = isSw ? 'Nakili' : 'Copy';
          final copiedText = isSw ? 'Imenakiliwa' : 'Copied';
          Future<void> copyValue(String value) async {
            await Clipboard.setData(ClipboardData(text: value));
            if (!ctx.mounted) return;
            setDialogState(() => copied = true);
          }

          return AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SelectableText(message),
                if (hasEmail) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 8),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      emailText,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
                if (hasPassword) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            passwordText,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: copyText,
                          onPressed: () => copyValue(passwordText),
                          icon: Icon(
                            copied ? Icons.check : Icons.copy_outlined,
                            size: 20,
                            color: copied ? scheme.primary : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              if (hasPassword)
                OutlinedButton.icon(
                  onPressed: () => copyValue(passwordText),
                  icon: Icon(copied ? Icons.check : Icons.copy_outlined, size: 18),
                  label: Text(copied ? copiedText : copyText),
                ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onDone?.call();
                },
                child: Text(ctx.l10n.doneLabel),
              ),
            ],
          );
        },
      );
    },
  );
}
