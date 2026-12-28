import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/student_leave/providers/student_leave_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';

class StudentLeaveReportsPage extends ConsumerStatefulWidget {
  const StudentLeaveReportsPage({super.key});

  @override
  ConsumerState<StudentLeaveReportsPage> createState() => _StudentLeaveReportsPageState();
}

class _StudentLeaveReportsPageState extends ConsumerState<StudentLeaveReportsPage> {
  String _type = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reportAsync = ref.watch(leaveReportsProvider(_type == 'all' ? null : _type));

    return ErpPageScaffold(
      title: l10n.slrLeaveReportsTitle,
      subtitle: l10n.slrLeaveReportsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: InputDecoration(labelText: l10n.slrReportType, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'all', child: Text(l10n.slrAllRequests)),
              DropdownMenuItem(value: 'medical', child: Text(l10n.slrMedicalLeave)),
              DropdownMenuItem(value: 'boarding', child: Text(l10n.slrBoardingLeave)),
              DropdownMenuItem(value: 'rejected', child: Text(l10n.slrRejected)),
            ],
            onChanged: (v) => setState(() => _type = v ?? 'all'),
          ),
          const SizedBox(height: 16),
          reportAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(l10n.failedWithError('$e')),
            data: (report) {
              final summary = Map<String, dynamic>.from(report['summary'] as Map? ?? {});
              final items = (report['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
              return ErpSectionCard(
                title: l10n.summary,
                subtitle: l10n.slrRecordsCount('${summary['total'] ?? 0}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.slrApprovedRejectedPending(
                        '${summary['approved']}',
                        '${summary['rejected']}',
                        '${summary['pending']}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...items.take(20).map(
                          (l) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.slrStudentStatus('${l['studentName']}', '${l['status']}')),
                            subtitle: Text('${l['reason']} · ${l['departureDate']}'),
                          ),
                        ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
