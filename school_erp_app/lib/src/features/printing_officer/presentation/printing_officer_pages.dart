import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/printing_officer_module_l10n.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/printing_officer/data/printing_officer_repository.dart';
import 'package:school_erp_app/src/features/printing_officer/providers/printing_officer_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

void _refreshDashboard(WidgetRef ref) => ref.invalidate(printingOfficerDashboardProvider);

class PrintingOfficerQueuePage extends ConsumerWidget {
  const PrintingOfficerQueuePage({super.key});

  Future<void> _complete(WidgetRef ref, String id) async {
    await ref.read(printingOfficerRepositoryProvider).completeJob({'id': id});
    ref.invalidate(printingOfficerJobsProvider);
    _refreshDashboard(ref);
  }

  Future<void> _fail(WidgetRef ref, String id) async {
    await ref.read(printingOfficerRepositoryProvider).markJobFailed({'id': id});
    ref.invalidate(printingOfficerJobsProvider);
    _refreshDashboard(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(printingOfficerJobsProvider);
    return ErpPageScaffold(
      title: localizedPrintingOfficerModuleTitle(l10n, 'queue'),
      subtitle: localizedPrintingOfficerModuleSubtitle(l10n, 'queue'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.poCouldNotLoadQueue, error: e, icon: Icons.print_outlined),
        data: (items) {
          final actionable = items.where((j) => j['status'] == 'APPROVED' || j['status'] == 'PENDING').toList();
          if (actionable.isEmpty && items.isEmpty) {
            return ErpEmptyState(title: l10n.poQueueEmpty, message: l10n.poNoPrintJobs, icon: Icons.check_circle_outline);
          }
          return ErpSectionCard(
            title: l10n.poPrintJobs,
            child: Column(children: items.map((j) {
              final status = j['status'] as String? ?? '';
              final canAct = status == 'APPROVED' || status == 'PENDING';
              return ListTile(
                title: Text('${j['documentName'] ?? ''} (${j['documentType'] ?? ''})'),
                subtitle: Text('Qty ${j['quantity'] ?? 1} · ${j['requestedBy'] ?? ''} · ${j['priority'] ?? ''} · $status'),
                trailing: canAct
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        TextButton(onPressed: () => _complete(ref, j['id'] as String), child: Text(l10n.poComplete)),
                        TextButton(onPressed: () => _fail(ref, j['id'] as String), child: Text(l10n.poFail, style: const TextStyle(color: AppColors.danger))),
                      ])
                    : null,
              );
            }).toList()),
          );
        },
      ),
    );
  }
}

class PrintingOfficerPrintersPage extends ConsumerWidget {
  const PrintingOfficerPrintersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(printingOfficerPrintersProvider);
    return ErpPageScaffold(
      title: localizedPrintingOfficerModuleTitle(l10n, 'printers'),
      subtitle: localizedPrintingOfficerModuleSubtitle(l10n, 'printers'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.poCouldNotLoadPrinters, error: e, icon: Icons.devices_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.poPrinterStatus,
          child: Column(children: items.map((p) => ListTile(
            leading: Icon(
              p['status'] == 'ONLINE' ? Icons.print : Icons.print_disabled,
              color: p['status'] == 'ONLINE' ? AppColors.secondary : AppColors.danger,
            ),
            title: Text(p['printerName'] as String? ?? ''),
            subtitle: Text('${p['location'] ?? ''} · ${p['status'] ?? ''} · Toner ${p['tonerLevel'] ?? '—'}% · Paper ${p['paperStock'] ?? '—'}'),
          )).toList()),
        ),
      ),
    );
  }
}

class PrintingOfficerInventoryPage extends ConsumerWidget {
  const PrintingOfficerInventoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(printingOfficerInventoryProvider);
    return ErpPageScaffold(
      title: localizedPrintingOfficerModuleTitle(l10n, 'inventory'),
      subtitle: localizedPrintingOfficerModuleSubtitle(l10n, 'inventory'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.poCouldNotLoadInventory, error: e, icon: Icons.inventory_2_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.poSupplies,
          child: Column(children: items.map((i) {
            final qty = i['quantity'] as int? ?? 0;
            final reorder = i['reorderLevel'] as int? ?? 0;
            final low = qty <= reorder;
            return ListTile(
              leading: Icon(low ? Icons.warning_amber_outlined : Icons.inventory_2_outlined, color: low ? AppColors.warning : null),
              title: Text(i['itemName'] as String? ?? ''),
              subtitle: Text('${i['itemType'] ?? ''} · $qty ${i['unit'] ?? l10n.poUnits} (${l10n.poReorderAt} $reorder)'),
            );
          }).toList()),
        ),
      ),
    );
  }
}

class PrintingOfficerScanningPage extends ConsumerStatefulWidget {
  const PrintingOfficerScanningPage({super.key});
  @override
  ConsumerState<PrintingOfficerScanningPage> createState() => _PrintingOfficerScanningPageState();
}

