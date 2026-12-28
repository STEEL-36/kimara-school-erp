import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Shared list + summary + form helpers for role module workflow pages.
abstract final class RoleWorkflowKit {
  static String pick(Map<String, dynamic> item, List<String> keys, {String fallback = '—'}) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && '$value'.trim().isNotEmpty) return '$value';
    }
    return fallback;
  }

  static Widget listPage({
    required String title,
    required String subtitle,
    required AsyncValue<List<Map<String, dynamic>>> itemsAsync,
    required VoidCallback onRetry,
    required IconData emptyIcon,
    String? createLabel,
    VoidCallback? onCreate,
    required String Function(Map<String, dynamic> item) itemTitle,
    String Function(Map<String, dynamic> item)? itemSubtitle,
    Widget? Function(Map<String, dynamic> item)? trailing,
    void Function(Map<String, dynamic> item)? onTap,
    List<Map<String, dynamic>> Function(List<Map<String, dynamic>> items)? filter,
  }) {
    return ErpPageScaffold(
      title: title,
      subtitle: subtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        if (onCreate != null && createLabel != null)
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add, size: 18),
            label: Text(createLabel),
          ),
      ],
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Builder(
          builder: (context) => ErpEmptyState(
            title: context.l10n.couldNotLoadData,
            error: e,
            icon: emptyIcon,
            action: FilledButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ),
        ),
        data: (raw) {
          final items = filter != null ? filter(raw) : raw;
          if (items.isEmpty) {
            return Builder(
              builder: (context) => ErpEmptyState(
              title: context.l10n.noRecords,
              message: context.l10n.rwkEmptyActionHint,
              icon: emptyIcon,
              action: onCreate != null
                  ? Builder(
                      builder: (context) => FilledButton(
                        onPressed: onCreate,
                        child: Text(createLabel ?? context.l10n.add),
                      ),
                    )
                  : null,
            ),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final item = items[i];
              return Card(
                child: ListTile(
                  title: Text(itemTitle(item)),
                  subtitle: itemSubtitle != null ? Text(itemSubtitle(item)) : null,
                  isThreeLine: itemSubtitle != null,
                  trailing: trailing?.call(item),
                  onTap: onTap != null ? () => onTap(item) : null,
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Widget summaryPage({
    required String title,
    required String subtitle,
    required AsyncValue<Map<String, dynamic>> dataAsync,
    required VoidCallback onRetry,
    required IconData emptyIcon,
    List<(String label, String key)>? kpiKeys,
    VoidCallback? onRefresh,
  }) {
    return ErpPageScaffold(
      title: title,
      subtitle: subtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        if (onRefresh != null)
          Builder(
            builder: (context) => IconButton(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              tooltip: context.l10n.refresh,
            ),
          ),
      ],
      child: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Builder(
          builder: (context) => ErpEmptyState(
            title: context.l10n.error,
            error: e,
            icon: emptyIcon,
            action: FilledButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ),
        ),
        data: (data) {
          final keys = kpiKeys ?? data.entries.where((e) => e.value is num || e.value is String).take(6).map((e) => (e.key, e.key)).toList();
          return ListView(
            children: [
              if (keys.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    for (final (label, key) in keys)
                      SizedBox(
                        width: 220,
                        child: ErpStatCard(label: label, value: '${data[key] ?? '—'}', icon: emptyIcon),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.lg),
              if ((data['summary'] as String?)?.isNotEmpty == true)
                Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(data['summary'] as String))),
              for (final entry in data.entries)
                if (entry.key != 'summary' && entry.value is! num && entry.value is! String)
                  Card(
                    child: ListTile(
                      title: Text(entry.key),
                      subtitle: Text('${entry.value}'),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  static Future<Map<String, String>?> formDialog(
    BuildContext context, {
    required String title,
    required List<(String key, String label)> fields,
    String? submitLabel,
  }) async {
    final l10n = context.l10n;
    final resolvedSubmit = submitLabel ?? l10n.save;
    final controllers = {for (final f in fields) f.$1: TextEditingController()};
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (key, label) in fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: TextField(
                    controller: controllers[key],
                    decoration: InputDecoration(labelText: label),
                    maxLines: label.toLowerCase().contains('note') || label.toLowerCase().contains('description') ? 3 : 1,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          Builder(
            builder: (context) => TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          ),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(resolvedSubmit)),
        ],
      ),
    );
    if (result != true) return null;
    return {for (final entry in controllers.entries) entry.key: entry.value.text.trim()};
  }

  static void snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
