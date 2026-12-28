import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_dashboard.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_table.dart';
import 'package:school_erp_app/src/design_system/enterprise/enterprise_timeline_card.dart';
import 'package:school_erp_app/src/design_system/premium_kpi_card.dart';
import 'package:school_erp_app/src/services/modules/modules_repository.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/accessibility/erp_accessibility.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Enterprise module list — KPI strip, filters, adaptive table or timeline cards.
class GenericApiListScreen extends ConsumerStatefulWidget {
  const GenericApiListScreen({
    super.key,
    required this.title,
    required this.endpoint,
    this.subtitle,
    this.showBack = true,
    this.itemsKey = 'items',
    this.asSummary = false,
    this.quickActions,
    this.allowCreate = false,
    this.createFieldLabels = const ['name', 'title', 'description'],
  });

  final String title;
  final String? subtitle;
  final String endpoint;
  final bool showBack;
  final String itemsKey;
  final bool asSummary;
  final List<({String label, IconData icon, VoidCallback onTap})>? quickActions;
  final bool allowCreate;
  final List<String> createFieldLabels;

  @override
  ConsumerState<GenericApiListScreen> createState() => _GenericApiListScreenState();
}

class _GenericApiListScreenState extends ConsumerState<GenericApiListScreen> {
  var _loading = true;
  Object? _error;
  List<Map<String, dynamic>> _rows = const [];
  Map<String, dynamic>? _summary;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uri = Uri.parse(widget.endpoint);
      final path = uri.path;
      final params = Map<String, String>.from(uri.queryParameters);
      params.putIfAbsent('limit', () => '200');
      params.putIfAbsent('offset', () => '0');
      final response = await ref.read(dioProvider).get<dynamic>(
            path,
            queryParameters: params.isEmpty ? null : params,
          );
      final data = response.data;
      if (!mounted) return;

      if (data is List) {
        setState(() {
          _rows = data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          _summary = null;
          _loading = false;
        });
        return;
      }

