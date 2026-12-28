import 'package:school_erp_server/src/models/academic_history.dart';
import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/models/result_bundle.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/report_card_pdf.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';

typedef AcademicStructureRepositoryFactory = AcademicStructureRepository Function(String schoolId);

/// Read-only academic outcomes for parent portal and Student 360.
class AcademicResultsReadService {
  AcademicResultsReadService(
    this._repoFactory, {
    ExportService? exportService,
    StudentService? students,
    SchoolBrandingService? brandingService,
  })  : _export = exportService ?? ExportService(),
        _students = students,
        _brandingService = brandingService;

  final AcademicStructureRepositoryFactory _repoFactory;
  final ExportService _export;
  final StudentService? _students;
  final SchoolBrandingService? _brandingService;

  Future<ExportLetterhead> _resolveLetterhead(String schoolId) async {
    final branding = _brandingService;
    if (branding != null && schoolId.isNotEmpty) {
      final ctx = await branding.buildDocumentExportContext(schoolId);
      return ctx.letterhead;
    }
    return ExportLetterhead.defaults();
  }

  Future<Map<String, dynamic>> academicsForStudent({
    required String schoolId,
    required String studentId,
  }) async {
    final repo = _repoFactory(schoolId);
    final history = await repo.listAcademicHistory(studentId);
    final reportCards = await repo.listReportCards(studentId: studentId, status: 'PUBLISHED');
    final bundles = await repo.listResultBundles();
    final studentBundles = <ResultBundle>[];
    for (final bundle in bundles) {
      if (bundle.results.any((r) => r.studentId == studentId)) {
        studentBundles.add(bundle);
      }
    }

    final recentResults = <Map<String, dynamic>>[];
    for (final bundle in studentBundles) {
      final result = bundle.results.where((r) => r.studentId == studentId).firstOrNull;
      if (result == null) continue;
      final publishedForTerm = reportCards.any(
        (c) =>
            c.term == bundle.term &&
            c.academicYear == bundle.academicYear &&
            c.className == bundle.className,
      );
      if (!publishedForTerm) continue;
      recentResults.add({
        'exam': bundle.examName,
        'academicYear': bundle.academicYear,
        'term': bundle.term,
        'className': bundle.className,
        'streamName': bundle.streamName,
        'average': result.average,
        'grade': result.grade,
        'position': result.position,
        'subjectScores': result.subjectScores.map((s) => s.toJson()).toList(),
        'remark': result.remark,
      });
    }
    recentResults.sort((a, b) => (b['term'] as String).compareTo(a['term'] as String));

    final currentAverage = recentResults.isEmpty
        ? 0.0
        : (recentResults.first['average'] as num?)?.toDouble() ?? 0.0;

    return {
      'currentAverage': currentAverage,
      'averageScore': currentAverage,
      'recentResults': recentResults,
      'reportCards': reportCards.map(_reportCardForParent).toList(),
      'rankings': recentResults
          .map((r) => {
                'term': r['term'],
                'position': r['position'],
                'className': r['className'],
              })
          .toList(),
      'subjectPerformance': _subjectPerformanceFromHistory(history),
      'academicHistory': history.map((h) => h.toJson()).toList(),
    };
  }

  Future<List<Map<String, dynamic>>> publishedAnnouncements(String schoolId) async {
    final repo = _repoFactory(schoolId);
    final items = await repo.listAnnouncements();
    return items
        .where((a) => a.status == 'SENT')
        .map((a) => a.toJson())
        .toList();
  }

  Future<List<Map<String, dynamic>>> academicHistoryForStudent({
    required String schoolId,
    required String studentId,
  }) async {
    final repo = _repoFactory(schoolId);
    final history = await repo.listAcademicHistory(studentId);
    history.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    return history.map((h) => h.toJson()).toList();
  }

  Future<Map<String, dynamic>> exportPublishedReportCard({
    required String schoolId,
    required String studentId,
    required String reportCardId,
    String format = 'pdf',
  }) async {
    final repo = _repoFactory(schoolId);
    final cards = await repo.listReportCards(studentId: studentId, status: 'PUBLISHED');
    final card = cards.where((c) => c.id == reportCardId).firstOrNull;
    if (card == null) {
      throw StateError('Report card not available');
    }
    if (format.toLowerCase() == 'pdf') {
      final students = _students;
      final student = students != null ? await students.getStudent(studentId) : null;
      StudentResult? result;
      var examName = '';
      if (card.resultBundleId.isNotEmpty) {
        final bundle = (await repo.listResultBundles()).where((b) => b.id == card.resultBundleId).firstOrNull;
        examName = bundle?.examName ?? '';
        result = bundle?.results.where((r) => r.studentId == studentId).firstOrNull;
      }
      final peers = await repo.listReportCards(className: card.className);
      final classSize = peers
          .where((c) => !c.isArchive && c.term == card.term && c.streamName == card.streamName)
          .length;
      final grading = await repo.getGradingScheme('grade-default');
      final letterhead = await _resolveLetterhead(schoolId);
      return _export.reportCardPdf(
        ReportCardPdfData(
          letterhead: letterhead,
          card: card,
          student: student,
          result: result,
          examName: examName,
          classSize: classSize,
          gradingScheme: grading,
          headTeacherRemarks: 'Approved for release to parents.',
        ),
      );
    }
    final subjectLines = card.subjectPerformance
        .map((s) => '${s['subject']}: ${s['score']}/${s['maxScore']} (${s['grade']})')
        .join('; ');
    return _export.executiveReport(
      title: 'Report Card — ${card.studentName}',
      rows: [
        {'metric': 'Student', 'value': card.studentName},
        {'metric': 'Class', 'value': '${card.className} ${card.streamName}'.trim()},
        {'metric': 'Academic year', 'value': card.academicYear},
        {'metric': 'Term', 'value': card.term},
        {'metric': 'Average', 'value': '${card.average}%'},
        {'metric': 'Grade', 'value': card.grade},
        {'metric': 'Position', 'value': card.position},
        {'metric': 'Conduct', 'value': card.conductRating},
        {'metric': 'Attendance', 'value': '${card.attendancePercent}%'},
        {'metric': 'Subjects', 'value': subjectLines.isEmpty ? '—' : subjectLines},
        {'metric': 'Teacher remarks', 'value': card.teacherRemarks.isEmpty ? '—' : card.teacherRemarks},
      ],
      format: format,
      letterhead: await _resolveLetterhead(schoolId),
    );
  }

  Map<String, dynamic> _reportCardForParent(ReportCard card) => {
        'id': card.id,
        'term': card.term,
        'academicYear': card.academicYear,
        'className': card.className,
        'streamName': card.streamName,
        'average': card.average,
        'grade': card.grade,
        'position': card.position,
        'reportType': card.reportType,
        'subjectPerformance': card.subjectPerformance,
        'teacherRemarks': card.teacherRemarks,
        'conductRating': card.conductRating,
        'attendancePercent': card.attendancePercent,
        'status': card.status,
      };

  List<Map<String, dynamic>> _subjectPerformanceFromHistory(List<StudentAcademicSnapshot> history) {
    if (history.isEmpty) return [];
    final latest = history.first;
    return latest.subjects
        .map((s) => {
              'subject': s.subject,
              'score': s.score,
              'maxScore': s.maxScore,
              'grade': s.grade,
            })
        .toList();
  }
}
