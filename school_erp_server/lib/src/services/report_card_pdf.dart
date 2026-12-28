import 'dart:convert';
import 'dart:typed_data';

import 'package:school_erp_server/src/models/grading_scheme.dart';
import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/models/result_bundle.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';

/// Printable subject row on a student report card.
class ReportCardSubjectRow {
  const ReportCardSubjectRow({
    required this.subject,
    required this.score,
    required this.maxScore,
    required this.grade,
    this.remark = '',
  });

  final String subject;
  final double score;
  final double maxScore;
  final String grade;
  final String remark;
}

/// All fields required for an industry-standard school report card (PDF).
class ReportCardPdfData {
  const ReportCardPdfData({
    required this.letterhead,
    required this.card,
    this.student,
    this.result,
    this.examName = '',
    this.classSize = 0,
    this.gradingScheme,
    this.headTeacherRemarks = '',
    this.generatedAt,
  });

  final ExportLetterhead letterhead;
  final ReportCard card;
  final StudentRegistration? student;
  final StudentResult? result;
  final String examName;
  final int classSize;
  final GradingScheme? gradingScheme;
  final String headTeacherRemarks;
  final DateTime? generatedAt;

  List<ReportCardSubjectRow> get subjects => [
        for (final raw in card.subjectPerformance)
          ReportCardSubjectRow(
            subject: '${raw['subject'] ?? ''}',
            score: (raw['score'] as num?)?.toDouble() ?? 0,
            maxScore: (raw['maxScore'] as num?)?.toDouble() ?? 100,
            grade: '${raw['grade'] ?? ''}',
            remark: _remarkForGrade('${raw['grade'] ?? ''}'),
          ),
      ];

  double get totalScore => result?.totalMarks ?? subjects.fold(0.0, (a, s) => a + s.score);

  double get totalMaxScore =>
      result != null && subjects.isNotEmpty
          ? subjects.fold(0.0, (a, s) => a + s.maxScore)
          : subjects.fold(0.0, (a, s) => a + s.maxScore);

  String _remarkForGrade(String grade) {
    final bands = gradingScheme?.bands ?? const [];
    for (final b in bands) {
      if (b.grade == grade) return b.remark;
    }
    return switch (grade) {
      'A' => 'Excellent',
      'B' => 'Very Good',
      'C' => 'Good',
      'D' => 'Satisfactory',
      'F' => 'Fail',
      _ => '',
    };
  }
}

/// Industry-standard student progress report (Tanzania / East Africa layout).
class ReportCardPdf {
  ReportCardPdf(this.data);

  final ReportCardPdfData data;

  static const _pageW = 612.0;
  static const _pageH = 792.0;
  static const _marginL = 42.0;
  static const _marginR = 570.0;

  Uint8List build() => ReportCardPdf.buildBooklet([data]);

  static Uint8List buildBooklet(List<ReportCardPdfData> cards) {
    if (cards.isEmpty) {
      return ReportCardPdf(
        ReportCardPdfData(
          letterhead: ExportLetterhead.defaults(),
          card: const ReportCard(
            id: 'empty',
            studentId: '',
            studentName: 'No data',
            className: '',
            term: '',
            academicYear: '',
            average: 0,
            grade: '',
            position: 0,
            conductRating: '',
            attendancePercent: 0,
            status: '',
          ),
        ),
      ).build();
    }
    final pages = <String>[];
    for (var i = 0; i < cards.length; i++) {
      pages.add(_ReportCardPage(cards[i], pageNumber: i + 1, totalPages: cards.length).render());
    }
    return _ReportCardPdfWriter(pages, letterhead: cards.first.letterhead).build();
  }
}

class _ReportCardPage {
  _ReportCardPage(this.data, {required this.pageNumber, required this.totalPages});

  final ReportCardPdfData data;
  final int pageNumber;
  final int totalPages;

  final StringBuffer _buf = StringBuffer();
  double _y = ReportCardPdf._pageH - 48;

