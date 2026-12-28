import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

final alumniHistoryProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, studentId) async {
  final session = ref.watch(authSessionProvider);
  final role = session?.roles.firstOrNull?.name ?? UserRole.academicMaster.name;
  return ref.watch(academicStructureRepositoryProvider).studentAcademicHistory(
        studentId: studentId,
        roleHeader: role,
      );
});

class AlumniDetailPage extends ConsumerWidget {
  const AlumniDetailPage({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alumniAsync = ref.watch(alumniListProvider);
    final historyAsync = ref.watch(alumniHistoryProvider(studentId));

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.alumniProfileTitle,
      subtitle: context.l10n.alumniProfileSubtitle,
      showBack: true,
      child: alumniAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          Map<String, dynamic>? alumni;
          for (final item in items) {
            if (item['id'] == studentId) {
              alumni = item;
              break;
            }
          }
          if (alumni == null) {
            return ErpEmptyState(title: context.l10n.alumniNotFound, icon: Icons.person_off_outlined);
          }
          return ListView(
            children: [
              ErpSectionCard(
                title: alumni['fullName'] as String? ?? '—',
                subtitle: '${alumni['admissionNumber'] ?? ''} · ${alumni['className'] ?? ''} ${alumni['streamName'] ?? ''}'.trim(),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(alumni['studentStatus'] as String? ?? context.l10n.alumniStatusAlumni)),
                    if ((alumni['graduationYear'] as String?)?.isNotEmpty == true)
                      Chip(label: Text(context.l10n.alumniYearChip('${alumni['graduationYear']}'))),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(context.l10n.student360AcademicHistory, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              historyAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text(context.l10n.alumniCouldNotLoadHistory(e.toString())),
                data: (history) {
                  if (history.isEmpty) {
                    return Text(context.l10n.alumniNoArchivedSnapshots);
                  }
                  return Column(
                    children: [
                      for (final h in history)
                        Card(
                          child: ListTile(
                            title: Text('${h['academicYear'] ?? ''} · ${h['term'] ?? ''}'),
                            subtitle: Text(
                              '${h['className'] ?? ''} ${h['streamName'] ?? ''} · Avg ${h['average'] ?? '—'} · Grade ${h['grade'] ?? '—'}',
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
