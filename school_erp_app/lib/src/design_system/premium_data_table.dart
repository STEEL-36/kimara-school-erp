import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/src/shared/utils/table_export_helper.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart'; // SisAdaptiveColors

/// Full-width enterprise table (PowerSchool / Blackbaud style).
class PremiumDataTable extends StatefulWidget {
  const PremiumDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.emptyMessage = 'No records found',
    this.searchHint = 'Search records…',
    this.onRowTap,
    this.statusColumnIndex,
    this.enableExport = true,
    this.filterChips = const [],
  });

  final List<String> columns;
  final List<List<String>> rows;
  final String emptyMessage;
  final String searchHint;
  final void Function(int index)? onRowTap;
  final int? statusColumnIndex;
  final bool enableExport;
  final List<({String label, bool Function(List<String> row) match})> filterChips;

  @override
  State<PremiumDataTable> createState() => _PremiumDataTableState();
}

class _PremiumDataTableState extends State<PremiumDataTable> {
  final _search = TextEditingController();
  String _query = '';
  int _page = 0;
  int? _sortColumn;
  bool _sortAsc = true;
  int? _activeFilter;
  final Set<int> _hiddenColumns = {};
  static const _pageSize = 12;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<int> get _filteredIndices {
    var indices = List.generate(widget.rows.length, (i) => i);
    if (_activeFilter != null && _activeFilter! < widget.filterChips.length) {
      final matcher = widget.filterChips[_activeFilter!].match;
      indices = indices.where((i) => matcher(widget.rows[i])).toList();
    }
    if (_query.isNotEmpty) {
      indices = indices.where((i) => widget.rows[i].join(' ').toLowerCase().contains(_query)).toList();
    }
    if (_sortColumn != null && indices.isNotEmpty) {
      indices.sort((a, b) {
        final av = _cell(a, _sortColumn!);
        final bv = _cell(b, _sortColumn!);
        final cmp = av.compareTo(bv);
        return _sortAsc ? cmp : -cmp;
      });
    }
    return indices;
  }

