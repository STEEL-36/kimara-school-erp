import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/school_director/data/school_director_repository.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Centralized enterprise reporting — templates, export formats, saved reports.
class EnterpriseReportingHubPage extends ConsumerWidget {
  const EnterpriseReportingHubPage({super.key});

  static const _catalog = [
    _ReportCategory('Academic', Icons.school_outlined, [
      _ReportTemplate('performance', 'Performance report', ['PDF', 'CSV', 'XLSX']),
      _ReportTemplate('examination', 'Examination report', ['PDF', 'CSV']),
      _ReportTemplate('attendance', 'Attendance report', ['PDF', 'CSV', 'XLSX']),
    ]),
    _ReportCategory('Finance', Icons.payments_outlined, [
      _ReportTemplate('collections', 'Collection report', ['PDF', 'CSV', 'XLSX']),
      _ReportTemplate('balances', 'Balances report', ['PDF', 'CSV']),
      _ReportTemplate('aging', 'Aging report', ['PDF', 'CSV', 'XLSX']),
    ]),
    _ReportCategory('Boarding', Icons.night_shelter_outlined, [
      _ReportTemplate('occupancy', 'Occupancy report', ['PDF', 'CSV']),
      _ReportTemplate('movement', 'Movement report', ['PDF', 'CSV']),
    ]),
    _ReportCategory('Security', Icons.security_outlined, [
      _ReportTemplate('gate-activity', 'Gate activity report', ['PDF', 'CSV']),
      _ReportTemplate('visitors', 'Visitor report', ['PDF', 'CSV']),
    ]),
    _ReportCategory('Health', Icons.health_and_safety_outlined, [
      _ReportTemplate('clinic', 'Clinic report', ['PDF', 'CSV']),
      _ReportTemplate('medication', 'Medication report', ['PDF', 'CSV']),
    ]),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.reportsEnterpriseReporting,
      subtitle: l10n.enterpriseReportingSubtitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.reportCenter,
            subtitle: l10n.reportCenterSubtitle,
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/school-director/reports'),
                  icon: const Icon(Icons.bookmark_outline, size: 18),
                  label: Text(l10n.savedReports),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/headmaster/reports'),
                  icon: const Icon(Icons.summarize_outlined, size: 18),
                  label: Text(l10n.headmasterReports),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/audit'),
                  icon: const Icon(Icons.history, size: 18),
                  label: Text(l10n.auditExport),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/workflow'),
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: Text(l10n.workflowPrint),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: l10n.recentReportHistory,
            subtitle: l10n.recentReportHistorySubtitle,
            child: ListTile(
              leading: const Icon(Icons.schedule_outlined),
              title: Text(l10n.scheduledReports),
              subtitle: Text(l10n.scheduledReportsSubtitle),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final category in _catalog) ...[
            Text(category.label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.md),
            ErpSectionCard(
              title: category.label,
              child: Column(
                children: [
                  for (final report in category.reports)
                    ListTile(
                      leading: Icon(category.icon),
                      title: Text(report.label),
                      subtitle: Text(l10n.formatsLabel(report.formats.join(' · '))),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.download_outlined),
                        onSelected: (format) => _export(ref, context, report.id, format),
                        itemBuilder: (_) => [
                          for (final f in report.formats) PopupMenuItem(value: f, child: Text(l10n.exportFormat(f))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }

  Future<void> _export(WidgetRef ref, BuildContext context, String type, String format) async {
    try {
      final result = await ref.read(schoolDirectorRepositoryProvider).exportReport(
            reportType: type,
            format: format.toLowerCase(),
          );
      final content = result['content'] as String?;
      if (content != null && content.isNotEmpty) {
        await Clipboard.setData(ClipboardData(text: content));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.fileCopiedToClipboard('${result['fileName'] ?? type}'))));
        }
        return;
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.exportedFile('${result['fileName'] ?? type}'))));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.exportFailedWithError('$e'))));
      }
    }
  }
}

class _ReportCategory {
  const _ReportCategory(this.label, this.icon, this.reports);
  final String label;
  final IconData icon;
  final List<_ReportTemplate> reports;
}

class _ReportTemplate {
  const _ReportTemplate(this.id, this.label, this.formats);
  final String id;
  final String label;
  final List<String> formats;
}
