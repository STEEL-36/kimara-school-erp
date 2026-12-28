import 'package:school_erp_server/src/models/curriculum.dart';
import 'package:school_erp_server/src/models/timetable_engine.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/teacher_qualification_repository.dart';
import 'package:school_erp_server/src/repositories/timetable_repository.dart';
import 'package:school_erp_server/src/services/timetable_clash_service.dart';

/// Enterprise teacher allocation workflow — qualification, workload, timetable, audit.
class TeacherAllocationWorkflowService {
  TeacherAllocationWorkflowService({
    required AcademicStructureRepository repository,
    required TeacherQualificationRepository qualifications,
    TimetableRepository? timetable,
    this.maxPeriodsPerWeek = 30,
    this.maxClasses = 6,
    this.maxStreams = 8,
  })  : _repository = repository,
        _qualifications = qualifications,
        _timetable = timetable,
        _clash = TimetableClashService();

  final AcademicStructureRepository _repository;
  final TeacherQualificationRepository _qualifications;
  final TimetableRepository? _timetable;
  final TimetableClashService _clash;

  final int maxPeriodsPerWeek;
  final int maxClasses;
  final int maxStreams;

  Future<Map<String, dynamic>> validateQualification({
    required String schoolId,
    required String teacherId,
    required String subjectName,
    String? subjectId,
  }) async {
    final qualified = await _qualifications.listByTeacher(schoolId, teacherId);
    final normalized = subjectName.trim().toLowerCase();
    final match = qualified.any((q) {
      if (subjectId != null && subjectId.isNotEmpty && q.subjectId == subjectId) return true;
      return q.subjectName.trim().toLowerCase() == normalized;
    });
    return {
      'qualified': match,
      'subjectName': subjectName,
      'qualifiedSubjects': qualified.map((q) => q.subjectName).toList(),
      if (!match)
        'message':
            'Teacher is not qualified for $subjectName. Qualified subjects: ${qualified.map((q) => q.subjectName).join(', ')}',
    };
  }

  Future<Map<String, dynamic>> computeWorkload({
    required String teacherId,
    String? teacherName,
    String? academicYear,
    String? term,
  }) async {
    final all = await _repository.listTeacherAllocations(teacherName: teacherName);
    final mine = all.where((a) {
      if (a.status == 'CANCELLED') return false;
      if (teacherId.isNotEmpty && a.teacherId == teacherId) return true;
      if (teacherName != null && teacherName.isNotEmpty && a.teacherName == teacherName) return true;
      return false;
    }).where((a) {
      if (academicYear != null && academicYear.isNotEmpty && a.academicYear != academicYear) return false;
      if (term != null && term.isNotEmpty && a.term != term) return false;
      return true;
    }).toList();

    final weeklyPeriods = mine.fold<int>(0, (s, a) => s + a.weeklyHours);
    final classes = mine.map((a) => a.className).toSet().length;
    final streams = mine.map((a) => '${a.className}|${a.streamName}').toSet().length;

    String status = 'OK';
    if (weeklyPeriods > maxPeriodsPerWeek || classes > maxClasses || streams > maxStreams) {
      status = 'EXCEEDED';
    } else if (weeklyPeriods >= (maxPeriodsPerWeek * 0.8).round() ||
        classes >= (maxClasses * 0.8).ceil() ||
        streams >= (maxStreams * 0.8).ceil()) {
      status = 'WARNING';
    }

    return {
      'teacherId': teacherId,
      'teacherName': teacherName ?? mine.firstOrNull?.teacherName ?? '',
      'weeklyPeriods': weeklyPeriods,
      'classCount': classes,
      'streamCount': streams,
      'allocationCount': mine.length,
      'limits': {
        'maxPeriodsPerWeek': maxPeriodsPerWeek,
        'maxClasses': maxClasses,
        'maxStreams': maxStreams,
      },
      'status': status,
      'allocations': mine.map((a) => a.toJson()).toList(),
    };
  }