  String _cell(int rowIndex, int colIndex) {
    final row = widget.rows[rowIndex];
    if (colIndex >= row.length) return '';
    return row[colIndex];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final indices = _filteredIndices;
    final pageCount = (indices.length / _pageSize).ceil().clamp(1, 9999);
    final safePage = _page.clamp(0, pageCount - 1);
    final slice = indices.skip(safePage * _pageSize).take(_pageSize).toList();
    final visibleColIndices = [for (var i = 0; i < widget.columns.length; i++) if (!_hiddenColumns.contains(i)) i];
    final visibleColumns = visibleColIndices.map((i) => widget.columns[i]).toList();
    final flexes = visibleColumns.map(_flexForColumn).toList();

    if (widget.rows.isEmpty) {
      return _EmptyPanel(message: widget.emptyMessage);
    }

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Toolbar(
            total: indices.length,
            searchController: _search,
            hint: widget.searchHint,
            onSearch: (v) => setState(() {
              _query = v.trim().toLowerCase();
              _page = 0;
            }),
            filterChips: widget.filterChips,
            activeFilter: _activeFilter,
            onFilter: (i) => setState(() {
              _activeFilter = i;
              _page = 0;
            }),
            onToggleColumns: () => _showColumnMenu(context),
            onExport: widget.enableExport
                ? () async {
                    await TableExportHelper.copyCsvToClipboard(columns: visibleColumns, rows: [
                      for (final i in indices) [
                        for (final ci in visibleColIndices) _cell(i, ci),
                      ],
                    ]);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copied to clipboard')));
                    }
                  }
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: ListView.separated(
              itemCount: slice.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final rowIndex = slice[index];
                return _MobileRecordCard(
                  columns: widget.columns,
                  cells: widget.rows[rowIndex],
                  titleColumnIndex: _titleColumnIndex(widget.columns),
                  statusIndex: widget.statusColumnIndex,
                  onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(rowIndex),
                );
              },
            ),
          ),
          _Pager(page: safePage, pageCount: pageCount, total: indices.length, onPage: (p) => setState(() => _page = p)),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedHeight = constraints.maxHeight.isFinite && constraints.maxHeight < 100000;

        final tableHeader = _DesktopHeaderRow(
          columns: visibleColumns,
          flexes: flexes,
          sortColumn: _sortColumn,
          sortAsc: _sortAsc,
          onSort: (col) => setState(() {
            if (_sortColumn == col) {
              _sortAsc = !_sortAsc;
            } else {
              _sortColumn = col;
              _sortAsc = true;
            }
          }),
          showActions: widget.onRowTap != null,
        );

        final tableBody = ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: slice.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            thickness: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.35),
            indent: 20,
            endIndent: 20,
          ),
          itemBuilder: (context, index) {
            final rowIndex = slice[index];
            return _DesktopDataRow(
              cells: [for (final ci in visibleColIndices) _cell(rowIndex, ci)],
              flexes: flexes,
              columns: visibleColumns,
              statusIndex: widget.statusColumnIndex == null
                  ? null
                  : visibleColIndices.indexOf(widget.statusColumnIndex!),
              showActions: widget.onRowTap != null,
              striped: index.isOdd,
              onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(rowIndex),
            );
          },
        );

        return Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Toolbar(
                total: indices.length,
                searchController: _search,
                hint: widget.searchHint,
                onSearch: (v) => setState(() {
                  _query = v.trim().toLowerCase();
                  _page = 0;
                }),
                filterChips: widget.filterChips,
                activeFilter: _activeFilter,
                onFilter: (i) => setState(() {
                  _activeFilter = i;
                  _page = 0;
                }),
                onToggleColumns: () => _showColumnMenu(context),
                onExport: widget.enableExport
                    ? () async {
                        await TableExportHelper.copyCsvToClipboard(columns: visibleColumns, rows: [
                          for (final i in indices) [for (final ci in visibleColIndices) _cell(i, ci)],
                        ]);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copied to clipboard')));
                        }
                      }
                    : null,
              ),
              Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.45)),
              tableHeader,
              Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.45)),
              if (hasBoundedHeight)
                Expanded(child: tableBody)
              else
                ...slice.map((rowIndex) {
                  final i = slice.indexOf(rowIndex);
                  return Column(
                    children: [
                      if (i > 0)
                        Divider(
                          height: 1,
                          color: scheme.outlineVariant.withValues(alpha: 0.35),
                          indent: 20,
                          endIndent: 20,
                        ),
                      _DesktopDataRow(
                        cells: widget.rows[rowIndex],
                        flexes: flexes,
                        columns: widget.columns,
                        statusIndex: widget.statusColumnIndex,
                        showActions: widget.onRowTap != null,
                        striped: i.isOdd,
                        onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(rowIndex),
                      ),
                    ],
                  );
                }),
              Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.45)),
              _Pager(page: safePage, pageCount: pageCount, total: indices.length, onPage: (p) => setState(() => _page = p)),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showColumnMenu(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Column visibility', style: Theme.of(ctx).textTheme.titleMedium),
            ),
            for (var i = 0; i < widget.columns.length; i++)
              CheckboxListTile(
                title: Text(widget.columns[i]),
                value: !_hiddenColumns.contains(i),
                onChanged: (v) {
                  setState(() {
                    if (v == true) {
                      _hiddenColumns.remove(i);
                    } else if (_hiddenColumns.length < widget.columns.length - 1) {
                      _hiddenColumns.add(i);
                    }
                  });
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}

int _titleColumnIndex(List<String> columns) {
  final nameIdx = columns.indexWhere((c) => c.toLowerCase().contains('name'));
  if (nameIdx >= 0) return nameIdx;
  return 0;
}

int _flexForColumn(String header) {
  final h = header.toLowerCase();
  if (h.contains('name') || h.contains('teacher') || h.contains('description') || h.contains('address')) {
    return 4;
  }
  if (h.contains('email') || h.contains('class') || h.contains('stream') || h.contains('type') || h.contains('route')) {
    return 3;
  }
  if (h.contains('admission') || h.contains('vehicle') || h.contains('meal')) {
    return 3;
  }
  if (h.contains('no') ||
      h.contains('id') ||
      h.contains('count') ||
      h.contains('students') ||
      h.contains('capacity') ||
      h.contains('present') ||
      h.contains('absent') ||
      h.contains('amount') ||
      h.contains('qty') ||
      h.contains('level')) {
    return 2;
  }
  if (h.contains('status') || h.contains('date')) {
    return 2;
  }
  return 3;
}

TextAlign _alignForColumn(String header) {
  final h = header.toLowerCase();
  if (h.contains('students') ||
      h.contains('count') ||
      h.contains('capacity') ||
      h.contains('present') ||
      h.contains('absent') ||
      h.contains('amount') ||
      h.contains('qty') ||
      h.contains('level') ||
      h.contains('stops')) {
    return TextAlign.right;
  }
  return TextAlign.left;
}

Alignment _alignmentFor(TextAlign align) {
  switch (align) {
    case TextAlign.right:
      return Alignment.centerRight;
    case TextAlign.center:
      return Alignment.center;
    default:
      return Alignment.centerLeft;
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.total,
    required this.searchController,
    required this.hint,
    required this.onSearch,
    this.filterChips = const [],
    this.activeFilter,
    this.onFilter,
    this.onToggleColumns,
    this.onExport,
  });

  final int total;
  final TextEditingController searchController;
  final String hint;
  final ValueChanged<String> onSearch;
  final List<({String label, bool Function(List<String> row) match})> filterChips;
  final int? activeFilter;
  final ValueChanged<int?>? onFilter;
  final VoidCallback? onToggleColumns;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '$total records',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
              ),
              const Spacer(),
              if (onToggleColumns != null)
                IconButton(tooltip: 'Columns', onPressed: onToggleColumns, icon: const Icon(Icons.view_column_outlined)),
              if (onExport != null)
                IconButton(tooltip: 'Export CSV', onPressed: onExport, icon: const Icon(Icons.download_outlined)),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 200, maxWidth: 320),
                child: TextField(
                  controller: searchController,
                  onChanged: onSearch,
                  decoration: InputDecoration(
                    hintText: hint,
                    isDense: true,
                    prefixIcon: Icon(Icons.search, size: 20, color: scheme.onSurfaceVariant),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          if (filterChips.isNotEmpty && onFilter != null) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: activeFilter == null,
                      onSelected: (_) => onFilter!(null),
                    ),
                  ),
                  for (var i = 0; i < filterChips.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(filterChips[i].label),
                        selected: activeFilter == i,
                        onSelected: (_) => onFilter!(i),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DesktopHeaderRow extends StatelessWidget {
  const _DesktopHeaderRow({
    required this.columns,
    required this.flexes,
    required this.sortColumn,
    required this.sortAsc,
    required this.onSort,
    required this.showActions,
  });

  final List<String> columns;
  final List<int> flexes;
  final int? sortColumn;
  final bool sortAsc;
  final ValueChanged<int> onSort;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: context.sisTableHeaderBg,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          for (var i = 0; i < columns.length; i++)
            Expanded(
              flex: flexes[i],
              child: InkWell(
                onTap: () => onSort(i),
                borderRadius: BorderRadius.circular(6),
                child: Row(
                  mainAxisAlignment: _alignForColumn(columns[i]) == TextAlign.right
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        columns[i].toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              letterSpacing: 0.6,
                              fontWeight: FontWeight.w700,
                              color: context.sisTableHeaderText,
                            ),
                      ),
                    ),
                    if (sortColumn == i) ...[
                      const SizedBox(width: 4),
                      Icon(
                        sortAsc ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 14,
                        color: context.sisPrimary,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (showActions) const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _DesktopDataRow extends StatefulWidget {
  const _DesktopDataRow({
    required this.cells,
    required this.flexes,
    required this.columns,
    required this.statusIndex,
    required this.showActions,
    required this.striped,
    this.onTap,
  });

  final List<String> cells;
  final List<int> flexes;
  final List<String> columns;
  final int? statusIndex;
  final bool showActions;
  final bool striped;
  final VoidCallback? onTap;

  @override
  State<_DesktopDataRow> createState() => _DesktopDataRowState();
}

class _DesktopDataRowState extends State<_DesktopDataRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = _hovered
        ? scheme.primaryContainer.withValues(alpha: 0.12)
        : widget.striped
            ? scheme.surfaceContainerLowest.withValues(alpha: 0.5)
            : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: bg,
        child: InkWell(
          onTap: widget.onTap,
          hoverColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.columns.length; i++)
                  Expanded(
                    flex: widget.flexes[i],
                    child: Align(
                      alignment: _alignmentFor(_alignForColumn(widget.columns[i])),
                      child: i == widget.statusIndex
                          ? _StatusPill(label: i < widget.cells.length ? widget.cells[i] : '—')
                          : Text(
                              i < widget.cells.length ? widget.cells[i] : '—',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: widget.columns[i].toLowerCase().contains('name')
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: scheme.onSurface,
                                  ),
                            ),
                    ),
                  ),
                if (widget.showActions)
                  SizedBox(
                    width: 40,
                    child: Icon(
                      Icons.chevron_right,
                      color: _hovered ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileRecordCard extends StatelessWidget {
  const _MobileRecordCard({
    required this.columns,
    required this.cells,
    required this.titleColumnIndex,
    this.onTap,
    this.statusIndex,
  });

  final List<String> columns;
  final List<String> cells;
  final int titleColumnIndex;
  final VoidCallback? onTap;
  final int? statusIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = titleColumnIndex < cells.length ? cells[titleColumnIndex] : 'Record';
    final subtitle = cells
        .asMap()
        .entries
        .where((e) => e.key != titleColumnIndex)
        .map((e) => e.value)
        .take(2)
        .join(' · ');

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.onSurface),
                    ),
                  ),
                  if (onTap != null) Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                ],
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 1; i < columns.length && i < cells.length; i++)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text('${columns[i]}: ${cells[i]}'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({
    required this.page,
    required this.pageCount,
    required this.total,
    required this.onPage,
  });

  final int page;
  final int pageCount;
  final int total;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final from = total == 0 ? 0 : page * 12 + 1;
    final to = ((page + 1) * 12).clamp(0, total);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Text(
            total == 0 ? '0 records' : 'Showing $from–$to of $total',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: page > 0 ? () => onPage(page - 1) : null,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: const Text('Previous'),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Page ${page + 1} of $pageCount',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.onSurface),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: page < pageCount - 1 ? () => onPage(page + 1) : null,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Next'),
                SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: scheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
        ],
      ),
    );
  }
}
