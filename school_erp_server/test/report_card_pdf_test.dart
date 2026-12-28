import 'dart:io';
import 'dart:typed_data';

import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/report_card_pdf.dart';
import 'package:test/test.dart';

Uint8List _fixtureLogoJpeg() =>
    File('test/fixtures/logo_print.jpg').readAsBytesSync();

void main() {
  test('ReportCardPdf builds valid PDF with standard sections', () {
    final bytes = ReportCardPdf(
      ReportCardPdfData(
        letterhead: ExportLetterhead.defaults(schoolName: 'Dello Institution'),
        card: const ReportCard(
          id: 'rc-test-001',
          studentId: 'std-1',
          studentName: 'Amina Hassan',
          className: 'Form II',
          streamName: 'A',
          term: 'Term I',
          academicYear: '2026',
          average: 78.5,
          grade: 'B',
          position: 2,
          conductRating: 'Excellent',
          attendancePercent: 94.0,
          status: 'PUBLISHED',
          reportType: 'TERM',
          teacherRemarks: 'A disciplined and hardworking pupil. Keep it up.',
          subjectPerformance: [
            {'subject': 'Mathematics', 'score': 88, 'maxScore': 100, 'grade': 'A'},
            {'subject': 'English', 'score': 76, 'maxScore': 100, 'grade': 'B'},
            {'subject': 'Kiswahili', 'score': 82, 'maxScore': 100, 'grade': 'A'},
          ],
        ),
        examName: 'Midterm Examination',
        classSize: 8,
        headTeacherRemarks: 'Approved for release to parents.',
      ),
    ).build();

    final text = String.fromCharCodes(bytes);
    expect(text, startsWith('%PDF'));
    expect(text, contains('Dello Institution'));
    expect(text, contains('STUDENT PROGRESS REPORT'));
    expect(text, contains('Amina Hassan'));
    expect(text, contains('SUBJECT PERFORMANCE'));
    expect(text, contains('Mathematics'));
    expect(text, contains('Class Teacher'));
    expect(text, contains('Head Teacher'));
  });

  test('embeds school logo image when JPEG bytes are provided', () {
    final bytes = ReportCardPdf(
      ReportCardPdfData(
        letterhead: ExportLetterhead(
          schoolName: 'Chalinze Modern School',
          logoBytes: _fixtureLogoJpeg(),
          logoMimeType: 'image/jpeg',
        ),
        card: const ReportCard(
          id: 'rc-logo-test',
          studentId: 's1',
          studentName: 'Test Student',
          className: 'Std III',
          term: 'Term I',
          academicYear: '2026',
          average: 80,
          grade: 'A',
          position: 1,
          conductRating: 'Good',
          attendancePercent: 95,
          status: 'DRAFT',
        ),
      ),
    ).build();

    final text = String.fromCharCodes(bytes);
    expect(text, contains('/Logo Do'));
    expect(text, contains('/Subtype /Image'));
    expect(text, contains('/DCTDecode'));
    expect(text, isNot(contains('(CM)')));
    expect(_xrefObjectStarts(text, 6), startsWith('6 0 obj'));
    expect(_xrefObjectStarts(text, 7), startsWith('7 0 obj'));
  });

  test('buildBooklet produces multiple pages', () {
    final card = ReportCardPdfData(
      letterhead: ExportLetterhead.defaults(),
      card: const ReportCard(
        id: 'rc-1',
        studentId: 's1',
        studentName: 'Student One',
        className: 'Std III',
        term: 'Term I',
        academicYear: '2026',
        average: 70,
        grade: 'B',
        position: 1,
        conductRating: 'Good',
        attendancePercent: 90,
        status: 'DRAFT',
      ),
    );
    final bytes = ReportCardPdf.buildBooklet([card, card]);
    expect(bytes.length, greaterThan(2000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}

String _xrefObjectStarts(String pdf, int objectNumber) {
  final xrefPos = int.parse(RegExp(r'startxref\s+(\d+)').firstMatch(pdf)!.group(1)!);
  final lines = pdf.substring(xrefPos).split('\n');
  final offset = int.parse(lines[objectNumber + 2].substring(0, 10));
  return pdf.substring(offset, offset + 12);
}