  Future<TeacherAllocation> createAllocation({
    required String schoolId,
    required String actorUserId,
    required Map<String, dynamic> body,
    bool forceOverride = false,
  }) async {
    final teacherId = body['teacherId'] as String? ?? '';
    final teacherName = body['teacherName'] as String? ?? '';
    final subjectName = body['subjectName'] as String? ?? '';
    final subjectId = body['subjectId'] as String? ?? '';
    final className = body['className'] as String? ?? '';
    final streamName = body['streamName'] as String? ?? '';
    final weeklyHours = (body['weeklyHours'] as num?)?.toInt() ?? 0;
    final overrideReason = body['overrideReason'] as String?;

    if (teacherName.isEmpty || subjectName.isEmpty || className.isEmpty) {
      throw ArgumentError('teacherName, subjectName, and className are required');
    }

    final existing = await _repository.listTeacherAllocations(teacherName: teacherName);
    final duplicate = existing.any((a) =>
        a.subjectName == subjectName &&
        a.className == className &&
        a.streamName == streamName &&
        a.status != 'CANCELLED');
    if (duplicate) {
      throw ArgumentError('Duplicate allocation: $teacherName already assigned to $subjectName for $className $streamName');
    }

    if (teacherId.isNotEmpty) {
      final qual = await validateQualification(
        schoolId: schoolId,
        teacherId: teacherId,
        subjectName: subjectName,
        subjectId: subjectId,
      );
      if (qual['qualified'] != true && !forceOverride) {
        throw ArgumentError(qual['message'] as String? ?? 'Teacher not qualified for subject');
      }
      if (qual['qualified'] != true && forceOverride && (overrideReason == null || overrideReason.isEmpty)) {
        throw ArgumentError('Override reason required when allocating unqualified teacher');
      }
    }

    final workload = await computeWorkload(
      teacherId: teacherId,
      teacherName: teacherName,
      academicYear: body['academicYear'] as String?,
      term: body['term'] as String?,
    );
    final projectedPeriods = (workload['weeklyPeriods'] as int) + weeklyHours;
    if (projectedPeriods > maxPeriodsPerWeek && !forceOverride) {
      throw ArgumentError(
        'Workload limit exceeded: $projectedPeriods periods/week (max $maxPeriodsPerWeek). Academic Master may override with reason.',
      );
    }
    if (projectedPeriods > maxPeriodsPerWeek && forceOverride && (overrideReason == null || overrideReason.isEmpty)) {
      throw ArgumentError('Override reason required when exceeding workload limits');
    }

    final id = body['id'] as String? ?? 'ta-${DateTime.now().millisecondsSinceEpoch}';
    final allocation = TeacherAllocation.fromJson({
      ...body,
      'id': id,
      'status': 'ACTIVE',
      if (forceOverride) 'overrideReason': overrideReason,
    });
    final saved = await _repository.saveTeacherAllocation(allocation);

    await _qualifications.logAllocationAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      action: forceOverride ? 'CREATE_OVERRIDE' : 'CREATE',
      allocationId: saved.id,
      teacherId: teacherId.isNotEmpty ? teacherId : teacherName,
      subjectName: subjectName,
      className: className,
      streamName: streamName,
      details: {'weeklyHours': weeklyHours, 'overrideReason': overrideReason},
    );

    final updatedWorkload = await computeWorkload(
      teacherId: teacherId,
      teacherName: teacherName,
      academicYear: saved.academicYear,
      term: saved.term,
    );
    await _qualifications.upsertWorkloadSummary(
      schoolId: schoolId,
      teacherId: teacherId.isNotEmpty ? teacherId : teacherName,
      academicYear: saved.academicYear,
      term: saved.term,
      weeklyPeriods: updatedWorkload['weeklyPeriods'] as int,
      classCount: updatedWorkload['classCount'] as int,
      streamCount: updatedWorkload['streamCount'] as int,
      allocationCount: updatedWorkload['allocationCount'] as int,
      status: updatedWorkload['status'] as String,
    );

    await _repository.saveSubjectAssignment(SubjectAssignment(
      id: 'sa-${saved.id}',
      subjectId: subjectId.isNotEmpty ? subjectId : 'sub-${subjectName.hashCode}',
      subjectName: subjectName,
      teacherName: teacherName,
      className: className,
      streamName: streamName,
    ));

