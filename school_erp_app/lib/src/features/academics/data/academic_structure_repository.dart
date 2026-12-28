import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/academics/domain/academic_examination.dart';
import 'package:school_erp_app/src/features/academics/domain/curriculum.dart';
import 'package:school_erp_app/src/features/academics/domain/academic_year.dart';
import 'package:school_erp_app/src/features/academics/domain/announcement.dart';
import 'package:school_erp_app/src/features/academics/domain/grading_scheme.dart';
import 'package:school_erp_app/src/features/academics/domain/mark_sheet.dart';
import 'package:school_erp_app/src/features/academics/domain/promotion.dart';
import 'package:school_erp_app/src/features/academics/domain/report_card.dart';
import 'package:school_erp_app/src/features/academics/domain/result_bundle.dart';
import 'package:school_erp_app/src/features/academics/domain/timetable.dart';
import 'package:school_erp_app/src/features/academics/domain/school_structure.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class AcademicStructureRepository {
  const AcademicStructureRepository(this._dio);
  final Dio _dio;

  Options _opts(String roleHeader) => Options();

  Future<List<AcademicYear>> listYears({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/academic-years',
      options: _opts(roleHeader),
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => AcademicYear.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<AcademicYear?> fetchActiveYear({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/academic-years/active',
      options: _opts(roleHeader),
    );
    final data = response.data ?? {};
    if (data.isEmpty || data['id'] == null) return null;
    return AcademicYear.fromJson(data);
  }

  Future<AcademicYear> createYear({
    required Map<String, dynamic> body,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/academic-years',
      data: body,
      options: _opts(roleHeader),
    );
    return AcademicYear.fromJson(response.data ?? {});
  }

  Future<AcademicYear> activateYear({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/academic-years/$id/activate',
      options: _opts(roleHeader),
    );
    return AcademicYear.fromJson(response.data ?? {});
  }

  Future<AcademicTerm> createTerm({
    required String yearId,
    required Map<String, dynamic> body,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/academic-years/$yearId/terms',
      data: body,
      options: _opts(roleHeader),
    );
    return AcademicTerm.fromJson(response.data ?? {});
  }

  Future<AcademicTerm> setTermStatus({
    required String termId,
    required String action,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/terms/$termId/$action',
      options: _opts(roleHeader),
    );
    return AcademicTerm.fromJson(response.data ?? {});
  }

  Future<List<GradingScheme>> listGradingSchemes({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/grading-schemes',
      options: _opts(roleHeader),
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => GradingScheme.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<GradingScheme> createGradingScheme({
    required Map<String, dynamic> body,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/grading-schemes',
      data: body,
      options: _opts(roleHeader),
    );
    return GradingScheme.fromJson(response.data ?? {});
  }

  Future<GradingScheme> updateGradingScheme({
    required String id,
    required Map<String, dynamic> body,
    required String roleHeader,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/academics/grading-schemes/$id',
      data: body,
      options: _opts(roleHeader),
    );
    return GradingScheme.fromJson(response.data ?? {});
  }

  Future<void> deleteGradingScheme({required String id, required String roleHeader}) async {
    await _dio.delete<void>(
      '/api/v1/academics/grading-schemes/$id',
      options: _opts(roleHeader),
    );
  }

  Future<List<MarkSheet>> listPendingMarkApprovals({
    required String roleHeader,
    String? academicYear,
    String? term,
    String? className,
    String? streamName,
    String? subject,
    String? teacherName,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/marks/pending-approval',
      queryParameters: {
        if (academicYear != null) 'academicYear': academicYear,
        if (term != null) 'term': term,
        if (className != null) 'className': className,
        if (streamName != null) 'streamName': streamName,
        if (subject != null) 'subject': subject,
        if (teacherName != null) 'teacherName': teacherName,
      },
      options: _opts(roleHeader),
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => MarkSheet.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<MarkSheet> returnMarks({
    required String id,
    required String reason,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/marks/$id/return',
      data: {'reason': reason},
      options: _opts(roleHeader),
    );
    return MarkSheet.fromJson(response.data ?? {});
  }

  Future<List<MarkSheet>> listPendingHodMarkApprovals({
    required String roleHeader,
    String? academicYear,
    String? term,
    String? className,
    String? streamName,
    String? subject,
    String? teacherName,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/marks/pending-hod-approval',
      queryParameters: {
        if (academicYear != null) 'academicYear': academicYear,
        if (term != null) 'term': term,
        if (className != null) 'className': className,
        if (streamName != null) 'streamName': streamName,
        if (subject != null) 'subject': subject,
        if (teacherName != null) 'teacherName': teacherName,
      },
      options: _opts(roleHeader),
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => MarkSheet.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<MarkSheet> hodApproveMarks({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/marks/$id/hod-approve',
      options: _opts(roleHeader),
    );
    return MarkSheet.fromJson(response.data ?? {});
  }

  Future<MarkSheet> hodRejectMarks({
    required String id,
    required String reason,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/marks/$id/hod-reject',
      data: {'reason': reason},
      options: _opts(roleHeader),
    );
    return MarkSheet.fromJson(response.data ?? {});
  }

  Future<MarkSheet> hodReturnMarks({
    required String id,
    required String reason,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/marks/$id/hod-return',
      data: {'reason': reason},
      options: _opts(roleHeader),
    );
    return MarkSheet.fromJson(response.data ?? {});
  }

  Future<List<String>> listStreams({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/streams',
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
  }

  Future<List<Map<String, dynamic>>> listAlumni({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/alumni',
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<List<Map<String, dynamic>>> studentAcademicHistory({
    required String studentId,
    required String roleHeader,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/students/$studentId/academic-history',
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<MarkSheet> approveMarks({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/marks/$id/approve',
      options: _opts(roleHeader),
    );
    return MarkSheet.fromJson(response.data ?? {});
  }

  Future<MarkSheet> rejectMarks({
    required String id,
    required String reason,
    required String roleHeader,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/marks/$id/reject',
      data: {'reason': reason},
      options: _opts(roleHeader),
    );
    return MarkSheet.fromJson(response.data ?? {});
  }

  Future<MarkSheet> lockMarks({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/marks/$id/lock',
      options: _opts(roleHeader),
    );
    return MarkSheet.fromJson(response.data ?? {});
  }

  Future<List<Examination>> listExaminations({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/examinations-setup', options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => Examination.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Examination> createExamination({required Map<String, dynamic> body, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/examinations-setup', data: body, options: _opts(roleHeader));
    return Examination.fromJson(response.data ?? {});
  }

  Future<List<ExamScheduleSlot>> generateExamSchedule({required String examId, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/examinations-setup/$examId/schedule', options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => ExamScheduleSlot.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<TimetableSlot>> listTimetableSlots({required String roleHeader, String? status}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/timetable-slots', queryParameters: status == null ? null : {'status': status}, options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => TimetableSlot.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<TimetableSlot> createTimetableSlot({required Map<String, dynamic> body, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/timetable-slots', data: body, options: _opts(roleHeader));
    return TimetableSlot.fromJson(response.data ?? {});
  }

  Future<List<TimetableConflict>> listTimetableConflicts({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/timetable-slots/conflicts', options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => TimetableConflict.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> publishTimetable({required String roleHeader}) async {
    await _dio.post<void>('/api/v1/academics/timetable-slots/publish', options: _opts(roleHeader));
  }

  Future<TimetableSlot> approveTimetableSlot({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/timetable-slots/$id/approve', options: _opts(roleHeader));
    return TimetableSlot.fromJson(response.data ?? {});
  }

  Future<List<ResultBundle>> listResults({required String roleHeader, String? className}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/results', queryParameters: className == null ? null : {'className': className}, options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => ResultBundle.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<ResultBundle> generateResults({
    required String examName,
    required String className,
    required String roleHeader,
    String? examinationId,
    String? term,
    String? streamName,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/results/generate',
      data: {
        'examName': examName,
        'className': className,
        if (examinationId != null && examinationId.isNotEmpty) 'examinationId': examinationId,
        if (term != null && term.isNotEmpty) 'term': term,
        if (streamName != null && streamName.isNotEmpty) 'streamName': streamName,
      },
      options: _opts(roleHeader),
    );
    return ResultBundle.fromJson(response.data ?? {});
  }

  Future<List<PromotionCandidate>> listPendingPromotions({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/promotions/pending', options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => PromotionCandidate.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<PromotionCandidate> approvePromotion({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/promotions/$id/approve', options: _opts(roleHeader));
    return PromotionCandidate.fromJson(response.data ?? {});
  }

  Future<PromotionCandidate> repeatPromotion({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/promotions/$id/repeat', options: _opts(roleHeader));
    return PromotionCandidate.fromJson(response.data ?? {});
  }

  Future<PromotionCandidate> graduatePromotion({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/promotions/$id/graduate', options: _opts(roleHeader));
    return PromotionCandidate.fromJson(response.data ?? {});
  }

  Future<List<ReportCard>> listReportCards({required String roleHeader, String? className}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/report-cards', queryParameters: className == null ? null : {'className': className}, options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => ReportCard.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<ReportCard>> generateReportCards({required String className, required String term, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/report-cards/generate', data: {'className': className, 'term': term}, options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => ReportCard.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<ReportCard> publishReportCard({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/report-cards/$id/publish', options: _opts(roleHeader));
    return ReportCard.fromJson(response.data ?? {});
  }

  Future<List<ReportCard>> submitAllReportCardsForRelease({
    required String roleHeader,
    String? className,
    String? term,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/report-cards/submit-all',
      data: {
        if (className != null && className.isNotEmpty) 'className': className,
        if (term != null && term.isNotEmpty) 'term': term,
      },
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List? ?? []).map((e) => ReportCard.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Map<String, dynamic>> exportReportCard({
    required String id,
    required String roleHeader,
    String format = 'pdf',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/report-cards/$id/export',
      queryParameters: {'format': format},
      options: _opts(roleHeader),
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> exportClassReportCards({
    required String className,
    required String roleHeader,
    String? term,
    String? streamName,
    String? status,
    String format = 'pdf',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/report-cards/export',
      queryParameters: {
        'className': className,
        if (term != null && term.isNotEmpty) 'term': term,
        if (streamName != null && streamName.isNotEmpty) 'streamName': streamName,
        if (status != null && status.isNotEmpty) 'status': status,
        'format': format,
      },
      options: _opts(roleHeader),
    );
    return response.data ?? {};
  }

  Future<List<AcademicAnnouncement>> listAnnouncements({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/announcements', options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => AcademicAnnouncement.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<AcademicAnnouncement> createAnnouncement({required Map<String, dynamic> body, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/announcements', data: body, options: _opts(roleHeader));
    return AcademicAnnouncement.fromJson(response.data ?? {});
  }

  Future<AcademicAnnouncement> sendAnnouncement({required String id, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/announcements/$id/send', options: _opts(roleHeader));
    return AcademicAnnouncement.fromJson(response.data ?? {});
  }

  Future<Map<String, dynamic>> fetchAnalyticsOverview({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/analytics/overview', options: _opts(roleHeader));
    return response.data ?? {};
  }

  Future<List<CurriculumSubject>> listCurriculumSubjects({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/curriculum/subjects', options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => CurriculumSubject.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<CurriculumSubject> createCurriculumSubject({required Map<String, dynamic> body, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/curriculum/subjects', data: body, options: _opts(roleHeader));
    return CurriculumSubject.fromJson(response.data ?? {});
  }

  Future<List<Map<String, dynamic>>> listSubjectGroups({required String roleHeader, String? className}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/subject-groups',
      queryParameters: className == null ? null : {'className': className},
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> createSubjectGroup({required Map<String, dynamic> body, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/subject-groups', data: body, options: _opts(roleHeader));
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<void> deleteSubjectGroup({required String id, required String roleHeader}) async {
    await _dio.delete<void>('/api/v1/academics/subject-groups/$id', options: _opts(roleHeader));
  }

  Future<List<SubjectAssignment>> listSubjectAssignments({required String roleHeader, String? className}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/curriculum/assignments', queryParameters: className == null ? null : {'className': className}, options: _opts(roleHeader));
    return (response.data?['items'] as List? ?? []).map((e) => SubjectAssignment.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<SubjectAssignment> createSubjectAssignment({required Map<String, dynamic> body, required String roleHeader}) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/academics/curriculum/assignments', data: body, options: _opts(roleHeader));
    return SubjectAssignment.fromJson(response.data ?? {});
  }

  Future<List<TeacherAllocation>> listTeacherAllocations({
    required String roleHeader,
    String? teacher,
    String? subject,
    String? className,
    String? stream,
    String? academicYear,
    String? term,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/teachers/allocations',
      queryParameters: {
        if (teacher != null) 'teacher': teacher,
        if (subject != null) 'subject': subject,
        if (className != null) 'class': className,
        if (stream != null) 'stream': stream,
        if (academicYear != null) 'academicYear': academicYear,
        if (term != null) 'term': term,
      },
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List? ?? []).map((e) => TeacherAllocation.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<TeacherAllocation> createTeacherAllocation({
    required Map<String, dynamic> body,
    required String roleHeader,
    bool forceOverride = false,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/teachers/allocations',
      data: {...body, if (forceOverride) 'forceOverride': true},
      options: _opts(roleHeader),
    );
    return TeacherAllocation.fromJson(response.data ?? {});
  }

  Future<Map<String, dynamic>> validateAllocationQualification({
    required String roleHeader,
    required String teacherId,
    required String subjectName,
    String? subjectId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/teachers/allocations/validate',
      data: {'teacherId': teacherId, 'subjectName': subjectName, if (subjectId != null) 'subjectId': subjectId},
      options: _opts(roleHeader),
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> teacherWorkload({
    required String roleHeader,
    required String teacherId,
    String? teacherName,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/teachers/workload/$teacherId',
      queryParameters: teacherName == null ? null : {'teacherName': teacherName},
      options: _opts(roleHeader),
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> allocationAnalytics({required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/academics/teachers/allocation-analytics', options: _opts(roleHeader));
    return response.data ?? {};
  }

  Future<List<Map<String, dynamic>>> subjectTeachersForClass({
    required String roleHeader,
    required String className,
    required String streamName,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/classes/subject-teachers',
      queryParameters: {'className': className, 'streamName': streamName},
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<TeacherAllocation> updateSyllabusProgress({required String id, required int topicsCovered, required String roleHeader}) async {
    final response = await _dio.put<Map<String, dynamic>>('/api/v1/academics/teachers/allocations/$id/syllabus', data: {'topicsCovered': topicsCovered}, options: _opts(roleHeader));
    return TeacherAllocation.fromJson(response.data ?? {});
  }

  Future<Map<String, dynamic>> previewStructure({
    required String structureType,
    bool boardingEnabled = false,
    bool transportEnabled = false,
    bool healthEnabled = true,
    bool disciplineEnabled = true,
    bool libraryEnabled = false,
    bool securityEnabled = false,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/system/structure-preview',
      queryParameters: {
        'structureType': structureType,
        'boardingEnabled': boardingEnabled.toString(),
        'transportEnabled': transportEnabled.toString(),
        'healthEnabled': healthEnabled.toString(),
        'disciplineEnabled': disciplineEnabled.toString(),
        'libraryEnabled': libraryEnabled.toString(),
        'securityEnabled': securityEnabled.toString(),
      },
    );
    return response.data ?? {};
  }

  Future<List<AcademicLevel>> getAcademicLevelsForSchool(String schoolId, {required String roleHeader}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/academics/school-structure/$schoolId/levels',
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List<dynamic>? ?? [])
        .map((e) => AcademicLevel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Map<String, dynamic>> updateSchoolStructureFlags({
    required String schoolId,
    required Map<String, dynamic> body,
    required String roleHeader,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/academics/school-structure/$schoolId',
      data: body,
      options: _opts(roleHeader),
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> getSchoolStructure({
    required String schoolId,
    required String roleHeader,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/schools/$schoolId/structure',
      options: _opts(roleHeader),
    );
    return response.data ?? {};
  }

  Future<List<AcademicLevel>> getEnabledLevels({
    required String schoolId,
    required String roleHeader,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/schools/$schoolId/levels',
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List<dynamic>? ?? [])
        .map((e) => AcademicLevel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<String>> getEnabledModules({
    required String schoolId,
    required String roleHeader,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/schools/$schoolId/enabled-modules',
      options: _opts(roleHeader),
    );
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
  }
}

final academicStructureRepositoryProvider = Provider<AcademicStructureRepository>((ref) {
  return AcademicStructureRepository(ref.watch(dioProvider));
});