      if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        final rawItems = map[widget.itemsKey];
        if (rawItems is List) {
          setState(() {
            _rows = rawItems.map((e) => Map<String, dynamic>.from(e as Map)).toList();
            _total = (map['total'] as num?)?.toInt() ?? _rows.length;
            _summary = _extractSummary(map);
            _loading = false;
          });
          return;
        }
        if (widget.asSummary || rawItems == null) {
          setState(() {
            _rows = [map];
            _summary = map;
            _loading = false;
          });
          return;
        }
      }

      setState(() {
        _rows = const [];
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Map<String, dynamic>? _extractSummary(Map<String, dynamic> map) {
    if (widget.asSummary) return map;
    final nested = map['summary'];
    if (nested is Map) return Map<String, dynamic>.from(nested);
    final stats = map['statistics'];
    if (stats is Map) return Map<String, dynamic>.from(stats);
    return null;
  }

  List<String> _columns() {
    if (_rows.isEmpty) return const ['Field', 'Value'];
    final keys = <String>{};
    for (final row in _rows.take(20)) {
      keys.addAll(row.keys.where((k) => k != 'id' && k != 'schoolId' && !k.endsWith('Json')));
    }
    final ordered = keys.toList()..sort();
    if (ordered.length <= 8) return ordered.map(_label).toList();
    return ordered.take(8).map(_label).toList();
  }

  List<List<String>> _tableRows(List<String> columns) {
    final keys = _rows.isEmpty
        ? const <String>[]
        : (_rows.first.keys.where((k) => k != 'id' && k != 'schoolId' && !k.endsWith('Json')).toList()..sort());
    final displayKeys = keys.length <= 8 ? keys : keys.take(8).toList();

    return _rows.map((row) {
      return displayKeys.map((key) => _cell(row[key])).toList();
    }).toList();
  }

  List<Widget> _kpiStrip() {
    final source = _summary ?? {};
    final entries = source.entries
        .where((e) => e.key != widget.itemsKey && e.value is num && e.key != 'total')
        .take(4)
        .toList();
    if (entries.isEmpty) return const [];

    const accents = [AppColors.info, AppColors.success, AppColors.warning, AppColors.danger];
    return [
      AdaptiveDashboardGrid(
        desktopColumns: entries.length.clamp(2, 4),
        children: [
          for (var i = 0; i < entries.length; i++)
            PremiumKpiCard(
              label: _label(entries[i].key),
              value: _cell(entries[i].value),
              icon: Icons.insights_outlined,
              accentColor: accents[i % accents.length],
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
    ];
  }

  String _rowTitle(Map<String, dynamic> row) {
    for (final key in ['title', 'name', 'fullName', 'subject', 'requestId', 'id']) {
      final v = row[key];
      if (v != null && '$v'.isNotEmpty) return '$v';
    }
    return _cell(row.values.firstWhere((v) => v is! Map && v is! List, orElse: () => 'Record'));
  }

  String? _rowSubtitle(Map<String, dynamic> row) {
    final parts = <String>[];
    for (final key in ['status', 'date', 'className', 'type', 'category']) {
      final v = row[key];
      if (v != null) parts.add('$v');
    }
    return parts.isEmpty ? null : parts.take(3).join(' · ');
  }

  String? _rowStatus(Map<String, dynamic> row) {
    final s = row['status'] ?? row['currentStage'];
    return s == null ? null : '$s';
  }

  String _label(String key) {
    return key
        .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(0)}')
        .replaceFirstMapped(RegExp(r'^.'), (m) => m.group(0)!.toUpperCase())
        .trim();
  }

  String _cell(Object? value) {
    final l10n = context.l10n;
    if (value == null) return '—';
    if (value is bool) return value ? l10n.yes : l10n.no;
    if (value is Map || value is List) return value.toString();
    final text = value.toString();
    return text.length > 80 ? '${text.substring(0, 77)}…' : text;
  }

  Future<void> _createRecord() async {
    final controllers = {for (final label in widget.createFieldLabels) label: TextEditingController()};
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${context.l10n.add} ${widget.title.toLowerCase()}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final label in widget.createFieldLabels)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: TextField(
                    controller: controllers[label],
                    decoration: InputDecoration(labelText: _label(label)),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
        ],
      ),
    );
    if (ok != true) {
      for (final c in controllers.values) {
        c.dispose();
      }
      return;
    }
    final body = <String, dynamic>{};
    for (final entry in controllers.entries) {
      final value = entry.value.text.trim();
      if (value.isNotEmpty) body[entry.key] = value;
      entry.value.dispose();
    }
    try {
      final uri = Uri.parse(widget.endpoint);
      await ref.read(modulesRepositoryProvider).create(uri.path, body);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.recordCreated)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.createFailed('$e'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = ErpBreakpoints.isMobile(context);

    return ErpPageScaffold(
      title: widget.title,
      subtitle: widget.subtitle,
      showBack: widget.showBack,
      scrollBody: false,
      actions: [
        if (widget.allowCreate)
          IconButton(
            tooltip: context.l10n.addRecord,
            onPressed: _loading ? null : _createRecord,
            icon: const Icon(Icons.add),
          ),
        IconButton(
          tooltip: context.l10n.refresh,
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
      child: Semantics(
        label: context.l10n.moduleLabel(widget.title),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ErpEmptyState(
                    title: context.l10n.couldNotLoadData,
                    error: _error,
                    icon: Icons.cloud_off_outlined,
                    action: FilledButton(onPressed: _load, child: Text(context.l10n.retry)),
                  )
                : _rows.isEmpty
                    ? ErpEmptyState(
                        title: context.l10n.noRecordsYet,
                        message: context.l10n.nothingToShow,
                        icon: Icons.inbox_outlined,
                        action: FilledButton(onPressed: _load, child: Text(context.l10n.refresh)),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ..._kpiStrip(),
                          if (widget.quickActions != null && widget.quickActions!.isNotEmpty) ...[
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                for (final a in widget.quickActions!)
                                  FilledButton.tonalIcon(
                                    onPressed: a.onTap,
                                    icon: Icon(a.icon, size: 18),
                                    label: Text(a.label),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                          if (_total > _rows.length)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Text(
                                context.l10n.showingRecords(_rows.length, _total),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          Expanded(
                            child: mobile && _rows.length <= 50
                                ? ListView.separated(
                                    itemCount: _rows.length,
                                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                                    itemBuilder: (_, i) {
                                      final row = _rows[i];
                                      return EnterpriseTimelineCard(
                                        title: _rowTitle(row),
                                        subtitle: _rowSubtitle(row),
                                        status: _rowStatus(row),
                                        leading: const Icon(Icons.article_outlined),
                                      );
                                    },
                                  )
                                : ErpAccessibility.dataTableRegion(
                                    label: context.l10n.dataTableRegion(widget.title),
                                    child: AdaptiveTable(
                                      columns: _columns(),
                                      rows: _tableRows(_columns()),
                                      emptyMessage: context.l10n.noRecords,
                                      enableExport: true,
                                      searchHint: context.l10n.filterItems(widget.title.toLowerCase()),
                                    ),
                                  ),
                          ),
                        ],
                      ),
      ),
    );
  }
}
