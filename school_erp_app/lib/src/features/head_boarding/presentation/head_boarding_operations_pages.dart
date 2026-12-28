import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/head_boarding/data/head_boarding_repository.dart';
import 'package:school_erp_app/src/features/head_boarding/providers/head_boarding_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HeadBoardingHostelsPage extends ConsumerWidget {
  const HeadBoardingHostelsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingHostelsProvider);
    return ErpPageScaffold(
      title: l10n.hbModHostelsTitle,
      subtitle: l10n.hbHostelsPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.hbCouldNotLoadHostels,
          error: e,
          icon: Icons.night_shelter_outlined,
        ),
        data: (items) => Column(
          children: items
              .map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: ErpSectionCard(
                      title: h['name'] as String? ?? l10n.brdHostelFallback,
                      child: Column(children: [
                        _Row(l10n.brdGender, h['gender'] as String? ?? '—'),
                        _Row(l10n.brdRooms, '${h['totalRooms'] ?? '—'}'),
                        _Row(l10n.brdCapacity, l10n.brdCapacityBeds('${h['capacity'] ?? '—'}')),
                        _Row(l10n.brdOccupied, '${h['occupiedBeds'] ?? '—'}'),
                        _Row(l10n.brdAvailable, '${h['availableBeds'] ?? '—'}'),
                        _Row(l10n.brdUtilization, '${h['utilizationPercent'] ?? '—'}%'),
                        _Row(l10n.brdBlocks, (h['blocks'] as List<dynamic>? ?? []).join(', ')),
                      ]),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class HeadBoardingAllocationsPage extends ConsumerStatefulWidget {
  const HeadBoardingAllocationsPage({super.key});
  @override
  ConsumerState<HeadBoardingAllocationsPage> createState() => _HeadBoardingAllocationsPageState();
}

class _HeadBoardingAllocationsPageState extends ConsumerState<HeadBoardingAllocationsPage> {
  final _studentId = TextEditingController();
  final _studentName = TextEditingController();
  final _hostelName = TextEditingController(text: 'Kilimanjaro Hostel');
  final _room = TextEditingController();
  final _bed = TextEditingController();

  @override
  void dispose() {
    _studentId.dispose();
    _studentName.dispose();
    _hostelName.dispose();
    _room.dispose();
    _bed.dispose();
    super.dispose();
  }

  Future<void> _assign() async {
    await ref.read(headBoardingRepositoryProvider).assignBed({
      'studentId': _studentId.text.trim(),
      'studentName': _studentName.text.trim(),
      'hostelId': 'hst-1',
      'hostelName': _hostelName.text.trim(),
      'roomNumber': _room.text.trim(),
      'bedNumber': _bed.text.trim(),
    });
    ref.invalidate(headBoardingAllocationsProvider);
    ref.invalidate(headBoardingDashboardProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.brdBedAssigned)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingAllocationsProvider);
    return ErpPageScaffold(
      title: l10n.hbModAllocationsTitle,
      subtitle: l10n.hbModAllocationsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.brdNewAllocation,
            child: Column(children: [
              TextField(
                controller: _studentId,
                decoration: InputDecoration(labelText: l10n.financeStudentId, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _studentName,
                decoration: InputDecoration(labelText: l10n.studentNameLabel, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _hostelName,
                decoration: InputDecoration(labelText: l10n.brdHostelLabel, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _room,
                decoration: InputDecoration(labelText: l10n.brdRoomNumber, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _bed,
                decoration: InputDecoration(labelText: l10n.brdBedNumber, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: _assign, child: Text(l10n.brdAssignBed)),
            ]),
          ),
          const SizedBox(height: AppSpacing.xl),
          async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(context.l10n.failedWithError('$e')),
            data: (items) => ErpSectionCard(
              title: l10n.brdCurrentAllocations(items.length),
              child: Column(
                children: items
                    .map(
                      (a) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(a['studentName'] as String? ?? ''),
                        subtitle: Text(
                          l10n.brdAllocationDetail(
                            '${a['hostelName']}',
                            '${a['roomNumber']}',
                            '${a['bedNumber']}',
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HeadBoardingTransfersPage extends ConsumerWidget {
  const HeadBoardingTransfersPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingTransfersProvider);
    return ErpPageScaffold(
      title: l10n.hbModTransfersTitle,
      subtitle: l10n.hbTransfersPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.brdCouldNotLoadTransfers,
          error: e,
          icon: Icons.swap_horiz_outlined,
        ),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountTransfers(items.length),
          child: Column(
            children: items
                .map(
                  (t) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t['studentName'] as String? ?? ''),
                    subtitle: Text(
                      l10n.brdTransferDetail(
                        '${t['fromRoom']}',
                        '${t['toRoom']}',
                        '${t['transferDate']}',
                        '${t['reason']}',
                      ),
                    ),
                    isThreeLine: true,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class HeadBoardingStudentsPage extends ConsumerWidget {
  const HeadBoardingStudentsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingStudentsProvider);
    return ErpPageScaffold(
      title: l10n.hbModStudentsTitle,
      subtitle: l10n.hbStudentsPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.brdCouldNotLoadStudents,
          error: e,
          icon: Icons.school_outlined,
        ),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountBoardingStudents(items.length),
          child: Column(
            children: items
                .map(
                  (s) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.brdStudentProfileLine(
                        '${s['fullName']}',
                        '${s['classLabel']}',
                      ),
                    ),
                    subtitle: Text(
                      l10n.brdStudentProfileDetail(
                        '${s['hostelName']}',
                        '${s['roomNumber']}',
                        '${s['bedNumber']}',
                        '${s['parentContact']}',
                        '${s['medicalNotes']}',
                        '${s['allergies']}',
                      ),
                    ),
                    isThreeLine: true,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class HeadBoardingCheckInOutPage extends ConsumerWidget {
  const HeadBoardingCheckInOutPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingCheckInOutProvider);
    return ErpPageScaffold(
      title: l10n.hbModCheckInTitle,
      subtitle: l10n.hbCheckInPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.brdCouldNotLoadRecords,
          error: e,
          icon: Icons.login_outlined,
        ),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountRecords(items.length),
          child: Column(
            children: items
                .map(
                  (c) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${c['studentName']} · ${c['periodType']}'),
                    subtitle: Text(
                      l10n.brdCheckInDetail(
                        '${c['arrivalDate']}',
                        '${c['departureDate'] ?? '—'}',
                        '${c['returnDate'] ?? '—'}',
                        '${c['status']}',
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
