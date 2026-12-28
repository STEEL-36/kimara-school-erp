import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_streams_dropdown.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StudentAcademicManagementPage extends ConsumerStatefulWidget {
  const StudentAcademicManagementPage({super.key});

  @override
  ConsumerState<StudentAcademicManagementPage> createState() => _StudentAcademicManagementPageState();
}

class _StudentAcademicManagementPageState extends ConsumerState<StudentAcademicManagementPage> {
  String? _classFilter;
  String? _streamFilter;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Student> _filter(List<Student> items) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return items.where((s) {
      // Show students academically approved & assigned — still visible while transport/boarding/accounts complete.
      if (!s.isAcademicallyEnrolled) return false;
      if (_classFilter != null && _classFilter!.isNotEmpty && !s.className.contains(_classFilter!)) return false;
      if (_streamFilter != null && _streamFilter!.isNotEmpty && s.streamName != _streamFilter) return false;
      if (q.isNotEmpty && !s.fullName.toLowerCase().contains(q) && !s.admissionNo.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsProvider);
    final streams = ref.watch(academicStreamsProvider).value ?? AdmissionOptions.streams;
    return ErpPageScaffold(
      title: context.l10n.studentAcademicManagementTitle,
      subtitle: context.l10n.studentAcademicManagementSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => context.go('/academics/pending-admissions'),
          icon: const Icon(Icons.how_to_reg_outlined, size: 18),
          label: Text(context.l10n.studentAcademicPendingAdmissions),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), labelText: context.l10n.searchStudents),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 12,
            children: [
              SizedBox(
                width: 160,
                child: AcademicClassDropdown(
                  allowNull: true,
                  nullLabel: context.l10n.hmAllClasses,
                  value: _classFilter,
                  isDense: true,
                  onChanged: (v) => setState(() => _classFilter = v),
                ),
              ),
              SizedBox(
                width: 120,
                child: DropdownButtonFormField<String?>(
                  initialValue: _streamFilter,
                  decoration: InputDecoration(labelText: context.l10n.hmStream, isDense: true),
                  items: [
                    DropdownMenuItem(value: null, child: Text(context.l10n.studentAcademicAll)),
                    for (final s in streams) DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) => setState(() => _streamFilter = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: studentsAsync.when(
              loading: () => const ErpTableSkeleton(rows: 8),
              error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
              data: (items) {
                final filtered = _filter(items);
                if (filtered.isEmpty) {
                  return ErpEmptyState(
                    title: context.l10n.studentAcademicNoEnrolledStudents,
                    message: context.l10n.studentAcademicNoEnrolledMessage,
                    icon: Icons.groups_outlined,
                    action: FilledButton.tonal(
                      onPressed: () => context.go('/academics/pending-admissions'),
                      child: Text(context.l10n.studentAcademicPendingAdmissions),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final s = filtered[i];
                    return Card(
                      child: ListTile(
                        title: Text(s.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${s.admissionNo} · ${s.className} ${s.streamName} · ${s.displayStatus}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'view') context.go('/students/${s.id}');
                            if (action == 'transfer') _transfer(context, s);
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'view', child: Text(context.l10n.hmViewProfile)),
                            PopupMenuItem(value: 'transfer', child: Text(context.l10n.studentAcademicTransferClassStream)),
                          ],
                        ),
                        onTap: () => context.go('/students/${s.id}'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _transfer(BuildContext context, Student student) async {
    final classOptions = ref.read(admissionClassOptionsProvider);
    var className = student.className;
    var streamName = student.streamName;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(context.l10n.studentAcademicTransferStudent(student.fullName)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AcademicClassDropdown(
                value: classOptions.contains(className) ? className : classOptions.firstOrNull,
                label: context.l10n.studentAcademicNewClass,
                onChanged: (v) => setLocal(() => className = v ?? className),
              ),
              AcademicStreamsDropdown(
                value: streamName,
                label: context.l10n.studentAcademicNewStream,
                onChanged: (v) => setLocal(() => streamName = v ?? streamName),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.studentAcademicTransfer)),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      await ref.read(studentRepositoryProvider).transferStudent(
            studentId: student.id,
            className: className,
            streamName: streamName,
            roleHeader: role,
          );
      ref.invalidate(studentsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.studentAcademicTransferred(student.fullName))));
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }
}
