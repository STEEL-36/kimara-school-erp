import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/data/subject_teacher_repository.dart';
import 'package:school_erp_app/src/features/subject_teacher/domain/subject_teacher_models.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/marks_entry_register_table.dart';
import 'package:school_erp_app/src/shared/widgets/roll_call_register_table.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherMarksPage extends ConsumerStatefulWidget {
  const SubjectTeacherMarksPage({super.key});

  @override
  ConsumerState<SubjectTeacherMarksPage> createState() => _SubjectTeacherMarksPageState();
}

class _SubjectTeacherMarksPageState extends ConsumerState<SubjectTeacherMarksPage> {
  SubjectAssignment? _selectedAssignment;
  String? _assessmentId;
  final _scoreControllers = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSelection());
  }

  @override
  void dispose() {
    for (final c in _scoreControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _initSelection() async {
    final assignments = await ref.read(subjectTeacherAssignmentsProvider.future);
    if (!mounted || assignments.isEmpty) return;
    await _selectAssignment(assignments.first);
  }

  Future<void> _selectAssignment(SubjectAssignment assignment) async {
    final assessments = await ref.read(subjectTeacherAssessmentsProvider.future);
    final matching = assessments.where((a) => a.matchesAssignment(assignment)).toList();
    setState(() {
      _selectedAssignment = assignment;
      _assessmentId = matching.isNotEmpty ? matching.first.id : null;
      _clearScoreControllers();
    });
  }

  void _clearScoreControllers() {
    for (final c in _scoreControllers.values) {
      c.dispose();
    }
    _scoreControllers.clear();
  }

  TextEditingController _controllerFor(MarkEntry mark) {
    return _scoreControllers.putIfAbsent(
      mark.studentId,
      () => TextEditingController(text: mark.score > 0 ? '${mark.score}' : ''),
    );
  }

  List<MarkEntry> _mergeMarks({
    required List<MarkEntry> saved,
    required List<SubjectStudent> students,
    required AssessmentEntry assessment,
  }) {
    final byStudent = {for (final m in saved) m.studentId: m};
    final readOnly = assessment.status == 'SUBMITTED';
    return [
      for (final student in students)
        byStudent[student.id] ??
            MarkEntry(
              id: 'mk-${assessment.id}-${student.id}',
              assessmentId: assessment.id,
              studentId: student.id,
              studentName: student.fullName,
              score: 0,
              maxMarks: assessment.maxMarks,
              status: readOnly ? 'SUBMITTED' : 'MISSING',
            ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final assignmentsAsync = ref.watch(subjectTeacherAssignmentsProvider);
    final assessmentsAsync = ref.watch(subjectTeacherAssessmentsProvider);
    final assignment = _selectedAssignment;
    final studentsAsync = assignment == null
        ? const AsyncValue<List<SubjectStudent>>.data([])
        : ref.watch(subjectTeacherStudentsProvider((
            className: assignment.className,
            streamName: assignment.streamName,
          )));
    final marksAsync = ref.watch(subjectTeacherMarksProvider(_assessmentId));

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherMarksEntryTitle,
      subtitle: context.l10n.subjectTeacherMarksEntrySubtitle,
      showBack: true,
      actions: [
        if (_assessmentId != null) ...[
          FilledButton.tonal(
            onPressed: _saveAllMarks,
            child: Text(context.l10n.save),
          ),
          FilledButton(
            onPressed: _submit,
            child: Text(context.l10n.subjectTeacherSubmitMarks),
          ),
        ],
      ],
      child: assignmentsAsync.when(
        loading: () => const ErpTableSkeleton(rows: 12),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (assignments) {
          if (assignments.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectTeacherNoAssignments,
              message: context.l10n.subjectTeacherNeedAssignmentsBeforeAttendance,
              icon: Icons.assignment_outlined,
            );
          }
          if (assignment == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return assessmentsAsync.when(
            loading: () => const ErpTableSkeleton(rows: 12),
            error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
            data: (assessments) {
              final filtered = assessments.where((a) => a.matchesAssignment(assignment)).toList();
              final selectedAssessment = filtered.where((a) => a.id == _assessmentId).firstOrNull;

              if (_assessmentId == null || selectedAssessment == null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSelectors(context, assignments, assignment, filtered),
                    const SizedBox(height: AppSpacing.md),
                    Expanded(
                      child: ErpEmptyState(
                        title: context.l10n.subjectTeacherAssessmentLabel,
                        message: context.l10n.subjectTeacherCreateAssessmentForClass,
                        icon: Icons.fact_check_outlined,
                      ),
                    ),
                  ],
                );
              }

              return studentsAsync.when(
                loading: () => const ErpTableSkeleton(rows: 12),
                error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
                data: (students) {
                  if (students.isEmpty) {
                    return ErpEmptyState(
                      title: context.l10n.studentsLabel,
                      message: context.l10n.subjectTeacherNoStudentsInClass,
                      icon: Icons.groups_outlined,
                    );
                  }
                  return marksAsync.when(
                    loading: () => const ErpTableSkeleton(rows: 12),
                    error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
                    data: (savedMarks) {
                      final marks = _mergeMarks(
                        saved: savedMarks,
                        students: students,
                        assessment: selectedAssessment,
                      );
                      final tableRows = [
                        for (final mark in marks)
                          MarksEntryTableRow(
                            student: RollCallStudent(
                              id: mark.studentId,
                              fullName: mark.studentName,
                              admissionNo: students
                                      .where((s) => s.id == mark.studentId)
                                      .map((s) => s.admissionNo)
                                      .firstOrNull ??
                                  mark.studentId,
                            ),
                            scoreController: _controllerFor(mark),
                            status: mark.status,
                            maxMarks: mark.maxMarks,
                          ),
                      ];
                      return MarksEntryRegisterTable(
                        rows: tableRows,
                        showGenderColumn: false,
                        toolbar: _buildSelectors(context, assignments, assignment, filtered, selectedAssessment),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _saveMark(MarkEntry mark, double score) async {
    if (score < 0 || score > mark.maxMarks) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.subjectTeacherInvalidScore)),
      );
      return;
    }
    try {
      await ref.read(subjectTeacherRepositoryProvider).saveMark({
        'id': mark.id,
        'assessmentId': mark.assessmentId,
        'studentId': mark.studentId,
        'studentName': mark.studentName,
        'score': score,
        'maxMarks': mark.maxMarks,
      });
      ref.invalidate(subjectTeacherMarksProvider(_assessmentId));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
  }

  Future<void> _saveAllMarks() async {
    final assessmentId = _assessmentId;
    if (assessmentId == null) return;
    try {
      final marks = await ref.read(subjectTeacherMarksProvider(assessmentId).future);
      final students = await ref.read(
        subjectTeacherStudentsProvider((
          className: _selectedAssignment!.className,
          streamName: _selectedAssignment!.streamName,
        )).future,
      );
      final assessment = (await ref.read(subjectTeacherAssessmentsProvider.future))
          .firstWhere((a) => a.id == assessmentId);
      final merged = _mergeMarks(saved: marks, students: students, assessment: assessment);
      for (final mark in merged) {
        final raw = _scoreControllers[mark.studentId]?.text.trim() ?? '';
        if (raw.isEmpty) continue;
        final score = double.tryParse(raw);
        if (score == null) continue;
        await _saveMark(mark, score);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.subjectTeacherMarksSaved)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
  }

  Future<void> _createAssessment(BuildContext context, SubjectAssignment assignment) async {
    final nameCtrl = TextEditingController();
    final maxCtrl = TextEditingController(text: '100');
    final weightCtrl = TextEditingController(text: '40');
    var type = 'TEST';
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(context.l10n.subjectTeacherNewAssessment),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${assignment.subject} · ${assignment.classLabel} · ${assignment.streamName}'),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: context.l10n.nameLabel),
                ),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: InputDecoration(labelText: context.l10n.curriculumType),
                  items: [
                    DropdownMenuItem(value: 'EXAM', child: Text(context.l10n.subjectTeacherAssessmentTypeExam)),
                    DropdownMenuItem(value: 'TEST', child: Text(context.l10n.subjectTeacherAssessmentTypeTest)),
                    DropdownMenuItem(
                      value: 'ASSIGNMENT',
                      child: Text(context.l10n.subjectTeacherAssessmentTypeAssignment),
                    ),
                  ],
                  onChanged: (v) => setLocal(() => type = v ?? 'TEST'),
                ),
                TextField(
                  controller: maxCtrl,
                  decoration: InputDecoration(labelText: context.l10n.subjectTeacherMaxMarks),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: weightCtrl,
                  decoration: InputDecoration(labelText: context.l10n.subjectTeacherWeightPercent),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.createLabel)),
          ],
        ),
      ),
    );
    if (saved != true || nameCtrl.text.trim().isEmpty) {
      nameCtrl.dispose();
      maxCtrl.dispose();
      weightCtrl.dispose();
      return;
    }
    try {
      final created = await ref.read(subjectTeacherRepositoryProvider).saveAssessment({
        'name': nameCtrl.text.trim(),
        'subject': assignment.subject,
        'className': assignment.className,
        'streamName': assignment.streamName,
        'type': type,
        'maxMarks': int.tryParse(maxCtrl.text) ?? 100,
        'weightPercent': double.tryParse(weightCtrl.text) ?? 0,
        'status': 'OPEN',
      });
      ref.invalidate(subjectTeacherAssessmentsProvider);
      setState(() {
        _assessmentId = created.id;
        _clearScoreControllers();
      });
      if (mounted) {
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(content: Text(this.context.l10n.subjectTeacherAssessmentCreated(created.name))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
    nameCtrl.dispose();
    maxCtrl.dispose();
    weightCtrl.dispose();
  }

  Future<void> _submit() async {
    if (_assessmentId == null) return;
    try {
      await _saveAllMarks();
      await ref.read(subjectTeacherRepositoryProvider).submitMarks(_assessmentId!);
      ref.invalidate(subjectTeacherMarksProvider(_assessmentId));
      ref.invalidate(subjectTeacherAssessmentsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.subjectTeacherMarksSubmittedReadonly)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
  }

  Widget _buildSelectors(
    BuildContext context,
    List<SubjectAssignment> assignments,
    SubjectAssignment assignment,
    List<AssessmentEntry> filtered, [
    AssessmentEntry? selectedAssessment,
  ]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<SubjectAssignment>(
          initialValue: assignment,
          decoration: InputDecoration(
            labelText: context.l10n.subjectTeacherClassSubjectLabel,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          items: [
            for (final a in assignments)
              DropdownMenuItem(
                value: a,
                child: Text('${a.subject} · ${a.classLabel} · ${a.streamName}'),
              ),
          ],
          onChanged: (v) async {
            if (v == null) return;
            await _selectAssignment(v);
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _assessmentId,
                decoration: InputDecoration(
                  labelText: context.l10n.subjectTeacherAssessmentLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  for (final a in filtered)
                    DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.name} (${a.type})'),
                    ),
                ],
                onChanged: filtered.isEmpty
                    ? null
                    : (v) => setState(() {
                          _assessmentId = v;
                          _clearScoreControllers();
                        }),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              tooltip: context.l10n.subjectTeacherNewAssessment,
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _createAssessment(context, assignment),
            ),
          ],
        ),
        if (filtered.isEmpty)
          Text(
            context.l10n.subjectTeacherCreateAssessmentForClass,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (selectedAssessment != null)
          Text(
            context.l10n.subjectTeacherAssessmentsRowSubtitle(
              '${selectedAssessment.className} ${selectedAssessment.streamName}',
              selectedAssessment.type,
              '${selectedAssessment.maxMarks}',
              '${selectedAssessment.weightPercent}',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}

