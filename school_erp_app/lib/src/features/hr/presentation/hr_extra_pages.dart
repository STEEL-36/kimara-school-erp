import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_export_helper.dart';
import 'package:school_erp_app/src/features/hr/providers/hr_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
export 'package:school_erp_app/src/features/hr/presentation/hr_workflow_pages.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HrPayrollPage extends ConsumerWidget {
  const HrPayrollPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(hrPayrollRunsProvider);
    return ErpPageScaffold(
      title: context.l10n.hrxPayrollTitle,
      subtitle: context.l10n.hrxPayrollSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: () => _createRun(context, ref),
          icon: const Icon(Icons.play_arrow_outlined, size: 18),
          label: Text(context.l10n.hrxProcessPayroll),
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.hrxCouldNotLoadPayroll,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(hrPayrollRunsProvider), child: Text(context.l10n.retry)),
        ),
        data: (runs) {
          if (runs.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.hrxNoPayrollRuns,
              message: context.l10n.hrxProcessPayrollForCurrentPeriod,
              icon: Icons.payments_outlined,
              action: FilledButton(onPressed: () => _createRun(context, ref), child: Text(context.l10n.hrxProcessPayroll)),
            );
          }
          return ListView.separated(
            itemCount: runs.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final run = runs[index];
              final id = run['id']?.toString() ?? '';
              final label = run['periodLabel']?.toString() ?? run['label']?.toString() ?? context.l10n.hrxPayrollRun;
              final status = run['status']?.toString() ?? '';
              return Card(
                child: ListTile(
                  title: Text(label),
                  subtitle: Text(status),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: id.isEmpty
                      ? null
                      : () => context.go('/hr/payroll/$id/payslips?label=${Uri.encodeComponent(label)}'),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _createRun(BuildContext context, WidgetRef ref) async {
    final period = TextEditingController(text: DateTime.now().toString().substring(0, 7));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.hrxProcessPayroll),
        content: TextField(
          controller: period,
          decoration: InputDecoration(labelText: context.l10n.hrxPeriodLabel, hintText: context.l10n.hrxPeriodLabelHint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.hrxProcess)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(hrRepositoryProvider).createPayrollRun({'periodLabel': period.text.trim()});
      ref.invalidate(hrPayrollRunsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.hrxPayrollRunCreated)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
  }
}

class HrPayslipsPage extends ConsumerWidget {
  const HrPayslipsPage({super.key, required this.payrollRunId, required this.periodLabel});
  final String payrollRunId;
  final String periodLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(hrPayslipsProvider(payrollRunId));
    return ErpPageScaffold(
      title: context.l10n.hrxPayslipsTitle,
      subtitle: periodLabel,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.hrxCouldNotLoadPayslips,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(hrPayslipsProvider(payrollRunId)), child: Text(context.l10n.retry)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(title: context.l10n.hrxNoPayslips, icon: Icons.receipt_long_outlined);
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final slip = items[index];
              final id = slip['id']?.toString() ?? '';
              final name = slip['employeeName']?.toString() ?? context.l10n.hrEmployee;
              final net = slip['netPay']?.toString() ?? slip['netSalary']?.toString() ?? '';
              return Card(
                child: ListTile(
                  title: Text(name),
                  subtitle: Text(net.isEmpty ? '' : context.l10n.hrwNetLine(net)),
                  trailing: IconButton(
                    icon: const Icon(Icons.download_outlined),
                    onPressed: id.isEmpty ? null : () => downloadHrPayslip(ref, context, id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// HrAttendancePage, HrLeavePage, HrReportsPage, HrSelfServicePage,
// HrPerformancePage, HrDisciplinaryPage, HrTrainingPage — see hr_workflow_pages.dart
