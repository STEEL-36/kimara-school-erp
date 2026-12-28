import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/administration/data/school_user_repository.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/features/import/widgets/csv_import_panel.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Enterprise data import hub — reuses existing batch and single-record APIs.
class DataImportCenterPage extends ConsumerWidget {
  const DataImportCenterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final staffRepo = ref.watch(schoolUserRepositoryProvider);
    final financeRepo = ref.watch(financeRepositoryProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.impCenterTitle,
      subtitle: l10n.impCenterSubtitle,
      showBack: true,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => context.go('/onboarding'),
          icon: const Icon(Icons.rocket_launch_outlined, size: 18),
          label: Text(l10n.impOnboardingWizard),
        ),
      ],
      child: ListView(
        children: [
          ErpSectionCard(
            title: l10n.impStudentsExcelTitle,
            subtitle: l10n.impStudentsExcelSubtitle,
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  onPressed: () => context.go('/students/batch'),
                  icon: const Icon(Icons.upload_file_outlined, size: 18),
                  label: Text(l10n.impOpenStudentBatch),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/students/admit'),
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: Text(l10n.impSingleAdmission),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          CsvImportPanel(
            title: l10n.impStaffTitle,
            description: l10n.impStaffDesc,
            templateHeaders: const ['email', 'fullName', 'role', 'temporaryPassword'],
            sampleRows: const [
              ['hr@example.edu', 'Sample HR Officer', 'hrStaff', 'ChangeMeNow1!'],
            ],
            validateRow: (row, _) {
              if ((row['email'] ?? '').isEmpty) return l10n.impErrEmailRequired;
              if ((row['fullName'] ?? '').isEmpty) return l10n.impErrFullNameRequired;
              if ((row['role'] ?? '').isEmpty) return l10n.impErrRoleRequired;
              return null;
            },
            importRow: (row, _) async {
              final created = await staffRepo.createStaffUser({
                'email': row['email'],
                'fullName': row['fullName'],
                'role': row['role'],
                if ((row['temporaryPassword'] ?? '').isNotEmpty) 'temporaryPassword': row['temporaryPassword'],
              });
              return created['userId']?.toString();
            },
            rollback: (ids) async {
              for (final id in ids) {
                await staffRepo.deleteSchoolStaffAccount(id);
              }
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          CsvImportPanel(
            title: l10n.impParentsTitle,
            description: l10n.impParentsDesc,
            templateHeaders: const ['email', 'fullName', 'temporaryPassword'],
            sampleRows: const [
              ['parent@example.edu', 'Sample Parent', 'ChangeMeNow1!'],
            ],
            validateRow: (row, _) {
              if ((row['email'] ?? '').isEmpty) return l10n.impErrEmailRequired;
              if ((row['fullName'] ?? '').isEmpty) return l10n.impErrFullNameRequired;
              return null;
            },
            importRow: (row, _) async {
              final created = await staffRepo.createStaffUser({
                'email': row['email'],
                'fullName': row['fullName'],
                'role': 'parent',
                if ((row['temporaryPassword'] ?? '').isNotEmpty) 'temporaryPassword': row['temporaryPassword'],
              });
              return created['userId']?.toString();
            },
            rollback: (ids) async {
              for (final id in ids) {
                await staffRepo.deleteSchoolStaffAccount(id);
              }
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          CsvImportPanel(
            title: l10n.impFeesTitle,
            description: l10n.impFeesDesc,
            templateHeaders: const ['name', 'amountTzs', 'termLabel', 'className', 'studentType'],
            sampleRows: const [
              ['Form 1 Day fees', '1200000', 'Term I', 'Form 1', 'DAY_SCHOLAR'],
              ['Form 1 Boarding fees', '2800000', 'Term I', 'Form 1', 'BOARDING'],
            ],
            validateRow: (row, _) {
              if ((row['name'] ?? '').isEmpty) return l10n.impErrNameRequired;
              if (int.tryParse(row['amountTzs'] ?? '') == null) return l10n.impErrAmountNumeric;
              return null;
            },
            importRow: (row, _) async {
              final saved = await financeRepo.createFeeStructure({
                'name': row['name'],
                'amountTzs': int.parse(row['amountTzs']!),
                'termLabel': row['termLabel'] ?? 'Term I',
                if ((row['className'] ?? '').isNotEmpty) 'className': row['className'],
                if ((row['studentType'] ?? '').isNotEmpty) 'studentType': row['studentType'],
              });
              return saved['id']?.toString();
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: l10n.impClassesSubjectsTitle,
            subtitle: l10n.impClassesSubjectsSubtitle,
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                OutlinedButton(onPressed: () => context.go('/settings'), child: Text(l10n.impInstitutionSettings)),
                OutlinedButton(onPressed: () => context.go('/academic-master'), child: Text(l10n.impAcademicMaster)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