  String render() {
    _drawLetterhead();
    _drawTitleBand();
    _drawStudentPanel();
    _drawSubjectTable();
    _drawSummaryPanel();
    _drawRemarks();
    _drawGradingKey();
    _drawSignatures();
    _drawFooter();
    return _buf.toString();
  }

  void _drawLetterhead() {
    final lh = data.letterhead;
    final rgb = _hexToRgb(lh.primaryColorHex);
    const logoSize = 46.0;
    final logoY = ReportCardPdf._pageH - 46 - logoSize;
    final jpegLogo = _jpegLogoBytes(lh);
    if (jpegLogo != null) {
      _buf.writeln('q');
      _buf.writeln('$logoSize 0 0 $logoSize ${ReportCardPdf._marginL} $logoY cm /Logo Do');
      _buf.writeln('Q');
    } else {
      _buf.writeln('q');
      _buf.writeln('${rgb.r} ${rgb.g} ${rgb.b} rg');
      _buf.writeln('${ReportCardPdf._marginL} $logoY $logoSize $logoSize re f');
      _buf.writeln('Q');
      _buf.writeln(
        'BT /F2 13 Tf 1 1 1 rg ${(ReportCardPdf._marginL + 12).toStringAsFixed(1)} ${(logoY + 15).toStringAsFixed(1)} Td (${_t(lh.logoInitials)}) Tj ET',
      );
    }

    var textY = ReportCardPdf._pageH - 54;
    _buf.writeln('BT /F2 13 Tf 0 0 0 rg 98 $textY Td (${_t(lh.schoolName)}) Tj ET');
    textY -= 14;
    for (final line in [
      if (lh.address.isNotEmpty) lh.address,
      _join([lh.phone, lh.email], '  |  '),
      if (lh.registrationNumber.isNotEmpty) 'Reg. No: ${lh.registrationNumber}',
    ]) {
      if (line.isEmpty) continue;
      _buf.writeln('BT /F1 8 Tf 0.35 0.35 0.35 rg 98 $textY Td (${_t(line)}) Tj ET');
      textY -= 11;
    }

    final ref = data.card.id.isNotEmpty ? data.card.id : 'RC-${DateTime.now().millisecondsSinceEpoch}';
    _buf.writeln('BT /F1 8 Tf 0 0 0 rg 400 ${ReportCardPdf._pageH - 54} Td (${_t('Ref: $ref')}) Tj ET');
    final dateStr = (data.generatedAt ?? DateTime.now()).toUtc().toIso8601String().substring(0, 10);
    _buf.writeln('BT /F1 8 Tf 0.35 0.35 0.35 rg 400 ${ReportCardPdf._pageH - 66} Td (${_t('Date: $dateStr')}) Tj ET');

    final lineY = ReportCardPdf._pageH - 112;
    _buf.writeln('0.75 0.75 0.75 RG 1 w');
    _buf.writeln('${ReportCardPdf._marginL} $lineY ${ReportCardPdf._marginR} $lineY m S');
    _y = lineY - 18;
  }

  void _drawTitleBand() {
    final rgb = _hexToRgb(data.letterhead.primaryColorHex);
    _buf.writeln('${rgb.r} ${rgb.g} ${rgb.b} rg');
    _buf.writeln('${ReportCardPdf._marginL} ${_y - 22} ${ReportCardPdf._marginR} ${_y - 22} 24 re f');
    _buf.writeln('BT /F2 11 Tf 1 1 1 rg 220 ${_y - 6} Td (${_t('STUDENT PROGRESS REPORT')}) Tj ET');
    _y -= 32;

    final meta = 'Academic Year: ${data.card.academicYear}   |   Term: ${data.card.term}'
        '${data.examName.isNotEmpty ? '   |   Examination: ${data.examName}' : ''}';
    _buf.writeln('BT /F1 9 Tf 0.2 0.2 0.2 rg ${ReportCardPdf._marginL} $_y Td (${_t(meta)}) Tj ET');
    _y -= 16;
  }