class _PrintingOfficerScanningPageState extends ConsumerState<PrintingOfficerScanningPage> {
  final _name = TextEditingController();
  final _location = TextEditingController();
  var _type = 'EXAM_PAPER';

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _archive() async {
    await ref.read(printingOfficerRepositoryProvider).archiveScan({
      'documentName': _name.text.trim(),
      'documentType': _type,
      'archiveLocation': _location.text.trim(),
    });
    ref.invalidate(printingOfficerScansProvider);
    _refreshDashboard(ref);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.poScanArchived)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(printingOfficerScansProvider);
    return ErpPageScaffold(
      title: localizedPrintingOfficerModuleTitle(l10n, 'scanning'),
      subtitle: localizedPrintingOfficerModuleSubtitle(l10n, 'scanning'),
      child: Column(children: [
        ErpSectionCard(title: l10n.poArchiveScan, child: Column(children: [
          TextField(controller: _name, decoration: InputDecoration(labelText: l10n.poFieldDocumentName, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: InputDecoration(labelText: l10n.poFieldDocumentType, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'EXAM_PAPER', child: Text(l10n.poDocTypeExamPaper)),
              DropdownMenuItem(value: 'REPORT_CARD', child: Text(l10n.poDocTypeReportCard)),
              DropdownMenuItem(value: 'CERTIFICATE', child: Text(l10n.poDocTypeCertificate)),
              DropdownMenuItem(value: 'OTHER', child: Text(l10n.poDocTypeOther)),
            ],
            onChanged: (v) => setState(() => _type = v ?? 'EXAM_PAPER'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _location, decoration: InputDecoration(labelText: l10n.poFieldArchiveLocation, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _archive, child: Text(l10n.poArchiveScan)),
        ])),
        const SizedBox(height: AppSpacing.lg),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErpEmptyState(title: l10n.poCouldNotLoadScans, error: e, icon: Icons.document_scanner_outlined),
          data: (items) => ErpSectionCard(
            title: l10n.poScanArchiveSection,
            child: Column(children: items.map((s) => ListTile(
              title: Text(s['documentName'] as String? ?? ''),
              subtitle: Text('${s['documentType'] ?? ''} · ${s['archiveLocation'] ?? ''} · ${s['scanDate'] ?? ''} · ${s['scannedBy'] ?? ''}'),
            )).toList()),
          ),
        ),
      ]),
    );
  }
}

class PrintingOfficerLogsPage extends ConsumerWidget {
  const PrintingOfficerLogsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(printingOfficerLogsProvider);
    return ErpPageScaffold(
      title: localizedPrintingOfficerModuleTitle(l10n, 'logs'),
      subtitle: localizedPrintingOfficerModuleSubtitle(l10n, 'logs'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.poCouldNotLoadLogs, error: e, icon: Icons.history_outlined),
        data: (items) => items.isEmpty
            ? ErpEmptyState(title: l10n.poNoPrintLogs, message: l10n.poCompletedJobsAppear, icon: Icons.history_outlined)
            : ErpSectionCard(
                title: l10n.poPrintHistory,
                child: Column(children: items.map((l) => ListTile(
                      title: Text(l['documentName'] as String? ?? ''),
                      subtitle: Text('${l['documentType'] ?? ''} · Qty ${l['quantity'] ?? 1} · ${l['requestedBy'] ?? ''} · ${l['printDate'] ?? ''}'),
                    )).toList()),
              ),
      ),
    );
  }
}

class PrintingOfficerReportsPage extends ConsumerWidget {
  const PrintingOfficerReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(printingOfficerReportsProvider);
    return ErpPageScaffold(
      title: localizedPrintingOfficerModuleTitle(l10n, 'reports'),
      subtitle: localizedPrintingOfficerModuleSubtitle(l10n, 'reports'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.poCouldNotLoadReports, error: e, icon: Icons.assessment_outlined),
        data: (data) {
          final summary = data['printJobSummary'] as Map<String, dynamic>? ?? {};
          return Column(children: [
            ErpSectionCard(title: l10n.poJobSummary, child: Column(children: [
              _InfoRow(l10n.poTotalJobs, '${summary['total'] ?? '—'}'),
              _InfoRow(l10n.poExamPapers, '${summary['examPapers'] ?? '—'}'),
              _InfoRow(l10n.poReportCards, '${summary['reportCards'] ?? '—'}'),
              _InfoRow(l10n.poCertificates, '${summary['certificates'] ?? '—'}'),
            ])),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.poRecentActivity, child: Column(children: [
              _InfoRow(l10n.poPrintLogEntries, '${(data['printLogs'] as List<dynamic>? ?? []).length}'),
              _InfoRow(l10n.poArchivedScans, '${(data['scanArchive'] as List<dynamic>? ?? []).length}'),
            ])),
          ]);
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [SizedBox(width: 140, child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))), Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)))]));
}
