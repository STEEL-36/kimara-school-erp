import 'dart:convert';
import 'dart:typed_data';

import 'package:school_erp_server/src/services/export_letterhead.dart';

/// A labelled field row on a printable form.
class FormPdfField {
  const FormPdfField(this.label, this.value);

  final String label;
  final String value;

  bool get isEmpty => label.trim().isEmpty && value.trim().isEmpty;
}

/// A titled section containing fields and optional notes.
class FormPdfSection {
  const FormPdfSection({
    required this.title,
    this.fields = const [],
    this.notes = const [],
    this.checklist = const [],
  });

  final String title;
  final List<FormPdfField> fields;
  final List<String> notes;
  final List<String> checklist;
}

/// Signature line at the bottom of official forms.
class FormPdfSignature {
  const FormPdfSignature(this.label);

  final String label;
}

/// Industry-standard PDF form with letterhead, sections, and footer.
class FormPdf {
  FormPdf({
    required this.letterhead,
    required this.documentTitle,
    this.referenceLabel = 'Reference',
    this.referenceNo = '',
    DateTime? generatedAt,
    this.sections = const [],
    this.signatures = const [],
    this.footerNote = 'This is a computer-generated document from School ERP.',
  }) : generatedAt = generatedAt ?? DateTime.now();

  final ExportLetterhead letterhead;
  final String documentTitle;
  final String referenceLabel;
  final String referenceNo;
  final DateTime generatedAt;
  final List<FormPdfSection> sections;
  final List<FormPdfSignature> signatures;
  final String footerNote;

  static const _pageW = 612.0;
  static const _pageH = 792.0;
  static const _marginL = 50.0;
  static const _marginR = 562.0;
  static const _contentBottom = 56.0;

  Uint8List build() {
    final pages = <String>[];

    var canvas = _PageCanvas(
      letterhead: letterhead,
      documentTitle: documentTitle,
      referenceLabel: referenceLabel,
      referenceNo: referenceNo,
      generatedAt: generatedAt,
      pageNumber: 1,
      showLetterhead: true,
    );

    void flushPage() {
      canvas.drawFooter(footerNote);
      pages.add(canvas.buffer.toString());
    }

    void newPage() {
      flushPage();
      canvas = _PageCanvas(
        letterhead: letterhead,
        documentTitle: documentTitle,
        referenceLabel: referenceLabel,
        referenceNo: referenceNo,
        generatedAt: generatedAt,
        pageNumber: pages.length + 1,
        showLetterhead: false,
      );
    }

    for (final section in sections) {
      if (!canvas.fitsSectionHeader(section.title)) newPage();
      canvas.drawSectionHeader(section.title);

      for (final field in section.fields) {
        if (field.isEmpty) continue;
        if (!canvas.fitsFieldRow()) newPage();
        canvas.drawFieldRow(field.label, field.value);
      }

      for (final note in section.notes) {
        if (!canvas.fitsNote()) newPage();
        canvas.drawNote(note);
      }

      for (final item in section.checklist) {
        if (!canvas.fitsChecklistItem()) newPage();
        canvas.drawChecklistItem(item);
      }

      canvas.gap(6);
    }

    if (signatures.isNotEmpty) {
      if (!canvas.fitsSignatures(signatures.length)) newPage();
      canvas.drawSignatures(signatures);
    }

    flushPage();
    final total = pages.length;
    final finalized = <String>[];
    for (var i = 0; i < pages.length; i++) {
      finalized.add(pages[i].replaceAll('__TOTAL_PAGES__', '$total'));
    }

    return _PdfWriter(finalized, letterhead: letterhead).build();
  }
}

class _PageCanvas {
  _PageCanvas({
    required this.letterhead,
    required this.documentTitle,
    required this.referenceLabel,
    required this.referenceNo,
    required this.generatedAt,
    required this.pageNumber,
    required this.showLetterhead,
  }) {
    if (showLetterhead) {
      _drawLetterhead();
      _drawTitleBand();
      y = _contentStartY;
    } else {
      y = _pageH - 52;
      _drawContinuedHeader();
    }
  }