  void _drawStudentPanel() {
    _sectionHeader('Student Information');
    final st = data.student;
    final gender = st?.gender.isNotEmpty == true ? st!.gender : '-';
    final admission = st?.admissionNo.isNotEmpty == true ? st!.admissionNo : '-';
    final classLabel = '${data.card.className} ${data.card.streamName}'.trim();
    _twoCol('Full Name', data.card.studentName, 'Admission No.', admission);
    _twoCol('Class / Stream', classLabel, 'Sex', gender);
    _twoCol('Report Type', data.card.reportType, 'Status', data.card.status);
    _gap(6);
  }

  void _drawSubjectTable() {
    _sectionHeader('Subject Performance');
    const cols = [28.0, 188.0, 72.0, 52.0, 118.0];
    final xs = <double>[ReportCardPdf._marginL];
    for (final w in cols) {
      xs.add(xs.last + w);
    }
    final tableTop = _y;
    const rowH = 16.0;
    const headerH = 18.0;

    _fillRect(ReportCardPdf._marginL, tableTop - headerH, ReportCardPdf._marginR, headerH, 0.93, 0.95, 0.98);
    _tableHeaders(xs, tableTop, ['#', 'Subject', 'Marks', 'Grade', 'Remark']);

    var rowY = tableTop - headerH;
    final subjects = data.subjects;
    if (subjects.isEmpty) {
      rowY -= rowH;
      _hline(rowY + rowH, ReportCardPdf._marginL, ReportCardPdf._marginR);
      _cell(ReportCardPdf._marginL + 4, rowY + 4, 'No subject marks recorded for this term.');
    } else {
      for (var i = 0; i < subjects.length; i++) {
        rowY -= rowH;
        if (i.isOdd) {
          _fillRect(ReportCardPdf._marginL, rowY, ReportCardPdf._marginR - ReportCardPdf._marginL, rowH, 0.98, 0.98, 0.98);
        }
        final s = subjects[i];
        final marks = '${s.score.toStringAsFixed(s.score % 1 == 0 ? 0 : 1)}/${s.maxScore.toStringAsFixed(0)}';
        _cell(xs[0] + 4, rowY + 4, '${i + 1}');
        _cell(xs[1] + 4, rowY + 4, s.subject);
        _cell(xs[2] + 4, rowY + 4, marks);
        _cell(xs[3] + 4, rowY + 4, s.grade);
        _cell(xs[4] + 4, rowY + 4, s.remark);
        _hline(rowY, ReportCardPdf._marginL, ReportCardPdf._marginR);
      }
    }

    _hline(tableTop, ReportCardPdf._marginL, ReportCardPdf._marginR);
    _hline(tableTop - headerH, ReportCardPdf._marginL, ReportCardPdf._marginR);
    for (final x in xs) {
      _vline(x, rowY, tableTop);
    }
    _vline(ReportCardPdf._marginR, rowY, tableTop);
    _y = rowY - 10;
  }

  void _drawSummaryPanel() {
    _sectionHeader('Academic Summary');
    final r = data.result;
    final avg = data.card.average.toStringAsFixed(1);
    final total = data.totalScore.toStringAsFixed(data.totalScore % 1 == 0 ? 0 : 1);
    final max = data.totalMaxScore.toStringAsFixed(0);
    final position = data.card.position > 0
        ? '${data.card.position}${data.classSize > 0 ? ' of ${data.classSize}' : ''}'
        : '-';
    final standing = r?.division.isNotEmpty == true ? r!.division : _standingFromAverage(data.card.average);
    final gpa = r != null ? r.gpa.toStringAsFixed(2) : '-';

    _twoCol('Total Marks', '$total / $max', 'Average', '$avg%');
    _twoCol('Overall Grade', data.card.grade, 'Standing', standing);
    _twoCol('Class Position', position, 'GPA', gpa);
    _twoCol('Conduct', data.card.conductRating, 'Attendance', '${data.card.attendancePercent.toStringAsFixed(1)}%');
    _gap(4);
  }

  void _drawRemarks() {
    _sectionHeader('Comments');
    _remarkBlock("Class Teacher's Remarks", data.card.teacherRemarks);
    _remarkBlock("Head Teacher's Remarks", data.headTeacherRemarks);
  }

