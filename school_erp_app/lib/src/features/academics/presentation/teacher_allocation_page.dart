import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/curriculum.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';

final _allocationFiltersProvider = StateProvider<Map<String, String>>((ref) => {});

/// Teacher Allocation Center — extends existing TeacherAllocation (no duplicate module).
class TeacherAllocationPage extends ConsumerWidget {
  const TeacherAllocationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(_allocationFiltersProvider);
    final role = ref.watch(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final allocationsAsync = ref.watch(teacherAllocationsProvider);
    final analyticsAsync = ref.watch(_allocationAnalyticsProvider(role));

    return ErpPageScaffold(
      title: context.l10n.teacherAllocationCenterTitle,
      subtitle: context.l10n.teacherAllocationCenterSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: () => _showCreateDialog(context, ref, role),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.teacherAllocationNewAllocation),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FilterBar(filters: filters, onChanged: (f) => ref.read(_allocationFiltersProvider.notifier).state = f),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: allocationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
              data: (allocations) {
                final filtered = _applyFilters(allocations, filters);
                final totalHours = filtered.fold<int>(0, (sum, a) => sum + a.weeklyHours);
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _AllocationStatsRow(
                        allocationCount: filtered.length,
                        weeklyHours: totalHours,
                        analyticsAsync: analyticsAsync,
                      ),
                    ),
                    if (filtered.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: ErpEmptyState(
                          title: context.l10n.teacherAllocationNoAllocations,
                          message: context.l10n.teacherAllocationNoAllocationsMessage,
                          icon: Icons.person_outline,
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.only(top: AppSpacing.lg),
                        sliver: SliverList.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                          itemBuilder: (_, i) => _AllocationCard(allocation: filtered[i]),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<TeacherAllocation> _applyFilters(List<TeacherAllocation> items, Map<String, String> f) {
    return items.where((a) {
      if (f['teacher']?.isNotEmpty == true && !a.teacherName.toLowerCase().contains(f['teacher']!.toLowerCase())) return false;
      if (f['subject']?.isNotEmpty == true && !a.subjectName.toLowerCase().contains(f['subject']!.toLowerCase())) return false;
      if (f['class']?.isNotEmpty == true && a.className != f['class']) return false;
      if (f['stream']?.isNotEmpty == true && a.streamName != f['stream']) return false;
      if (f['academicYear']?.isNotEmpty == true && a.academicYear != f['academicYear']) return false;
      if (f['term']?.isNotEmpty == true && a.term != f['term']) return false;
      return true;
    }).toList();
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref, String role) async {
    final teacherId = TextEditingController();
    final teacherName = TextEditingController();
    final subjectName = TextEditingController();
    String? selectedClass;
    final streamName = TextEditingController();
    final weeklyHours = TextEditingController(text: '4');
    final academicYear = TextEditingController();
    final term = TextEditingController();
    final overrideReason = TextEditingController();
    var forceOverride = false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          selectedClass ??= ref.read(academicClassOptionsProvider).firstOrNull;
          return StatefulBuilder(
            builder: (ctx, setLocal) => AlertDialog(
          title: Text(context.l10n.teacherAllocationCreateAllocation),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: teacherId, decoration: InputDecoration(labelText: context.l10n.teacherAllocationTeacherId)),
                TextField(controller: teacherName, decoration: InputDecoration(labelText: context.l10n.teacherAllocationTeacherName)),
                TextField(controller: subjectName, decoration: InputDecoration(labelText: context.l10n.teacherAllocationSubject)),
                AcademicClassDropdown(
                  value: selectedClass,
                  label: context.l10n.teacherAllocationClass,
                  onChanged: (v) => setLocal(() => selectedClass = v),
                ),
                TextField(controller: streamName, decoration: InputDecoration(labelText: context.l10n.hmStream)),
                TextField(controller: weeklyHours, decoration: InputDecoration(labelText: context.l10n.teacherAllocationWeeklyHours), keyboardType: TextInputType.number),
                TextField(controller: academicYear, decoration: InputDecoration(labelText: context.l10n.admitAcademicYear)),
                TextField(controller: term, decoration: InputDecoration(labelText: context.l10n.marksApprovalTerm)),
                CheckboxListTile(
                  value: forceOverride,
                  onChanged: (v) => setLocal(() => forceOverride = v ?? false),
                  title: Text(context.l10n.teacherAllocationOverrideLimits),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                if (forceOverride)
                  TextField(controller: overrideReason, decoration: InputDecoration(labelText: context.l10n.teacherAllocationOverrideReason)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.teacherAllocationAllocate)),
          ],
            ),
          );
        },
      ),
    );

    if (ok != true) {
      for (final c in [teacherId, teacherName, subjectName, streamName, weeklyHours, academicYear, term, overrideReason]) {
        c.dispose();
      }
      return;
    }

    try {
      if (teacherId.text.trim().isNotEmpty) {
        final validation = await ref.read(academicStructureRepositoryProvider).validateAllocationQualification(
              roleHeader: role,
              teacherId: teacherId.text.trim(),
              subjectName: subjectName.text.trim(),
            );
        if (validation['qualified'] != true && !forceOverride && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(validation['message']?.toString() ?? context.l10n.teacherAllocationTeacherNotQualified)),
          );
        }
      }
      await ref.read(academicStructureRepositoryProvider).createTeacherAllocation(
            roleHeader: role,
            forceOverride: forceOverride,
            body: {
              'teacherId': teacherId.text.trim(),
              'teacherName': teacherName.text.trim(),
              'subjectName': subjectName.text.trim(),
              'className': selectedClass?.trim() ?? '',
              'streamName': streamName.text.trim(),
              'weeklyHours': int.tryParse(weeklyHours.text) ?? 4,
              'academicYear': academicYear.text.trim(),
              'term': term.text.trim(),
              'topicsTotal': 40,
              if (forceOverride) 'overrideReason': overrideReason.text.trim(),
            },
          );
      ref.invalidate(teacherAllocationsProvider);
      ref.invalidate(_allocationAnalyticsProvider(role));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
    for (final c in [teacherId, teacherName, subjectName, streamName, weeklyHours, academicYear, term, overrideReason]) {
      c.dispose();
    }
  }
}

