import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/subject_teacher/domain/subject_teacher_models.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SubjectTeacherRepository {
  const SubjectTeacherRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/dashboard');
    return r.data ?? {};
  }

  Future<List<SubjectAssignment>> listAssignments() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/assignments');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => SubjectAssignment.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<TimetableSlot>> listTimetable() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/timetable');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => TimetableSlot.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<SubjectStudent>> listStudents({required String className, required String streamName}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/subject-teacher/students',
      queryParameters: {'className': className, 'streamName': streamName},
    );
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => SubjectStudent.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<SchemeEntry>> listScheme() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/scheme-of-work');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => SchemeEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<LessonPlanEntry>> listLessonPlans() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/lesson-plans');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => LessonPlanEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Map<String, dynamic>> loadSyllabusCoverage() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/syllabus-coverage');
    return r.data ?? {};
  }

  Future<void> recordCoverage(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/subject-teacher/syllabus-coverage', data: body);
  }

  Future<void> saveSubjectAttendance(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/subject-teacher/attendance', data: body);
  }

  Future<List<HomeworkTask>> listHomework() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/assignments-tasks');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => HomeworkTask.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<AssessmentEntry>> listAssessments() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/assessments');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => AssessmentEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<AssessmentEntry> saveAssessment(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/subject-teacher/assessments', data: body);
    return AssessmentEntry.fromJson(r.data ?? {});
  }

  Future<List<MarkEntry>> listMarks({String? assessmentId}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/subject-teacher/marks',
      queryParameters: assessmentId == null ? null : {'assessmentId': assessmentId},
    );
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => MarkEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> saveMark(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/subject-teacher/marks', data: body);
  }

  Future<void> submitMarks(String assessmentId) async {
    await _dio.post('/api/v1/subject-teacher/marks/$assessmentId/submit');
  }

  Future<Map<String, dynamic>> loadAnalytics() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/analytics');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadExams() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/exams');
    return r.data ?? {};
  }

  Future<List<MaterialEntry>> listMaterials() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/materials');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => MaterialEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<MaterialEntry> saveMaterial(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/subject-teacher/materials', data: body);
    return MaterialEntry.fromJson(Map<String, dynamic>.from(r.data ?? {}));
  }

  Future<Map<String, dynamic>> getMaterial(String id) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/materials/$id');
    return Map<String, dynamic>.from(r.data ?? {});
  }

  Future<List<SubjectRemarkEntry>> listRemarks() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/remarks');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => SubjectRemarkEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> saveRemark(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/subject-teacher/remarks', data: body);
  }

  Future<void> sendNotice(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/subject-teacher/notices', data: body);
  }

  Future<List<SubjectNoticeEntry>> listNotices() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/notices');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => SubjectNoticeEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Map<String, String>> loadSubjectAttendance({
    required String className,
    required String streamName,
    required String date,
  }) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/subject-teacher/attendance',
      queryParameters: {'className': className, 'streamName': streamName, 'date': date},
    );
    return Map<String, String>.from(r.data?['marks'] as Map? ?? {});
  }

  Future<List<DisciplineReferralEntry>> listDisciplineReferrals() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/discipline');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => DisciplineReferralEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> createDisciplineReferral(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/subject-teacher/discipline', data: body);
  }

  Future<List<TeachingDiaryEntry>> listDiaryEntries() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/diary');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => TeachingDiaryEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> saveDiaryEntry(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/subject-teacher/diary', data: body);
  }

  Future<List<StudentLeaveEntry>> listStudentLeave() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/student-leave');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => StudentLeaveEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<int> submitRemarksForApproval() async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/subject-teacher/remarks/submit');
    return (r.data?['submitted'] as num?)?.toInt() ?? 0;
  }

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/subject-teacher/reports');
    return r.data ?? {};
  }
}

final subjectTeacherRepositoryProvider = Provider<SubjectTeacherRepository>(
  (ref) => SubjectTeacherRepository(ref.watch(dioProvider)),
);