  void _drawGradingKey() {
    final bands = data.gradingScheme?.bands ?? const [];
    if (bands.isEmpty) {
      _buf.writeln(
        'BT /F1 7.5 Tf 0.4 0.4 0.4 rg ${ReportCardPdf._marginL} $_y Td (${_t('Grading: A=75-100 Excellent | B=65-74 Very Good | C=50-64 Good | D=40-49 Satisfactory | F=0-39 Fail')}) Tj ET',
      );
      _y -= 12;
      return;
    }
    final parts = bands.map((b) => '${b.grade}=${b.minScore.toInt()}-${b.maxScore.toInt()} ${b.remark}').join(' | ');
    _buf.writeln('BT /F1 7.5 Tf 0.4 0.4 0.4 rg ${ReportCardPdf._marginL} $_y Td (${_t('Grading Scale: $parts')}) Tj ET');
    _y -= 12;
  }

  void _drawSignatures() {
    _gap(8);
    final sigY = _y;
    _sigLine(ReportCardPdf._marginL, sigY, 'Class Teacher');
    _sigLine(310, sigY, 'Head Teacher');
    _sigLine(ReportCardPdf._marginL, sigY - 42, 'Parent / Guardian');
    _sigLine(310, sigY - 42, 'School Stamp');
    _y = sigY - 70;
  }

  void _drawFooter() {
    _buf.writeln('0.85 0.85 0.85 RG 0.5 w');
    _buf.writeln('${ReportCardPdf._marginL} 42 ${ReportCardPdf._marginR} 42 m S');
    _buf.writeln(
      'BT /F1 7.5 Tf 0.45 0.45 0.45 rg ${ReportCardPdf._marginL} 30 Td (${_t('Official school report card generated by School ERP. Not valid without school stamp and authorised signatures.')}) Tj ET',
    );
    _buf.writeln(
      'BT /F1 7.5 Tf 0.45 0.45 0.45 rg 470 30 Td (${_t('Page $pageNumber of $totalPages')}) Tj ET',
    );
  }

  void _sectionHeader(String title) {
    _buf.writeln('0.12 0.23 0.54 rg');
    _buf.writeln('${ReportCardPdf._marginL} ${_y - 3} 4 14 re f');
    _buf.writeln('BT /F2 9 Tf 0.12 0.23 0.54 rg ${ReportCardPdf._marginL + 8} $_y Td (${_t(title.toUpperCase())}) Tj ET');
    _y -= 18;
  }

  void _twoCol(String l1, String v1, String l2, String v2) {
    _buf.writeln('BT /F2 8 Tf 0.35 0.35 0.35 rg ${ReportCardPdf._marginL} $_y Td (${_t(l1)}) Tj ET');
    _buf.writeln('BT /F1 9 Tf 0 0 0 rg 130 $_y Td (${_t(v1)}) Tj ET');
    _buf.writeln('BT /F2 8 Tf 0.35 0.35 0.35 rg 300 $_y Td (${_t(l2)}) Tj ET');
    _buf.writeln('BT /F1 9 Tf 0 0 0 rg 390 $_y Td (${_t(v2)}) Tj ET');
    _y -= 14;
  }

  void _remarkBlock(String label, String text) {
    _buf.writeln('BT /F2 8 Tf 0.25 0.25 0.25 rg ${ReportCardPdf._marginL} $_y Td (${_t(label)}) Tj ET');
    _y -= 12;
    final body = text.trim().isEmpty ? '______________________________________________________________________________' : text.trim();
    final wrapped = _wrap(body, 92);
    for (final line in wrapped.take(3)) {
      _buf.writeln('BT /F1 9 Tf 0 0 0 rg ${ReportCardPdf._marginL} $_y Td (${_t(line)}) Tj ET');
      _y -= 12;
    }
    _gap(4);
  }