  static const _marginL = FormPdf._marginL;
  static const _pageH = FormPdf._pageH;
  static const _contentStartY = 598.0;

  final ExportLetterhead letterhead;
  final String documentTitle;
  final String referenceLabel;
  final String referenceNo;
  final DateTime generatedAt;
  final int pageNumber;
  final bool showLetterhead;

  static const _marginR = FormPdf._marginR;

  final StringBuffer buffer = StringBuffer();
  double y = _contentStartY;

  void _drawLetterhead() {
    final rgb = _hexToRgb(letterhead.primaryColorHex);
    final logoSize = 48.0;
    final logoY = _pageH - 52 - logoSize;
    final jpegLogo = _jpegLogoBytes(letterhead);
    if (jpegLogo != null) {
      buffer.writeln('q');
      buffer.writeln('$logoSize 0 0 $logoSize $_marginL $logoY cm /Logo Do');
      buffer.writeln('Q');
    } else {
      buffer.writeln('q');
      buffer.writeln('${rgb.r} ${rgb.g} ${rgb.b} rg');
      buffer.writeln('$_marginL $logoY $logoSize $logoSize re f');
      buffer.writeln('Q');
      buffer.writeln('BT /F2 14 Tf 1 1 1 rg ${(_marginL + 14).toStringAsFixed(1)} ${(logoY + 16).toStringAsFixed(1)} Td (${_pdfText(letterhead.logoInitials)}) Tj ET');
    }

    var textY = _pageH - 58;
    buffer.writeln('BT /F2 14 Tf 0 0 0 rg 110 $textY Td (${_pdfText(letterhead.schoolName)}) Tj ET');
    textY -= 16;

    for (final line in [
      if (letterhead.address.isNotEmpty) letterhead.address,
      _joinMeta([letterhead.phone, letterhead.email], '  |  '),
      if (letterhead.registrationNumber.isNotEmpty) 'Reg. No: ${letterhead.registrationNumber}',
      if (letterhead.website.isNotEmpty) letterhead.website,
    ]) {
      if (line.isEmpty) continue;
      buffer.writeln('BT /F1 9 Tf 0.35 0.35 0.35 rg 110 $textY Td (${_pdfText(line)}) Tj ET');
      textY -= 12;
    }

    var rightY = _pageH - 58;
    if (referenceNo.isNotEmpty) {
      buffer.writeln('BT /F1 9 Tf 0 0 0 rg 400 $rightY Td (${_pdfText('$referenceLabel: $referenceNo')}) Tj ET');
      rightY -= 14;
    }
    final dateStr = generatedAt.toUtc().toIso8601String().substring(0, 10);
    buffer.writeln('BT /F1 9 Tf 0.35 0.35 0.35 rg 400 $rightY Td (${_pdfText('Date: $dateStr')}) Tj ET');

    final lineY = _pageH - 118;
    buffer.writeln('0.75 0.75 0.75 RG 1 w');
    buffer.writeln('$_marginL $lineY $_marginR $lineY m S');
  }

  void _drawTitleBand() {
    final titleY = _pageH - 138;
    buffer.writeln('BT /F2 12 Tf 0 0 0 rg $_marginL $titleY Td (${_pdfText(documentTitle.toUpperCase())}) Tj ET');
    buffer.writeln('0.85 0.85 0.85 rg');
    buffer.writeln('$_marginL ${titleY - 8} $_marginR ${titleY - 8} re f');
  }

  void _drawContinuedHeader() {
    buffer.writeln('BT /F2 10 Tf 0.4 0.4 0.4 rg $_marginL $y Td (${_pdfText('${letterhead.schoolName} - ${documentTitle} (continued)')}) Tj ET');
    y -= 18;
    buffer.writeln('0.85 0.85 0.85 RG 0.5 w');
    buffer.writeln('$_marginL $y $_marginR $y m S');
    y -= 14;
  }

