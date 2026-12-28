import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class AlumniGraduatesPage extends ConsumerWidget {
  const AlumniGraduatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alumniAsync = ref.watch(alumniListProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.alumniGraduatesTitle,
      subtitle: context.l10n.alumniGraduatesSubtitle,
      showBack: true,
      child: alumniAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.alumniCouldNotLoad,
          error: e,
          icon: Icons.error_outline,
          action: FilledButton(onPressed: () => ref.invalidate(alumniListProvider), child: Text(context.l10n.retry)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.alumniNoAlumniYet,
              message: context.l10n.alumniNoAlumniMessage,
              icon: Icons.school_outlined,
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (_, i) {
              final a = items[i];
              return InkWell(
                onTap: () => context.push('/academics/alumni/${a['id']}'),
                borderRadius: BorderRadius.circular(12),
                child: ErpSectionCard(
                  title: a['fullName'] as String? ?? '—',
                  subtitle: '${a['admissionNumber'] ?? ''} · ${a['className'] ?? ''} ${a['streamName'] ?? ''}'.trim(),
                  child: Row(
                  children: [
                    Chip(label: Text(a['studentStatus'] as String? ?? context.l10n.alumniStatusAlumni)),
                    if ((a['graduationYear'] as String? ?? '').isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(context.l10n.alumniYearLabel('${a['graduationYear']}')),
                    ],
                  ],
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
