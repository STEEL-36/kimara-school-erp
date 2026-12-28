import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/search/data/global_search_repository.dart';
import 'package:school_erp_app/src/features/search/presentation/global_search_palette.dart';
import 'package:school_erp_app/src/features/search/providers/recent_searches_provider.dart';

/// Opens a full-screen search sheet on mobile with inline results.
void showGlobalSearchSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.searchErp,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
            ),
            Expanded(child: GlobalSearchSheetBody(scrollController: scrollController)),
          ],
        ),
      ),
    ),
  );
}

class GlobalSearchSheetBody extends ConsumerStatefulWidget {
  const GlobalSearchSheetBody({super.key, required this.scrollController});
  final ScrollController scrollController;

  @override
  ConsumerState<GlobalSearchSheetBody> createState() => _GlobalSearchSheetBodyState();
}

class _GlobalSearchSheetBodyState extends ConsumerState<GlobalSearchSheetBody> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text;
    final async = ref.watch(globalSearchProvider(query));
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: context.l10n.searchFieldHintStudentsModulesApprovalsRisks,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(child: Text(context.l10n.searchUnavailable, style: TextStyle(color: scheme.onSurfaceVariant))),
            data: (items) {
              if (query.trim().isEmpty) {
                final recent = ref.watch(recentSearchesProvider);
                return ListView(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(context.l10n.searchTypeAcrossEntireErp, style: TextStyle(color: scheme.onSurfaceVariant)),
                    if (recent.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(context.l10n.recent, style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 8),
                      for (final q in recent)
                        ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(q),
                          onTap: () {
                            _controller.text = q;
                            setState(() {});
                          },
                        ),
                    ],
                  ],
                );
              }
              if (items.isEmpty) {
                return Center(child: Text(context.l10n.noMatches, style: TextStyle(color: scheme.onSurfaceVariant)));
              }
              return GroupedSearchResults(
                items: items,
                onSelect: (item) {
                  ref.read(recentSearchesProvider.notifier).add(query);
                  Navigator.pop(context);
                  context.go(item.route);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Command-palette style global search (modern SIS).
class GlobalSearchField extends ConsumerStatefulWidget {
  const GlobalSearchField({super.key, this.compact = false});

  final bool compact;

  @override
  ConsumerState<GlobalSearchField> createState() => _GlobalSearchFieldState();
}

class _GlobalSearchFieldState extends ConsumerState<GlobalSearchField> {
  final _focusNode = FocusNode();
  final _controller = TextEditingController();
  OverlayEntry? _overlay;
  final _layerLink = LayerLink();

  @override
  void dispose() {
    _removeOverlay();
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;
  }

  void _showOverlay() {
    _removeOverlay();
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;

    _overlay = OverlayEntry(
      builder: (ctx) => Positioned(
        width: box.size.width.clamp(280, 520),
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, box.size.height + 8),
          child: Material(
            elevation: 12,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(ctx).colorScheme.surface,
            child: Consumer(
              builder: (context, ref, _) {
                final async = ref.watch(globalSearchProvider(_controller.text));
                return async.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      context.l10n.searchUnavailable,
                      style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                  data: (items) {
                    if (_controller.text.trim().isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          context.l10n.searchTypeToFindStudentsPagesModules,
                          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      );
                    }
                    if (items.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          context.l10n.noMatches,
                          style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    return ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 360),
                      child: GroupedSearchResults(
                        items: items,
                        onSelect: (item) {
                          ref.read(recentSearchesProvider.notifier).add(_controller.text);
                          _controller.clear();
                          _focusNode.unfocus();
                          _removeOverlay();
                          context.go(item.route);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlay!);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: (_) {
          setState(() {});
          if (_focusNode.hasFocus) _showOverlay();
        },
        onTap: () => _showOverlay(),
        onSubmitted: (_) => _showOverlay(),
        style: TextStyle(color: scheme.onSurface),
        decoration: InputDecoration(
          hintText: widget.compact ? context.l10n.quickSearch : context.l10n.searchStudentsPages,
          filled: true,
          fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          isDense: true,
          prefixIcon: Icon(Icons.search, size: 20, color: scheme.onSurfaceVariant),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close, size: 18, color: scheme.onSurfaceVariant),
                  onPressed: () {
                    _controller.clear();
                    setState(() {});
                    _showOverlay();
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: scheme.primary, width: 2),
          ),
        ),
      ),
    );
  }
}