    return saved;
  }

  Future<List<Map<String, dynamic>>> detectTimetableConflicts(String schoolId, {String? timetableId}) async {
    final timetable = _timetable;
    if (timetable == null || timetableId == null) return [];
    final entries = await timetable.listEntries(timetableId);
    return _clash.detect(entries: entries).map((c) => c.toJson()).toList();
  }

  Future<int> syncTimetableRequirements({
    required String schoolId,
    required String timetableId,
    String? academicYear,
    String? term,
  }) async {
    final timetable = _timetable;
    if (timetable == null) return 0;
    final allocations = await _repository.listTeacherAllocations();
    final active = allocations.where((a) {
      if (a.status == 'CANCELLED') return false;
      if (academicYear != null && academicYear.isNotEmpty && a.academicYear != academicYear) return false;
      if (term != null && term.isNotEmpty && a.term != term) return false;
      return true;
    });
    var count = 0;
    for (final a in active) {
      await timetable.saveRequirement(
        schoolId: schoolId,
        timetableId: timetableId,
        requirement: SubjectPeriodRequirement(
          classId: a.className,
          classLabel: a.className,
          streamId: a.streamName,
          subjectId: a.subjectId.isNotEmpty ? a.subjectId : a.subjectName,
          subjectName: a.subjectName,
          teacherId: a.teacherId.isNotEmpty ? a.teacherId : a.teacherName,
          teacherName: a.teacherName,
          weeklyPeriods: a.weeklyHours,
        ),
      );
      count++;
    }
    return count;
  }

  Future<bool> isTeacherAllocatedForMarks({
    required String teacherName,
    required String subject,
    required String className,
    String? streamName,
  }) async {
    final allocations = await _repository.listTeacherAllocations(teacherName: teacherName);
    return allocations.any((a) =>
        a.status == 'ACTIVE' &&
        a.subjectName.toLowerCase() == subject.toLowerCase() &&
        a.className == className &&
        (streamName == null || streamName.isEmpty || a.streamName == streamName));
  }

  Future<Map<String, dynamic>> allocationAnalytics() async {
    final allocations = await _repository.listTeacherAllocations();
    final active = allocations.where((a) => a.status != 'CANCELLED').toList();
    final subjects = await _repository.listCurriculumSubjects();
    final byTeacher = <String, List<TeacherAllocation>>{};
    final assignedSubjects = <String>{};

    for (final a in active) {
      byTeacher.putIfAbsent(a.teacherName, () => []).add(a);
      assignedSubjects.add(a.subjectName);
    }

    final withoutTeachers = subjects.where((s) => !assignedSubjects.contains(s.name)).map((s) => s.name).toList();
    final workloads = byTeacher.entries
        .map((e) {
          final hours = e.value.fold<int>(0, (s, a) => s + a.weeklyHours);
          return {'teacherName': e.key, 'weeklyHours': hours, 'subjects': e.value.map((a) => a.subjectName).toSet().toList()};
        })
        .toList();

    workloads.sort((a, b) => (b['weeklyHours'] as int).compareTo(a['weeklyHours'] as int));

    return {
      'teacherWorkloadDistribution': workloads,
      'subjectsWithoutTeachers': withoutTeachers,
      'overloadedTeachers': workloads.where((w) => (w['weeklyHours'] as int) > maxPeriodsPerWeek).toList(),
      'underutilizedTeachers': workloads.where((w) => (w['weeklyHours'] as int) < 10).toList(),
      'totalAllocations': active.length,
      'teachersAllocated': byTeacher.length,
    };
  }

  Future<List<Map<String, dynamic>>> subjectTeachersForClass({
    required String className,
    required String streamName,
  }) async {
    final assignments = await _repository.listSubjectAssignments(className: className);
    return assignments
        .where((a) => a.streamName == streamName || streamName.isEmpty)
        .map((a) => {'subject': a.subjectName, 'teacher': a.teacherName})
        .toList();
  }
}
