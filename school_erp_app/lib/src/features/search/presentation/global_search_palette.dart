import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/search/data/global_search_repository.dart';
import 'package:school_erp_app/src/features/search/providers/recent_searches_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Opens enterprise command-palette search (Ctrl+K / tap).
Future<void> showGlobalSearchPalette(BuildContext context, WidgetRef ref) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black54,
    builder: (ctx) => const _GlobalSearchPaletteDialog(),
  );
}

class GlobalSearchPaletteHost extends ConsumerWidget {
  const GlobalSearchPaletteHost({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Shortcuts(
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyK): const _OpenSearchIntent(),
        LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyK): const _OpenSearchIntent(),
      },
      child: Actions(
        actions: {
          _OpenSearchIntent: CallbackAction<_OpenSearchIntent>(
            onInvoke: (_) {
              showGlobalSearchPalette(context, ref);
              return null;
            },
          ),
        },
        child: child,
      ),
    );
  }
}

class _OpenSearchIntent extends Intent {
  const _OpenSearchIntent();
}

class _GlobalSearchPaletteDialog extends ConsumerStatefulWidget {
  const _GlobalSearchPaletteDialog();

  @override
  ConsumerState<_GlobalSearchPaletteDialog> createState() => _GlobalSearchPaletteDialogState();
}

class _GlobalSearchPaletteDialogState extends ConsumerState<_GlobalSearchPaletteDialog> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _navigate(String route, {String? query}) {
    if (query != null && query.trim().isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).add(query);
    }
    Navigator.of(context).pop();
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _controller.text;
    final async = ref.watch(globalSearchProvider(query));
    final recent = ref.watch(recentSearchesProvider);
    final scheme = Theme.of(context).colorScheme;
    final maxW = MediaQuery.sizeOf(context).width.clamp(320.0, 640.0);

    return Center(
      child: Material(
        elevation: 24,
        borderRadius: BorderRadius.circular(16),
        color: scheme.surface,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW, maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                child: Row(
                  children: [
                    Icon(Icons.search, color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: l10n.searchPaletteHint,
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (q) {
                          if (q.trim().isNotEmpty) ref.read(recentSearchesProvider.notifier).add(q);
                        },
                      ),
                    ),
                    Text(l10n.searchPaletteShortcut, style: Theme.of(context).textTheme.labelSmall),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: async.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => Padding(
                    padding: AppSpacing.page,
                    child: Text(l10n.searchUnavailable, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ),
                  data: (items) {
                    if (query.trim().isEmpty) {
                      return _IdlePaletteBody(
                        recent: recent,
                        onQuickAction: (route) => _navigate(route),
                        onRecent: (q) {
                          _controller.text = q;
                          setState(() {});
                        },
                      );
                    }
                    if (items.isEmpty) {
                      return Padding(
                        padding: AppSpacing.page,
                        child: Text(l10n.noMatchesForQuery(query), style: TextStyle(color: scheme.onSurfaceVariant)),
                      );
                    }
                    return _GroupedSearchResults(
                      items: items,
                      onSelect: (item) => _navigate(item.route, query: query),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdlePaletteBody extends StatelessWidget {
  const _IdlePaletteBody({
    required this.recent,
    required this.onQuickAction,
    required this.onRecent,
  });

  final List<String> recent;
  final ValueChanged<String> onQuickAction;
  final ValueChanged<String> onRecent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: AppSpacing.page,
      children: [
        if (recent.isNotEmpty) ...[
          Text(l10n.recentSearches, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in recent)
                ActionChip(
                  label: Text(q),
                  onPressed: () => onRecent(q),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text(l10n.quickActionsTitle, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        for (final action in globalSearchQuickActions)
          ListTile(
            leading: Icon(Icons.bolt_outlined, color: scheme.primary),
            title: Text(action.label),
            subtitle: Text(action.hint, style: TextStyle(color: scheme.onSurfaceVariant)),
            onTap: () => onQuickAction(action.route),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
      ],
    );
  }
}

/// Groups search hits by entity type for the palette and inline field.
class GroupedSearchResults extends StatelessWidget {
  const GroupedSearchResults({super.key, required this.items, required this.onSelect});
  final List<SearchResultItem> items;
  final ValueChanged<SearchResultItem> onSelect;

  @override
  Widget build(BuildContext context) {
    return _GroupedSearchResults(items: items, onSelect: onSelect);
  }
}

class _GroupedSearchResults extends StatelessWidget {
  const _GroupedSearchResults({required this.items, required this.onSelect});
  final List<SearchResultItem> items;
  final ValueChanged<SearchResultItem> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grouped = <String, List<SearchResultItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.type, () => []).add(item);
    }
    final scheme = Theme.of(context).colorScheme;
    final order = ['student', 'parent', 'teacher', 'invoice', 'workflow', 'transport', 'boarding', 'discipline', 'health', 'approval', 'page'];

    final keys = [
      ...order.where(grouped.containsKey),
      ...grouped.keys.where((k) => !order.contains(k)),
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final type in keys) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              _typeLabel(type, l10n),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          for (final item in grouped[type]!)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(item.icon, size: 18, color: scheme.primary),
              ),
              title: Text(item.title),
              subtitle: Text(item.subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
              onTap: () => onSelect(item),
            ),
        ],
      ],
    );
  }

  String _typeLabel(String type, dynamic l10n) => switch (type) {
        'student' => l10n.students,
        'parent' => l10n.parents,
        'teacher' => l10n.teachers,
        'invoice' => l10n.invoices,
        'workflow' => l10n.workflows,
        'transport' => l10n.transport,
        'boarding' => l10n.navBoarding,
        'discipline' => l10n.discipline,
        'health' => l10n.health,
        'approval' => l10n.approvals,
        _ => type[0].toUpperCase() + type.substring(1),
      };
}
