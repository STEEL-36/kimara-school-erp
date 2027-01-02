import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/parent_module_l10n.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';
import 'package:school_erp_app/src/design_system/enterprise/enterprise_timeline_card.dart';
import 'package:school_erp_app/src/features/parent/config/parent_modules.dart';
import 'package:school_erp_app/src/features/parent/data/parent_repository.dart';
import 'package:school_erp_app/src/features/parent/presentation/parent_shared_widgets.dart';
import 'package:school_erp_app/src/features/parent/providers/parent_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_date_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ParentHubPage extends ConsumerWidget {
  const ParentHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.parentModulesTitle,
      subtitle: l10n.parentModulesSubtitle,
      showBack: true,
      child: FedenaModuleGrid(
        useListLayout: ErpBreakpoints.isMobile(context),
        modules: ParentModules.all
            .map(
              (m) => (
                label: localizedParentModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedParentModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.go(route),
      ),
    );
  }
}

class ParentLeavePage extends ConsumerStatefulWidget {
  const ParentLeavePage({super.key});

  @override
  ConsumerState<ParentLeavePage> createState() => _ParentLeavePageState();
}

class _ParentLeavePageState extends ConsumerState<ParentLeavePage> {
  static const _leaveReasons = <String, String>{
    'FAMILY_EVENT': 'Family Event',
    'MEDICAL': 'Medical / Illness',
    'MEDICAL_APPOINTMENT': 'Medical Appointment',
    'HOSPITAL_TREATMENT': 'Hospital Treatment',
    'TRAVEL': 'Travel',
    'RELIGIOUS': 'Religious Observance',
    'EMERGENCY': 'Family Emergency',
    'OTHER': 'Other',
  };

  final _detailsCtrl = TextEditingController();
  final _guardianCollectorCtrl = TextEditingController();
  final _startCtrl = TextEditingController();
  final _endCtrl = TextEditingController();
  var _reasonCode = 'FAMILY_EVENT';
  var _saving = false;