  void _sigLine(double x, double y, String label) {
    _buf.writeln('0.6 0.6 0.6 RG 0.5 w');
    _buf.writeln('$x ${y - 18} ${x + 220} ${y - 18} m S');
    _buf.writeln('BT /F1 8 Tf 0.35 0.35 0.35 rg $x ${y - 30} Td (${_t(label)}) Tj ET');
    _buf.writeln('BT /F1 8 Tf 0.35 0.35 0.35 rg ${x + 150} ${y - 30} Td (${_t('Date: ____________')}) Tj ET');
  }

  void _tableHeaders(List<double> xs, double top, List<String> headers) {
    for (var i = 0; i < headers.length; i++) {
      _buf.writeln('BT /F2 8 Tf 0.12 0.23 0.54 rg ${xs[i] + 4} ${top - 13} Td (${_t(headers[i])}) Tj ET');
    }
  }

  void _cell(double x, double y, String text) {
    _buf.writeln('BT /F1 8.5 Tf 0 0 0 rg $x $y Td (${_t(_truncate(text, 28))}) Tj ET');
  }

  void _hline(double y, double x1, double x2) {
    _buf.writeln('0.82 0.82 0.82 RG 0.5 w');
    _buf.writeln('$x1 $y $x2 $y m S');
  }

  void _vline(double x, double y1, double y2) {
    _buf.writeln('0.82 0.82 0.82 RG 0.5 w');
    _buf.writeln('$x $y1 $x $y2 m S');
  }

  void _fillRect(double x, double y, double w, double h, double r, double g, double b) {
    _buf.writeln('$r $g $b rg');
    _buf.writeln('$x $y $w $h re f');
  }

  void _gap(double n) => _y -= n;

  String _standingFromAverage(double avg) {
    if (avg >= 75) return 'Excellent';
    if (avg >= 65) return 'Very Good';
    if (avg >= 50) return 'Good';
    if (avg >= 40) return 'Satisfactory';
    return 'Needs Support';
  }
}

class _ReportCardPdfWriter {
  _ReportCardPdfWriter(this.pageStreams, {required this.letterhead});

  final List<String> pageStreams;
  final ExportLetterhead letterhead;

  Uint8List build() {
    final pagesKidRefs = <String>[];
    var nextId = 5;
    final contentIds = <int>[];
    final pageIds = <int>[];

    final jpegLogo = _jpegLogoBytes(letterhead);
    final logoObjectId = jpegLogo != null ? nextId++ : null;

    for (var i = 0; i < pageStreams.length; i++) {
      final pageId = nextId++;
      final contentId = nextId++;
      pageIds.add(pageId);
      contentIds.add(contentId);
      pagesKidRefs.add('$pageId 0 R');
    }

    final header = '%PDF-1.4\n';
    final bodyBytes = <int>[...utf8.encode(header)];
    final offsets = <int>[0];

    void addObject(List<List<int>> chunks) {
      offsets.add(bodyBytes.length);
      for (final chunk in chunks) {
        bodyBytes.addAll(chunk);
      }
    }

    addObject([utf8.encode('1 0 obj<< /Type /Catalog /Pages 2 0 R >>endobj\n')]);
    addObject([utf8.encode('2 0 obj<< /Type /Pages /Kids [${pagesKidRefs.join(' ')}] /Count ${pageStreams.length} >>endobj\n')]);
    addObject([utf8.encode('3 0 obj<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>endobj\n')]);
    addObject([utf8.encode('4 0 obj<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>endobj\n')]);

    if (logoObjectId != null && jpegLogo != null) {
      final dims = _jpegDimensions(jpegLogo);
      addObject([
        utf8.encode(
          '$logoObjectId 0 obj<< /Type /XObject /Subtype /Image /Width ${dims.$1} /Height ${dims.$2} '
          '/ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode /Length ${jpegLogo.length} >>stream\n',
        ),
        jpegLogo,
        utf8.encode('\nendstream\nendobj\n'),
      ]);
    }

    for (var i = 0; i < pageStreams.length; i++) {
      final stream = pageStreams[i];
      final xObject = logoObjectId != null ? ' /XObject << /Logo $logoObjectId 0 R >>' : '';
      addObject([
        utf8.encode(
          '${pageIds[i]} 0 obj<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${ReportCardPdf._pageW.toInt()} ${ReportCardPdf._pageH.toInt()}] '
          '/Contents ${contentIds[i]} 0 R /Resources << /Font << /F1 3 0 R /F2 4 0 R >>$xObject >> >>endobj\n',
        ),
      ]);
      addObject([utf8.encode('${contentIds[i]} 0 obj<< /Length ${stream.length} >>stream\n$stream\nendstream\nendobj\n')]);
    }

    final xrefStart = bodyBytes.length;
    final xref = StringBuffer('xref\n0 ${offsets.length}\n0000000000 65535 f \n');
    for (var i = 1; i < offsets.length; i++) {
      xref.write('${offsets[i].toString().padLeft(10, '0')} 00000 n \n');
    }
    bodyBytes.addAll(utf8.encode('$xref'));
    bodyBytes.addAll(utf8.encode('trailer<< /Size ${offsets.length} /Root 1 0 R >>\n'));
    bodyBytes.addAll(utf8.encode('startxref\n$xrefStart\n%%EOF'));
    return Uint8List.fromList(bodyBytes);
  }
}

