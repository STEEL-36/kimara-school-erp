import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/models/academic_unit.dart';
import 'package:school_erp_server/src/tenant/academic_unit_filter.dart';
import 'package:test/test.dart';

void main() {
  test('filters secondary classes from lower unit lists', () {
    final cards = [
      const ReportCard(
        id: '1',
        studentId: 's1',
        studentName: 'A',
        className: 'Standard III',
        term: 'T1',
        academicYear: '2026',
        average: 70,
        grade: 'B',
        position: 1,
        conductRating: 'Good',
        attendancePercent: 90,
        status: 'DRAFT',
      ),
      const ReportCard(
        id: '2',
        studentId: 's2',
        studentName: 'B',
        className: 'Form II',
        term: 'T1',
        academicYear: '2026',
        average: 65,
        grade: 'C',
        position: 2,
        conductRating: 'Good',
        attendancePercent: 88,
        status: 'DRAFT',
      ),
    ];

    final lower = filterReportCards(cards, 'LOWER');
    final secondary = filterReportCards(cards, 'SECONDARY');

    expect(lower, hasLength(1));
    expect(lower.first.className, 'Standard III');
    expect(secondary, hasLength(1));
    expect(secondary.first.className, 'Form II');
  });

  test('classNameInAcademicUnit distinguishes lower vs secondary', () {
    expect(classNameInAcademicUnit('Form II', 'SECONDARY'), isTrue);
    expect(classNameInAcademicUnit('Form II', 'LOWER'), isFalse);
    expect(classNameInAcademicUnit('Standard III', 'LOWER'), isTrue);
    expect(classNameInAcademicUnit('Baby Class', 'LOWER'), isTrue);
    expect(academicUnitForRole('classTeacher'), isNull);
    expect(academicUnitForRole('headmasterLower'), 'LOWER');
    expect(academicUnitForRole('academicMasterSecondary'), 'SECONDARY');
  });
}