  @override
  void dispose() {
    _detailsCtrl.dispose();
    _guardianCollectorCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final leaveAsync = ref.watch(parentLeaveListProvider);
    return ErpPageScaffold(
      scrollBody: true,
      title: l10n.parentModLeaveTitle,
      subtitle: l10n.parentModLeaveSubtitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.parentNewRequest,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _reasonCode,
                  decoration: InputDecoration(labelText: l10n.reasonLabel),
                  items: _leaveReasons.entries
                      .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setState(() => _reasonCode = v ?? _reasonCode),
                ),
                const SizedBox(height: AppSpacing.sm),
                ErpDateField(
                  controller: _startCtrl,
                  label: l10n.examinationsStartDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 7)),
                ),
                const SizedBox(height: AppSpacing.sm),
                ErpDateField(
                  controller: _endCtrl,
                  label: l10n.examinationsEndDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 7)),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _detailsCtrl,
                  decoration: const InputDecoration(labelText: 'Details / explanation'),
                  maxLines: 2,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _guardianCollectorCtrl,
                  decoration: const InputDecoration(labelText: 'Person picking up student (Optional)'),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.submit),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          leaveAsync.when(
            loading: () => const ErpListSkeleton(),
            error: (e, _) => ErpEmptyState(title: l10n.error, error: e),
            data: (items) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  () {
                    final item = items[i];
                    final from = '${item['departureDate'] ?? item['startDate'] ?? ''}';
                    final to = '${item['returnDate'] ?? item['endDate'] ?? ''}';
                    final stage = '${item['currentStage'] ?? ''}';
                    final gatePass = '${item['gatePassNumber'] ?? ''}';
                    final extra = [
                      if (stage.isNotEmpty) 'Stage: $stage',
                      if (gatePass.isNotEmpty) 'Gate pass: $gatePass',
                    ].join(' · ');
                    return EnterpriseTimelineCard(
                      title: '${_leaveReasons[item['reason']] ?? item['reason'] ?? l10n.parentModLeaveTitle}',
                      subtitle: '${l10n.parentDateRange(from, to)}${extra.isEmpty ? '' : '\n$extra'}',
                      status: item['status']?.toString(),
                      leading: const Icon(Icons.event_busy_outlined),
                    );
                  }(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final studentId = useParentStudentId(ref);
    if (studentId == null) return;
    final departure = _startCtrl.text.trim();
    final returnDate = _endCtrl.text.trim();
    if (departure.isEmpty || returnDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both departure and return dates.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(parentRepositoryProvider).createLeave({
        'studentId': studentId,
        'departureDate': departure,
        'returnDate': returnDate,
        'reason': _reasonCode,
        'details': _detailsCtrl.text.trim(),
        if (_guardianCollectorCtrl.text.trim().isNotEmpty)
          'guardianCollectingStudent': _guardianCollectorCtrl.text.trim(),
      });
      _detailsCtrl.clear();
      _guardianCollectorCtrl.clear();
      ref.invalidate(parentLeaveListProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.parentLeaveRequestSubmitted)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class ParentProfilePage extends ConsumerWidget {
  const ParentProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.parentModProfileTitle,
      showBack: true,
      scrollBody: false,
      child: ParentStudentScope(
        builder: (_, ref, studentId) {
          final async = ref.watch(parentProfileProvider(studentId));
          return _ParentDataPage(
            async: async,
            onRetry: () => ref.invalidate(parentProfileProvider(studentId)),
            builder: (data) => ListView(
              children: [
                ErpSectionCard(
                  title: l10n.studentLabel,
                  child: Column(
                    children: [
                      _infoRow(l10n.nameLabel, data['fullName']),
                      _infoRow(l10n.admissionNoShort, data['admissionNumber']),
                      _infoRow(l10n.hmClass, data['className']),
                      _infoRow(l10n.hmStream, data['streamName']),
                      _infoRow(l10n.hmStatus, data['studentStatus']),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ParentAttendancePage extends ConsumerWidget {
  const ParentAttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navAttendance,
      showBack: true,
      scrollBody: false,
      child: ParentStudentScope(
        builder: (_, ref, studentId) {
          final async = ref.watch(parentAttendanceProvider(studentId));
          return _ParentDataPage(
            async: async,
            onRetry: () => ref.invalidate(parentAttendanceProvider(studentId)),
            builder: (data) {
              final summary = data['summary'] as Map<String, dynamic>? ?? data;
              final items = (data['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
              return ListView(
                children: [
                  ErpSectionCard(
                    title: l10n.hmSummary,
                    child: Column(
                      children: [
                        _infoRow(l10n.classTeacherAttendancePercent, summary['percent'] ?? summary['attendancePercent']),
                        _infoRow(l10n.parentPresentDays, summary['present']),
                        _infoRow(l10n.parentAbsentDays, summary['absent']),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final item in items)
                    EnterpriseTimelineCard(
                      title: item['date']?.toString() ?? '',
                      subtitle: item['className']?.toString(),
                      status: item['status']?.toString(),
                      leading: const Icon(Icons.fact_check_outlined),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class ParentAcademicsPage extends ConsumerWidget {
  const ParentAcademicsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.parentModResultsTitle,
      subtitle: l10n.parentModResultsSubtitle,
      showBack: true,
      scrollBody: false,
      child: ParentStudentScope(
        builder: (_, ref, studentId) {
          final async = ref.watch(parentAcademicsProvider(studentId));
          final nectaItems = ref.watch(parentNectaResultsProvider(studentId)).valueOrNull ?? const [];
          return _ParentDataPage(
            async: async,
            onRetry: () {
              ref.invalidate(parentAcademicsProvider(studentId));
              ref.invalidate(parentNectaResultsProvider(studentId));
            },
            builder: (data) {
              final results = (data['results'] as List<dynamic>? ?? data['recentResults'] as List<dynamic>? ?? [])
                  .cast<Map<String, dynamic>>();
              final reportCards =
                  (data['reportCards'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
              return ListView(
                children: [
                  if (nectaItems.isNotEmpty) ...[
                    ErpSectionCard(
                      title: 'Official NECTA Results (${nectaItems.length})',
                      child: Column(
                        children: [
                          for (final nr in nectaItems)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                child: Text('${nr['division'] ?? '—'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              ),
                              title: Text('${nr['examLevel'] ?? 'CSEE'} · ${nr['candidateNumber'] ?? ''} (${nr['academicYear'] ?? ''})'),
                              subtitle: Text(
                                'Division ${nr['division'] ?? '—'} · Points: ${nr['points'] ?? '—'}'
                                '${nr['grades'] is Map && (nr['grades'] as Map).isNotEmpty ? '\nSubjects: ${(nr['grades'] as Map).entries.map((e) => '${e.key}:${e.value}').join(' · ')}' : ''}',
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (reportCards.isNotEmpty) ...[
                    ErpSectionCard(
                      title: l10n.reportCardsTitle,
                      child: Column(
                        children: [
                          for (final card in reportCards)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.description_outlined),
                              title: Text(
                                l10n.parentReportCardTitle(
                                  '${card['term'] ?? l10n.marksApprovalTerm}',
                                  '${card['academicYear'] ?? ''}',
                                ),
                              ),
                              subtitle: Text(
                                l10n.parentReportCardSubtitle(
                                  '${card['className'] ?? ''}',
                                  '${card['streamName'] ?? ''}',
                                  '${card['average'] ?? '—'}',
                                  '${card['grade'] ?? '—'}',
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.download_outlined),
                                tooltip: l10n.admissionDownloadPdf,
                                onPressed: () => _downloadReportCard(context, ref, studentId, card),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  for (final r in results)
                    EnterpriseTimelineCard(
                      title: r['examName']?.toString() ?? r['exam']?.toString() ?? r['subject']?.toString() ?? l10n.parentResultFallback,
                      subtitle: '${r['grade'] ?? ''} · ${r['average'] ?? r['score'] ?? ''}',
                      leading: const Icon(Icons.grade_outlined),
                    ),
                  if (results.isEmpty && reportCards.isEmpty)
                    ErpEmptyState(title: l10n.resultProcessingNoResultsYet, icon: Icons.grade_outlined),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

Future<void> _downloadReportCard(
  BuildContext context,
  WidgetRef ref,
  String studentId,
  Map<String, dynamic> card,
) async {
  final reportCardId = card['id']?.toString() ?? '';
  if (reportCardId.isEmpty) return;
  try {
    final result = await ref.read(parentRepositoryProvider).exportReportCard(
          studentId: studentId,
          reportCardId: reportCardId,
        );
    final contentBase64 = result['contentBase64'] as String?;
    if (contentBase64 != null && contentBase64.isNotEmpty) {
      downloadFile(
        bytes: base64Decode(contentBase64),
        filename: result['fileName'] as String? ?? 'report-card.pdf',
        mimeType: result['contentType'] as String? ?? 'application/pdf',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.reportCardsPdfDownloaded)));
      }
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }
}

class ParentFeesPage extends ConsumerWidget {
  const ParentFeesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.parentModFeesTitle,
      showBack: true,
      scrollBody: false,
      child: ParentStudentScope(
        builder: (_, ref, studentId) {
          final async = ref.watch(parentFeesProvider(studentId));
          return _ParentDataPage(
            async: async,
            onRetry: () => ref.invalidate(parentFeesProvider(studentId)),
            builder: (data) {
              final invoices = (data['invoices'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
              final payments = (data['payments'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
              final summary = (data['summary'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
              final totalDue = summary['totalFeesTzs'] ?? data['totalFeesTzs'] ?? data['totalDue'] ?? data['amountDue'];
              final totalPaid = summary['amountPaidTzs'] ?? data['amountPaidTzs'] ?? data['totalPaid'] ?? data['amountPaid'];
              final outstanding = summary['balanceTzs'] ?? data['balanceTzs'] ?? data['outstanding'] ?? data['balance'];
              final bankControlNo = summary['bankControlNumber']?.toString() ??
                  (invoices.isNotEmpty ? invoices.first['bankControlNumber']?.toString() : null);
              return ListView(
                children: [
                  ErpSectionCard(
                    title: l10n.parentBalance,
                    child: Column(
                      children: [
                        if (bankControlNo != null && bankControlNo.isNotEmpty)
                          _infoRow('Permanent Bank Control No.', bankControlNo),
                        _infoRow(l10n.parentTotalDue, _tzs(totalDue)),
                        _infoRow(l10n.paidLabel, _tzs(totalPaid)),
                        _infoRow(l10n.financeOutstanding, _tzs(outstanding)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final inv in invoices) ...[
                    Builder(
                      builder: (context) {
                        final paid = double.tryParse('${inv['amountPaid'] ?? 0}') ?? 0;
                        final status = '${inv['status'] ?? ''}'.toUpperCase();
                        final invId = inv['id']?.toString() ?? '';
                        final hasPayment = paid > 0 || status == 'PAID' || status == 'PARTIAL';
                        return EnterpriseTimelineCard(
                          title: '${inv['installmentLabel'] ?? inv['invoiceNo'] ?? l10n.invoiceLabel}',
                          subtitle:
                              '${inv['invoiceNo'] ?? ''} · ${_tzs(inv['amountDue'])}'
                              '${inv['feeCategory'] != null ? ' · ${inv['feeCategory']}' : ''}'
                              '${inv['dueDate'] != null ? ' · Due ${inv['dueDate']}' : ''}',
                          status: inv['status']?.toString(),
                          leading: const Icon(Icons.receipt_long_outlined),
                          trailing: hasPayment && invId.isNotEmpty
                              ? TextButton.icon(
                                  onPressed: () => context.push('/finance/receipt/$invId'),
                                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                                  label: const Text('Receipt'),
                                )
                              : null,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (payments.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    ErpSectionCard(
                      title: 'Official Payment Receipts',
                      child: Column(
                        children: [
                          for (final p in payments)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.verified_outlined),
                              title: Text('Receipt · ${_tzs(p['amount'])} (${p['method'] ?? 'BANK'})'),
                              subtitle: Text(
                                '${p['invoiceNo'] ?? p['invoiceId'] ?? ''}'
                                '${p['controlNumber'] != null ? ' · Ctrl ${p['controlNumber']}' : ''}'
                                '${p['paidAt'] != null ? ' · ${p['paidAt']}' : (p['createdAt'] != null ? ' · ${p['createdAt']}' : '')}',
                              ),
                              trailing: FilledButton.tonalIcon(
                                onPressed: () {
                                  final invId = '${p['invoiceId'] ?? ''}';
                                  final payId = '${p['id'] ?? ''}';
                                  if (invId.isEmpty) return;
                                  context.push('/finance/receipt/$invId?paymentId=$payId');
                                },
                                icon: const Icon(Icons.receipt_outlined, size: 16),
                                label: const Text('View / PDF'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class ParentHealthPage extends ConsumerWidget {
  const ParentHealthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navHealth,
      showBack: true,
      scrollBody: false,
      child: ParentStudentScope(
        builder: (_, ref, studentId) {
          final async = ref.watch(parentHealthProvider(studentId));
          return _ParentDataPage(
            async: async,
            onRetry: () => ref.invalidate(parentHealthProvider(studentId)),
            builder: (data) {
              final visits = (data['visits'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
              return ListView(
                children: [
                  for (final v in visits)
                    EnterpriseTimelineCard(
                      title: v['reason']?.toString() ?? l10n.parentClinicVisit,
                      subtitle: v['date']?.toString(),
                      status: v['status']?.toString(),
                      leading: const Icon(Icons.local_hospital_outlined),
                    ),
                  if (visits.isEmpty) ErpEmptyState(title: l10n.student360NoHealthRecords, icon: Icons.local_hospital_outlined),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class ParentDisciplinePage extends ConsumerWidget {
  const ParentDisciplinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navDiscipline,
      showBack: true,
      scrollBody: false,
      child: ParentStudentScope(
        builder: (_, ref, studentId) {
          final async = ref.watch(parentDisciplineProvider(studentId));
          return _ParentDataPage(
            async: async,
            onRetry: () => ref.invalidate(parentDisciplineProvider(studentId)),
            builder: (data) {
              final cases = (data['cases'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
              return ListView(
                children: [
                  for (final c in cases)
                    EnterpriseTimelineCard(
                      title: c['title']?.toString() ?? c['incident']?.toString() ?? l10n.parentDisciplineCase,
                      subtitle: c['date']?.toString(),
                      status: c['status']?.toString(),
                      leading: const Icon(Icons.gavel_outlined),
                    ),
                  if (cases.isEmpty) ErpEmptyState(title: l10n.student360NoDisciplineRecords, icon: Icons.gavel_outlined),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class ParentTransportPage extends ConsumerWidget {
  const ParentTransportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navTransport,
      showBack: true,
      child: ParentStudentScope(
        builder: (_, ref, studentId) {
          final async = ref.watch(parentTransportProvider(studentId));
          return _ParentDataPage(
            async: async,
            onRetry: () => ref.invalidate(parentTransportProvider(studentId)),
            builder: (data) => ErpSectionCard(
              title: l10n.parentRouteDetails,
              child: Column(
                children: [
                  _infoRow(l10n.parentRouteLabel, data['routeName'] ?? data['route']),
                  _infoRow(l10n.parentVehicleLabel, data['vehicle']),
                  _infoRow(l10n.parentDriverLabel, data['driverName']),
                  _infoRow(l10n.parentPickupLabel, data['pickupPoint']),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ParentAnnouncementsPage extends ConsumerWidget {
  const ParentAnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(parentAnnouncementsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.parentModAnnouncementsTitle,
      showBack: true,
      child: async.when(
        loading: () => const ErpListSkeleton(),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e),
        data: (items) => ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, i) {
            final a = items[i];
            return EnterpriseTimelineCard(
              title: '${a['title']}',
              subtitle: '${a['category'] ?? ''} · ${a['date'] ?? ''}',
              leading: const Icon(Icons.campaign_outlined),
            );
          },
        ),
      ),
    );
  }
}

class ParentMessagesPage extends ConsumerStatefulWidget {
  const ParentMessagesPage({super.key});

  @override
  ConsumerState<ParentMessagesPage> createState() => _ParentMessagesPageState();
}

class _ParentMessagesPageState extends ConsumerState<ParentMessagesPage> {
  final _subjectCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  var _sending = false;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(parentMessagesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.parentModMessagesTitle,
      showBack: true,
      child: Column(
        children: [
          ErpSectionCard(
            title: l10n.hmSendMessage,
            child: Column(
              children: [
                TextField(controller: _subjectCtrl, decoration: InputDecoration(labelText: l10n.subjectLabel)),
                const SizedBox(height: AppSpacing.sm),
                TextField(controller: _bodyCtrl, decoration: InputDecoration(labelText: l10n.message), maxLines: 3),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _sending ? null : _send,
                  child: _sending
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.send),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: async.when(
              loading: () => const ErpListSkeleton(),
              error: (e, _) => ErpEmptyState(title: l10n.error, error: e),
              data: (items) => ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, i) {
                  final m = items[i];
                  return EnterpriseTimelineCard(
                    title: m['subject']?.toString() ?? l10n.message,
                    subtitle: '${m['from'] ?? ''} · ${m['preview'] ?? m['body'] ?? ''}',
                    leading: Icon(m['isRead'] == true ? Icons.mark_email_read_outlined : Icons.mark_email_unread_outlined),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    try {
      await ref.read(parentRepositoryProvider).sendMessage({
        'subject': _subjectCtrl.text.trim(),
        'body': _bodyCtrl.text.trim(),
      });
      ref.invalidate(parentMessagesProvider);
      _subjectCtrl.clear();
      _bodyCtrl.clear();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.parentMessageSent)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}

class ParentEventsPage extends ConsumerWidget {
  const ParentEventsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(parentEventsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.parentUpcomingEvents,
      showBack: true,
      child: async.when(
        loading: () => const ErpListSkeleton(),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e),
        data: (items) => ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, i) {
            final e = items[i];
            return EnterpriseTimelineCard(
              title: '${e['title']}',
              subtitle: '${e['date'] ?? ''} · ${e['location'] ?? ''}',
              leading: const Icon(Icons.event_outlined),
            );
          },
        ),
      ),
    );
  }
}

class ParentContactPage extends ConsumerStatefulWidget {
  const ParentContactPage({super.key});

  @override
  ConsumerState<ParentContactPage> createState() => _ParentContactPageState();
}

class _ParentContactPageState extends ConsumerState<ParentContactPage> {
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _topicCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _topicCtrl.dispose();
    _dateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitContactUpdate() async {
    setState(() => _saving = true);
    try {
      await ref.read(parentRepositoryProvider).requestContactUpdate({
        if (_phoneCtrl.text.trim().isNotEmpty) 'phone': _phoneCtrl.text.trim(),
        if (_emailCtrl.text.trim().isNotEmpty) 'email': _emailCtrl.text.trim(),
        if (_addressCtrl.text.trim().isNotEmpty) 'address': _addressCtrl.text.trim(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.parentContactUpdateSubmitted)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _submitMeeting() async {
    setState(() => _saving = true);
    try {
      await ref.read(parentRepositoryProvider).requestMeeting({
        'topic': _topicCtrl.text.trim().isEmpty ? context.l10n.parentMeetingDefaultTopic : _topicCtrl.text.trim(),
        'preferredDate': _dateCtrl.text.trim(),
        'notes': _notesCtrl.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.parentMeetingRequestSubmitted)));
        _topicCtrl.clear();
        _dateCtrl.clear();
        _notesCtrl.clear();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.parentContactSchoolTitle,
      subtitle: l10n.parentContactSchoolSubtitle,
      showBack: true,
      child: ListView(
        children: [
          ErpSectionCard(
            title: l10n.parentUpdateContactDetails,
            child: Column(
              children: [
                TextField(controller: _phoneCtrl, decoration: InputDecoration(labelText: l10n.admitPhone)),
                const SizedBox(height: AppSpacing.sm),
                TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: l10n.email)),
                const SizedBox(height: AppSpacing.sm),
                TextField(controller: _addressCtrl, decoration: InputDecoration(labelText: l10n.hmAddress)),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _saving ? null : _submitContactUpdate,
                  child: _saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.parentSubmitUpdate),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: l10n.parentRequestMeeting,
            child: Column(
              children: [
                TextField(controller: _topicCtrl, decoration: InputDecoration(labelText: l10n.subjectTeacherTopic)),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _dateCtrl,
                  decoration: InputDecoration(labelText: l10n.parentPreferredDate, hintText: l10n.parentPreferredDateHint),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(controller: _notesCtrl, decoration: InputDecoration(labelText: l10n.notesLabel), maxLines: 3),
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonal(onPressed: _saving ? null : _submitMeeting, child: Text(l10n.parentRequestMeeting)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParentDataPage extends StatelessWidget {
  const _ParentDataPage({required this.async, required this.onRetry, required this.builder});

  final AsyncValue<Map<String, dynamic>> async;
  final VoidCallback onRetry;
  final Widget Function(Map<String, dynamic> data) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return async.when(
      loading: () => const ErpListSkeleton(),
      error: (e, _) => ErpEmptyState(
        title: l10n.couldNotLoadData,
        error: e,
        icon: Icons.cloud_off_outlined,
        action: FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
      ),
      data: builder,
    );
  }
}

Widget _infoRow(String label, Object? value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text('${value ?? '—'}', style: const TextStyle(fontWeight: FontWeight.w600))],
      ),
    );

String _tzs(dynamic v) {
  if (v == null) return '—';
  final n = v is num ? v.toInt() : int.tryParse('$v');
  if (n == null) return '$v';
  if (n == 0) return 'TZS 0';
  if (n >= 1000000) return 'TZS ${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return 'TZS ${(n / 1000).toStringAsFixed(0)}K';
  return 'TZS $n';
}
