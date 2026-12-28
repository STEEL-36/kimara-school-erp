import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/academic_year.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class AcademicYearManagementPage extends ConsumerWidget {
  const AcademicYearManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearsAsync = ref.watch(academicYearsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.academicYearTermsTitle,
      subtitle: context.l10n.academicYearTermsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _createYear(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.academicYearNewYear),
        ),
      ],
      child: yearsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.academicYearLoadFailed,
          error: e,
          icon: Icons.error_outline,
          action: FilledButton(onPressed: () => ref.invalidate(academicYearsProvider), child: Text(context.l10n.retry)),
        ),
        data: (years) {
          if (years.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.academicYearEmptyTitle,
              message: context.l10n.academicYearEmptyMessage,
              icon: Icons.calendar_month_outlined,
            );
          }
          return ListView.separated(
            itemCount: years.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (_, i) => _YearCard(year: years[i]),
          );
        },
      ),
    );
  }

  Future<void> _createYear(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final startCtrl = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
    final endCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.academicYearNewYearDialog),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: context.l10n.academicYearNameHint)),
            TextField(controller: startCtrl, decoration: InputDecoration(labelText: context.l10n.academicYearStartDateHint)),
            TextField(controller: endCtrl, decoration: InputDecoration(labelText: context.l10n.academicYearEndDateHint)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.examinationsCreate)),
        ],
      ),
    );
    if (saved != true || nameCtrl.text.trim().isEmpty) {
      nameCtrl.dispose();
      startCtrl.dispose();
      endCtrl.dispose();
      return;
    }
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      await ref.read(academicStructureRepositoryProvider).createYear(
            body: {
              'name': nameCtrl.text.trim(),
              'startDate': startCtrl.text.trim(),
              'endDate': endCtrl.text.trim(),
              'status': AcademicYearStatus.draft,
            },
            roleHeader: role,
          );
      ref.invalidate(academicYearsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.academicYearCreated)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
      }
    }
    nameCtrl.dispose();
    startCtrl.dispose();
    endCtrl.dispose();
  }
}

class _YearCard extends ConsumerWidget {
  const _YearCard({required this.year});
  final AcademicYear year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final isActive = year.status == AcademicYearStatus.active;
    return ErpSectionCard(
      title: year.name,
      subtitle: '${year.startDate} → ${year.endDate} · ${AcademicYearStatus.labels[year.status] ?? year.status}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isActive)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: () async {
                  await ref.read(academicStructureRepositoryProvider).activateYear(id: year.id, roleHeader: role);
                  ref.invalidate(academicYearsProvider);
                  ref.invalidate(activeAcademicYearProvider);
                },
                child: Text(context.l10n.academicYearSetActive),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.l10n.academicYearTermsCount(year.terms.length), style: const TextStyle(fontWeight: FontWeight.w600)),
              TextButton.icon(
                onPressed: () => _addTerm(context, ref, year),
                icon: const Icon(Icons.add, size: 18),
                label: Text(context.l10n.academicYearAddTerm),
              ),
            ],
          ),
          if (year.terms.isEmpty)
            Text(context.l10n.academicYearNoTermsYet)
          else
            for (final term in year.terms)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(term.name),
                subtitle: Text('${term.startDate} → ${term.endDate}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Chip(
                      label: Text(TermStatus.labels[term.status] ?? term.status),
                      backgroundColor: term.status == TermStatus.open
                          ? AppColors.success.withValues(alpha: 0.12)
                          : null,
                    ),
                    PopupMenuButton<String>(
                      onSelected: (action) => _setTermStatus(ref, term.id, action, role),
                      itemBuilder: (ctx) => [
                        PopupMenuItem(value: 'open', child: Text(ctx.l10n.amTermOpen)),
                        PopupMenuItem(value: 'close', child: Text(ctx.l10n.amTermClose)),
                        PopupMenuItem(value: 'lock', child: Text(ctx.l10n.amTermLock)),
                      ],
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _addTerm(BuildContext context, WidgetRef ref, AcademicYear year) async {
    final nameCtrl = TextEditingController(text: 'Term ${year.terms.length + 1}');
    final startCtrl = TextEditingController(text: year.startDate);
    final endCtrl = TextEditingController(text: year.endDate);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.academicYearAddTermFor(year.name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: context.l10n.academicYearTermName)),
            TextField(controller: startCtrl, decoration: InputDecoration(labelText: context.l10n.examinationsStartDate)),
            TextField(controller: endCtrl, decoration: InputDecoration(labelText: context.l10n.examinationsEndDate)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.add)),
        ],
      ),
    );
    if (saved != true) {
      nameCtrl.dispose();
      startCtrl.dispose();
      endCtrl.dispose();
      return;
    }
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      await ref.read(academicStructureRepositoryProvider).createTerm(
            yearId: year.id,
            body: {
              'name': nameCtrl.text.trim(),
              'startDate': startCtrl.text.trim(),
              'endDate': endCtrl.text.trim(),
              'status': TermStatus.open,
            },
            roleHeader: role,
          );
      ref.invalidate(academicYearsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
      }
    }
    nameCtrl.dispose();
    startCtrl.dispose();
    endCtrl.dispose();
  }

  Future<void> _setTermStatus(WidgetRef ref, String termId, String action, String role) async {
    await ref.read(academicStructureRepositoryProvider).setTermStatus(
          termId: termId,
          action: action,
          roleHeader: role,
        );
    ref.invalidate(academicYearsProvider);
  }
}