final _allocationAnalyticsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, role) async {
  return ref.watch(academicStructureRepositoryProvider).allocationAnalytics(roleHeader: role);
});

class _AllocationStatsRow extends StatelessWidget {
  const _AllocationStatsRow({
    required this.allocationCount,
    required this.weeklyHours,
    required this.analyticsAsync,
  });

  final int allocationCount;
  final int weeklyHours;
  final AsyncValue<Map<String, dynamic>> analyticsAsync;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth > 720 ? 200.0 : constraints.maxWidth;
        Widget card(Widget child) => SizedBox(width: cardWidth, child: child);

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            card(ErpStatCard(
              label: context.l10n.teacherAllocationAllocations,
              value: '$allocationCount',
              icon: Icons.assignment_outlined,
              accentColor: AppColors.info,
            )),
            card(ErpStatCard(
              label: context.l10n.teacherAllocationWeeklyHoursLabel,
              value: '$weeklyHours',
              icon: Icons.schedule_outlined,
              accentColor: SisTheme.primary,
            )),
            card(analyticsAsync.when(
              data: (a) => ErpStatCard(
                label: context.l10n.teacherAllocationUnassignedSubjects,
                value: '${(a['subjectsWithoutTeachers'] as List? ?? []).length}',
                icon: Icons.warning_amber_outlined,
                accentColor: AppColors.warning,
              ),
              loading: () => ErpStatCard(label: context.l10n.teacherAllocationAnalytics, value: '…', icon: Icons.hourglass_empty, accentColor: AppColors.info),
              error: (_, __) => ErpStatCard(label: context.l10n.teacherAllocationAnalytics, value: '—', icon: Icons.cloud_off_outlined, accentColor: AppColors.warning),
            )),
          ],
        );
      },
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar({required this.filters, required this.onChanged});
  final Map<String, String> filters;
  final ValueChanged<Map<String, String>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget field(String key, String label) {
      return SizedBox(
        width: 140,
        child: TextField(
          decoration: InputDecoration(labelText: label, isDense: true),
          onChanged: (v) => onChanged({...filters, key: v}),
        ),
      );
    }

    final selectedClass = filters['class']?.isNotEmpty == true ? filters['class'] : null;

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        field('teacher', context.l10n.teacherAllocationTeacher),
        field('subject', context.l10n.hmSubject),
        SizedBox(
          width: 160,
          child: AcademicClassDropdown(
            allowNull: true,
            nullLabel: context.l10n.hmAllClasses,
            value: selectedClass,
            isDense: true,
            onChanged: (v) => onChanged({...filters, 'class': v ?? ''}),
          ),
        ),
        field('stream', context.l10n.hmStream),
        field('academicYear', context.l10n.marksApprovalYear),
        field('term', context.l10n.marksApprovalTerm),
      ],
    );
  }
}

class _AllocationCard extends ConsumerWidget {
  const _AllocationCard({required this.allocation});
  final TeacherAllocation allocation;

  Color? _statusColor(String status) {
    if (allocation.overrideReason != null) return AppColors.warning;
    if (status == 'EXCEEDED') return AppColors.danger;
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final border = _statusColor(allocation.status);
    return ErpSectionCard(
      title: allocation.teacherName,
      subtitle: '${allocation.subjectName} · ${allocation.className} ${allocation.streamName}',
      trailing: Chip(
        label: Text('${allocation.weeklyHours}h/wk'),
        backgroundColor: border?.withValues(alpha: 0.15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (allocation.academicYear.isNotEmpty) Text('${allocation.academicYear} · ${allocation.term}'),
          if (allocation.overrideReason != null)
            Text('${context.l10n.teacherAllocationOverride}: ${allocation.overrideReason}', style: const TextStyle(color: AppColors.warning)),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: allocation.topicsTotal == 0 ? 0 : allocation.topicsCovered / allocation.topicsTotal,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Text('${allocation.completionPercent.toStringAsFixed(0)}%'),
            ],
          ),
          const SizedBox(height: 4),
          Text(context.l10n.teacherAllocationSyllabus(allocation.topicsCovered, allocation.topicsTotal)),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _updateSyllabus(context, ref),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: Text(context.l10n.teacherAllocationUpdateProgress),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateSyllabus(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController(text: '${allocation.topicsCovered}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.teacherAllocationUpdateSyllabusProgress),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: context.l10n.teacherAllocationTopicsCovered(allocation.topicsTotal)),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
        ],
      ),
    );
    final topicsCovered = int.tryParse(ctrl.text) ?? allocation.topicsCovered;
    ctrl.dispose();
    if (ok != true) return;
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      await ref.read(academicStructureRepositoryProvider).updateSyllabusProgress(
            id: allocation.id,
            topicsCovered: topicsCovered,
            roleHeader: role,
          );
      ref.invalidate(teacherAllocationsProvider);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }
}