  bool fitsSectionHeader(String title) => y - 28 >= FormPdf._contentBottom;
  bool fitsFieldRow() => y - 16 >= FormPdf._contentBottom;
  bool fitsNote() => y - 14 >= FormPdf._contentBottom;
  bool fitsChecklistItem() => y - 14 >= FormPdf._contentBottom;
  bool fitsSignatures(int count) => y - (count * 28 + 12) >= FormPdf._contentBottom;

  void drawSectionHeader(String title) {
    gap(4);
    buffer.writeln('0.93 0.95 0.98 rg');
    buffer.writeln('$_marginL ${y - 4} $_marginR ${y - 4} 18 re f');
    buffer.writeln('BT /F2 10 Tf 0.12 0.23 0.54 rg $_marginL ${y + 2} Td (${_pdfText(title.toUpperCase())}) Tj ET');
    y -= 22;
  }

  void drawFieldRow(String label, String value) {
    buffer.writeln('BT /F2 9 Tf 0.25 0.25 0.25 rg $_marginL $y Td (${_pdfText(label)}) Tj ET');
    buffer.writeln('BT /F1 9 Tf 0 0 0 rg 210 $y Td (${_pdfText(value)}) Tj ET');
    y -= 15;
  }

  void drawNote(String text) {
    buffer.writeln('BT /F1 9 Tf 0.2 0.2 0.2 rg $_marginL $y Td (${_pdfText(text)}) Tj ET');
    y -= 13;
  }

  void drawChecklistItem(String text) {
    buffer.writeln('BT /F1 9 Tf 0 0 0 rg $_marginL $y Td (${_pdfText('[x] $text')}) Tj ET');
    y -= 13;
  }

  void drawSignatures(List<FormPdfSignature> signatures) {
    gap(8);
    for (final sig in signatures) {
      buffer.writeln('0.6 0.6 0.6 RG 0.5 w');
      buffer.writeln('$_marginL $y 280 $y m S');
      buffer.writeln('BT /F1 8 Tf 0.35 0.35 0.35 rg $_marginL ${y - 12} Td (${_pdfText(sig.label)}) Tj ET');
      buffer.writeln('BT /F1 8 Tf 0.35 0.35 0.35 rg 300 ${y - 12} Td (${_pdfText('Date: __________')}) Tj ET');
      y -= 28;
    }
  }

  void gap(double amount) => y -= amount;

  void drawFooter(String note) {
    buffer.writeln('0.85 0.85 0.85 RG 0.5 w');
    buffer.writeln('$_marginL 48 $_marginR 48 m S');
    buffer.writeln('BT /F1 8 Tf 0.45 0.45 0.45 rg $_marginL 34 Td (${_pdfText(note)}) Tj ET');
    buffer.writeln('BT /F1 8 Tf 0.45 0.45 0.45 rg 480 34 Td (${_pdfText('Page $pageNumber of __TOTAL_PAGES__')}) Tj ET');
  }
}

class _PdfWriter {
  _PdfWriter(this.pageStreams, {required this.letterhead});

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
          '${pageIds[i]} 0 obj<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${FormPdf._pageW.toInt()} ${FormPdf._pageH.toInt()}] '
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

class _Rgb {
  const _Rgb(this.r, this.g, this.b);
  final double r;
  final double g;
  final double b;
}

_Rgb _hexToRgb(String hex) {
  var h = hex.replaceAll('#', '');
  if (h.length == 3) {
    h = h.split('').map((c) => '$c$c').join();
  }
  if (h.length != 6) return const _Rgb(0.145, 0.388, 0.922);
  final n = int.tryParse(h, radix: 16) ?? 0x2563EB;
  return _Rgb(((n >> 16) & 0xFF) / 255, ((n >> 8) & 0xFF) / 255, (n & 0xFF) / 255);
}

String _joinMeta(List<String> parts, String sep) =>
    parts.map((p) => p.trim()).where((p) => p.isNotEmpty).join(sep);

String _pdfText(String value) =>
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

String pdfToBase64(Uint8List bytes) => base64Encode(bytes);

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