String reportCardFileSlug(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');

List<String> _wrap(String text, int maxChars) {
  final words = text.split(RegExp(r'\s+'));
  final lines = <String>[];
  var current = StringBuffer();
  for (final w in words) {
    if (current.isEmpty) {
      current.write(w);
    } else if (current.length + 1 + w.length <= maxChars) {
      current.write(' $w');
    } else {
      lines.add(current.toString());
      current = StringBuffer(w);
    }
  }
  if (current.isNotEmpty) lines.add(current.toString());
  return lines.isEmpty ? [''] : lines;
}

String _truncate(String value, int max) => value.length <= max ? value : '${value.substring(0, max - 1)}.';

String _t(String value) =>
    _asciiSafe(value).replaceAll('\\', '\\\\').replaceAll('(', '\\(').replaceAll(')', '\\)');

String _asciiSafe(String input) {
  final buf = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x20 && rune <= 0x7E) {
      buf.writeCharCode(rune);
    } else {
      buf.write(switch (rune) {
        0x2014 || 0x2013 => '-',
        0x2022 || 0x00B7 => '-',
        0x2018 || 0x2019 => "'",
        0x201C || 0x201D => '"',
        _ => '?',
      });
    }
  }
  return buf.toString();
}

String _join(List<String> parts, String sep) => parts.map((p) => p.trim()).where((p) => p.isNotEmpty).join(sep);

class _Rgb {
  const _Rgb(this.r, this.g, this.b);
  final double r;
  final double g;
  final double b;
}

_Rgb _hexToRgb(String hex) {
  var h = hex.replaceAll('#', '');
  if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
  if (h.length != 6) return const _Rgb(0.145, 0.388, 0.922);
  final n = int.tryParse(h, radix: 16) ?? 0x2563EB;
  return _Rgb(((n >> 16) & 0xFF) / 255, ((n >> 8) & 0xFF) / 255, (n & 0xFF) / 255);
}

Uint8List? _jpegLogoBytes(ExportLetterhead letterhead) {
  if (!letterhead.hasLogoImage) return null;
  final bytes = Uint8List.fromList(letterhead.logoBytes!);
  final mime = letterhead.logoMimeType?.toLowerCase() ?? '';
  if (mime == 'image/jpeg' || mime == 'image/jpg') return bytes;
  if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xD8) return bytes;
  return null;
}

(int, int) _jpegDimensions(Uint8List bytes) {
  for (var i = 0; i < bytes.length - 8; i++) {
    if (bytes[i] != 0xFF) continue;
    final marker = bytes[i + 1];
    if (marker == 0xC0 || marker == 0xC2) {
      final height = (bytes[i + 5] << 8) + bytes[i + 6];
      final width = (bytes[i + 7] << 8) + bytes[i + 8];
      if (width > 0 && height > 0) return (width, height);
    }
  }
  return (128, 128);
}
