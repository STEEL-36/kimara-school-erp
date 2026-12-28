import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/config/modules/module_tab_config.dart';
import 'package:school_erp_app/src/core/l10n/catalog_label_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_data_table.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Tabbed module hub — fetches summary KPIs and tab data via Dio.
class ErpModuleHubPage extends ConsumerStatefulWidget {
  const ErpModuleHubPage({
    super.key,
    required this.config,
    this.initialTabIndex = 0,
    this.enableCrud = false,
    this.enableAttendanceMarking = false,
  });

  final ModuleHubConfig config;
  final int initialTabIndex;
  final bool enableCrud;
  final bool enableAttendanceMarking;

  @override
  ConsumerState<ErpModuleHubPage> createState() => _ErpModuleHubPageState();
}

class _ErpModuleHubPageState extends ConsumerState<ErpModuleHubPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _summary;
  Object? _summaryError;
  bool _summaryLoading = true;

  final _tabLoading = <int, bool>{};
  final _tabErrors = <int, Object?>{};
  final _tabRows = <int, List<Map<String, dynamic>>>{};

  @override
  void initState() {
    super.initState();
    final index = widget.initialTabIndex.clamp(0, widget.config.tabs.length - 1);
    _tabController = TabController(length: widget.config.tabs.length, vsync: this, initialIndex: index);
    _tabController.addListener(_onTabChanged);
    _loadSummary();
    _loadTab(index);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      _loadTab(_tabController.index);
    }
  }

  Future<void> _loadSummary() async {
    setState(() {
      _summaryLoading = true;
      _summaryError = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get<Map<String, dynamic>>(widget.config.summaryEndpoint);
      if (mounted) {
        setState(() {
          _summary = response.data;
          _summaryLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _summaryError = e;
          _summaryLoading = false;
        });
      }
    }
  }

  Future<void> _loadTab(int index) async {
    if (_tabLoading[index] == true) return;
    setState(() {
      _tabLoading[index] = true;
      _tabErrors[index] = null;
    });
    try {
      final tab = widget.config.tabs[index];
      final dio = ref.read(dioProvider);
      final response = await dio.get<dynamic>(tab.endpoint);
      final items = _extractItems(response.data);
      if (mounted) {
        setState(() {
          _tabRows[index] = items;
          _tabLoading[index] = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _tabErrors[index] = e;
          _tabLoading[index] = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> _extractItems(dynamic data) {
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      for (final key in ['items', 'rows', 'data', 'records']) {
        final raw = map[key];
        if (raw is List) {
          return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      }
    }
    return const [];
  }

  List<String> _fieldKeys(ModuleTabConfig tab) {
    return tab.fieldKeys ?? tab.columns.map((c) => c.toLowerCase().replaceAll(' ', '')).toList();
  }

  List<List<String>> _tableRows(ModuleTabConfig tab, List<Map<String, dynamic>> items) {
    final keys = _fieldKeys(tab);
    return items.map((item) {
      return keys.map((key) {
        final value = item[key] ?? item[key[0].toLowerCase() + key.substring(1)];
        if (value == null) return '';
        if (value is List) return value.join(', ');
        return value.toString();
      }).toList();
    }).toList();
  }

  Widget _buildStats() {
    if (_summaryLoading) {
      return const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.lg),
        child: ErpDashboardSkeleton(),
      );
    }
    if (_summaryError != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Builder(
          builder: (context) => ErpEmptyState(
            title: context.l10n.couldNotLoadSummary,
            error: _summaryError,
            icon: Icons.cloud_off_outlined,
            action: FilledButton(onPressed: _loadSummary, child: Text(context.l10n.retry)),
          ),
        ),
      );
    }

    final stats = (_summary?['stats'] as Map<String, dynamic>?) ?? _summary ?? {};
    final labels = widget.config.statLabels;
    if (labels == null || labels.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          for (final key in labels.take(4))
            ErpStatCard(
              label: _statLabel(key),
              value: '${stats[key] ?? '—'}',
              icon: Icons.insights_outlined,
            ),
        ],
      ),
    );
  }

  String _statLabel(String key) {
    return key
        .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(0)}')
        .replaceAll('_', ' ')
        .trim()
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Widget _buildTabBody(int index) {
    final tab = widget.config.tabs[index];
    final configId = moduleConfigIdFromTitle(widget.config.title);
    final loading = _tabLoading[index] ?? false;
    final error = _tabErrors[index];
    final items = _tabRows[index] ?? const [];

    if (loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && items.isEmpty) {
      return Builder(
        builder: (context) => ErpEmptyState(
          title: context.l10n.couldNotLoadTab(localizedModuleTab(context.l10n, configId, tab.label)),
          error: error,
          icon: Icons.table_chart_outlined,
          action: FilledButton(onPressed: () => _loadTab(index), child: Text(context.l10n.retry)),
        ),
      );
    }
    if (items.isEmpty) {
      return Builder(
        builder: (context) => ErpEmptyState(
          title: context.l10n.noTabYet(localizedModuleTab(context.l10n, configId, tab.label)),
          message: widget.enableCrud ? context.l10n.recordsWillAppearOnceCreated : context.l10n.noRecordsMatchAccess,
          icon: Icons.inbox_outlined,
        ),
      );
    }

    return ErpDataTable(
      columns: tab.columns.map((c) => localizedModuleColumn(context.l10n, configId, tab.label, c)).toList(),
      rows: _tableRows(tab, items),
      emptyMessage: context.l10n.noTabFound(localizedModuleTab(context.l10n, configId, tab.label)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final configId = moduleConfigIdFromTitle(widget.config.title);
    return ErpPageScaffold(
      eyebrow: localizedModuleEyebrow(l10n, configId),
      title: localizedModuleTitle(l10n, configId),
      subtitle: localizedModuleSubtitle(l10n, configId),
      scrollBody: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStats(),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [for (final tab in widget.config.tabs) Tab(text: localizedModuleTab(l10n, configId, tab.label))],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                for (var i = 0; i < widget.config.tabs.length; i++) _buildTabBody(i),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
