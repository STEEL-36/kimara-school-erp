import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/navigation/favorites_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_360_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_360_sections.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_student_profile.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/students/providers/student_360_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_assignment_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Student 360 — unified identity, academics, finance, health, boarding, discipline & workflows.
class StudentRecordPage extends ConsumerStatefulWidget {
  const StudentRecordPage({super.key, required this.studentId});
  final String studentId;

  @override
  ConsumerState<StudentRecordPage> createState() => _StudentRecordPageState();
}

class _StudentRecordPageState extends ConsumerState<StudentRecordPage> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 7, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(studentDetailProvider(widget.studentId));
    final studentsAsync = ref.watch(studentsProvider);
    final snapshotAsync = ref.watch(student360Provider(widget.studentId));

    return detailAsync.when(
      loading: () => ErpPageScaffold(title: context.l10n.student360Title, child: const Center(child: CircularProgressIndicator())),
      error: (e, _) {
        final fromList = studentsAsync.value?.where((s) => s.id == widget.studentId).firstOrNull;
        if (fromList == null) {
          return ErpPageScaffold(
            title: context.l10n.student360Title,
            showBack: true,
            child: ErpEmptyState(
              title: context.l10n.student360LoadFailed,
              error: e,
              icon: Icons.person_off_outlined,
              action: FilledButton(onPressed: () => context.go('/students'), child: Text(context.l10n.student360BackToRegistry)),
            ),
          );
        }
        return _buildScaffold(context, fromList, null, studentsAsync.value ?? [], snapshotAsync);
      },
      data: (detail) {
        final fromList = studentsAsync.value?.where((s) => s.id == widget.studentId).firstOrNull;
        final student = fromList ?? Student.fromDetail(detail);
        return _buildScaffold(context, student, detail, studentsAsync.value ?? [student], snapshotAsync);
      },
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    Student student,
    StudentDetail? detail,
    List<Student> students,
    AsyncValue<Student360Snapshot> snapshotAsync,
  ) {
    final index = students.indexWhere((s) => s.id == student.id);
    return ErpPageScaffold(
      title: student.fullName,
      subtitle: context.l10n.student360Subtitle(student.className, student.streamName, student.admissionNo),
      showBack: true,
      scrollBody: false,
      actions: [
        if (index > 0)
          IconButton(
            tooltip: context.l10n.student360PreviousStudent,
            onPressed: () => _goTo(context, students[index - 1]),
            icon: const Icon(Icons.chevron_left),
          ),
        if (index >= 0 && index < students.length - 1)
          IconButton(
            tooltip: context.l10n.student360NextStudent,
            onPressed: () => _goTo(context, students[index + 1]),
            icon: const Icon(Icons.chevron_right),
          ),
        Consumer(
          builder: (context, ref, _) {
            final route = '/students/${student.id}';
            final fav = ref.watch(favoritesProvider.notifier).isFavorite(route);
            return IconButton(
              tooltip: fav ? context.l10n.student360RemoveFavorite : context.l10n.student360AddFavorite,
              onPressed: () => ref.read(favoritesProvider.notifier).toggle(route),
              icon: Icon(fav ? Icons.star : Icons.star_outline),
            );
          },
        ),
        IconButton(
          tooltip: context.l10n.student360AdmissionConfirmation,
          onPressed: () => context.go('/students/${student.id}/admission-confirmation'),
          icon: const Icon(Icons.description_outlined),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdaptiveStudentProfileHeader(student: student, detail: detail),
          const SizedBox(height: AppSpacing.lg),
          Material(
            color: Theme.of(context).colorScheme.surface,
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorWeight: 3,
              labelColor: SisTheme.primary,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
              indicatorColor: SisTheme.primary,
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Academics'),
                Tab(text: 'Finance'),
                Tab(text: 'Health'),
                Tab(text: 'Boarding'),
                Tab(text: 'Discipline'),
                Tab(text: 'Workflows'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                if (detail != null)
                  Student360TabBody(
                    asyncSnapshot: snapshotAsync,
                    onRetry: () => ref.invalidate(student360Provider(widget.studentId)),
                    builder: (snap) => Student360OverviewTab(detail: detail, snapshot: snap),
                  )
                else
                  Center(child: Text(context.l10n.student360LoadingProfile)),
                Student360TabBody(
                  asyncSnapshot: snapshotAsync,
                  onRetry: () => ref.invalidate(student360Provider(widget.studentId)),
                  builder: (snap) => Student360AcademicsTab(snapshot: snap),
                ),
                Student360TabBody(
                  asyncSnapshot: snapshotAsync,
                  onRetry: () => ref.invalidate(student360Provider(widget.studentId)),
                  builder: (snap) => Student360FinanceTab(snapshot: snap),
                ),
                if (detail != null)
                  Student360TabBody(
                    asyncSnapshot: snapshotAsync,
                    onRetry: () => ref.invalidate(student360Provider(widget.studentId)),
                    builder: (snap) => Student360HealthTab(detail: detail, snapshot: snap),
                  )
                else
                  const SizedBox.shrink(),
                if (detail != null)
                  Student360BoardingTab(detail: detail)
                else
                  const Center(child: CircularProgressIndicator()),
                Student360TabBody(
                  asyncSnapshot: snapshotAsync,
                  onRetry: () => ref.invalidate(student360Provider(widget.studentId)),
                  builder: (snap) => Student360DisciplineTab(snapshot: snap),
                ),
                Student360TabBody(
                  asyncSnapshot: snapshotAsync,
                  onRetry: () => ref.invalidate(student360Provider(widget.studentId)),
                  builder: (snap) => Student360WorkflowsTab(snapshot: snap),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _goTo(BuildContext context, Student student) {
    context.go('/students/${student.id}');
  }
}

