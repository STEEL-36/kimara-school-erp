import 'package:school_erp_server/src/models/grading_scheme.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/attendance_records_repository.dart';
import 'package:school_erp_server/src/repositories/class_teacher_repository.dart';

/// Computes real promotion / report-card metrics from academic and attendance data.
class StudentAcademicMetrics {
  const StudentAcademicMetrics._();

  static Future<({
    double averageScore,
    double attendancePercent,
    double subjectPassRate,
  })> computeForStudent({
    required String studentId,
    required AcademicStructureRepository academicRepo,
    AttendanceRecordsRepository? attendanceRecords,
    ClassTeacherRepository? classTeacherRepo,
    String? className,
    String? streamName,
    double passThreshold = 50,
  }) async {
    final averageScore = await _averageFromResults(studentId, academicRepo);
    final attendancePercent = await _attendancePercent(
      studentId: studentId,
      attendanceRecords: attendanceRecords,
      classTeacherRepo: classTeacherRepo,
      className: className,
      streamName: streamName,
    );
    final subjectPassRate = await _subjectPassRate(
      studentId: studentId,
      academicRepo: academicRepo,
      passThreshold: passThreshold,
    );
    return (
      averageScore: averageScore,
      attendancePercent: attendancePercent,
      subjectPassRate: subjectPassRate,
    );
  }

  static Future<double> _averageFromResults(
    String studentId,
    AcademicStructureRepository repo,
  ) async {
    final history = await repo.listAcademicHistory(studentId);
    final termResults = history.where((h) => h.snapshotType == 'TERM_RESULT' || h.snapshotType == 'ANNUAL_RESULT');
    if (termResults.isNotEmpty) {
      termResults.toList().sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
      return termResults.first.average;
    }
    final bundles = await repo.listResultBundles();
    for (final bundle in bundles.reversed) {
      final result = bundle.results.where((r) => r.studentId == studentId).firstOrNull;
      if (result != null) return result.average;
    }
    return 0;
  }

  static Future<double> _attendancePercent({
    required String studentId,
    AttendanceRecordsRepository? attendanceRecords,
    ClassTeacherRepository? classTeacherRepo,
    String? className,
    String? streamName,
  }) async {
    if (attendanceRecords != null) {
      final pct = await attendanceRecords.attendancePercentForStudent(studentId);
      if (pct > 0) return pct;
    }
    if (classTeacherRepo != null && className != null && className.isNotEmpty) {
      final history = await classTeacherRepo.listAttendanceHistory(
        className: className,
        streamName: streamName ?? '',
        studentId: studentId,
      );
      if (history.isNotEmpty) {
        var present = 0;
        for (final row in history) {
          final status = (row['status'] as String? ?? row['mark'] as String? ?? '').toUpperCase();
          if (status == 'PRESENT' || status == 'LATE') present++;
        }
        return double.parse(((present / history.length) * 100).toStringAsFixed(1));
      }
    }
    return 0;
  }

  static Future<double> _subjectPassRate({
    required String studentId,
    required AcademicStructureRepository academicRepo,
    required double passThreshold,
  }) async {
    final sheets = await academicRepo.listMarkSheets();
    final approved = sheets.where((s) => _isApproved(s.status)).toList();
    if (approved.isEmpty) return 0;

    var scheme = await academicRepo.getGradingScheme('grade-default');
    scheme ??= await _ensureDefaultScheme(academicRepo);

    var passed = 0;
    var counted = 0;
    for (final sheet in approved) {
      final entry = sheet.entries.where((e) => e.studentId == studentId).firstOrNull;
      if (entry?.score == null) continue;
      counted++;
      final grade = _gradeForScore(scheme, entry!.score!);
      if (grade != 'F' && entry.score! >= passThreshold) passed++;
    }
    if (counted == 0) return 0;
    return double.parse(((passed / counted) * 100).toStringAsFixed(1));
  }

  static bool _isApproved(String status) =>
      status == MarkSheetStatus.approved ||
      status == MarkSheetStatus.published ||
      status == MarkSheetStatus.locked;

  static String _gradeForScore(GradingScheme? scheme, double score) {
    if (scheme == null || scheme.bands.isEmpty) {
      if (score >= 75) return 'A';
      if (score >= 65) return 'B';
      if (score >= 50) return 'C';
      if (score >= 40) return 'D';
      return 'F';
    }
    for (final band in scheme.bands) {
      if (score >= band.minScore && score <= band.maxScore) return band.grade;
    }
    return 'F';
  }

  static Future<GradingScheme> _ensureDefaultScheme(AcademicStructureRepository repo) async {
    const defaultScheme = GradingScheme(
      id: 'grade-default',
      name: 'Tanzania O-Level Default',
      schemeType: 'PERCENTAGE',
      bands: [
        GradingBand(minScore: 75, maxScore: 100, grade: 'A', remark: 'Excellent'),
        GradingBand(minScore: 65, maxScore: 74, grade: 'B', remark: 'Very good'),
        GradingBand(minScore: 50, maxScore: 64, grade: 'C', remark: 'Good'),
        GradingBand(minScore: 40, maxScore: 49, grade: 'D', remark: 'Satisfactory'),
        GradingBand(minScore: 0, maxScore: 39, grade: 'F', remark: 'Fail'),
      ],
    );
    return repo.saveGradingScheme(defaultScheme);
  }
}
