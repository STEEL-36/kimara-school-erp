import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';

/// Industry-standard DOCX form with letterhead and sections.
class FormDocx {
  FormDocx({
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

  Uint8List build() {
    final body = StringBuffer();
    final logoCell = letterhead.hasLogoImage
        ? _logoCellXml()
        : '<w:p><w:r><w:rPr><w:b/><w:sz w:val="36"/><w:color w:val="${_hexNoHash(letterhead.primaryColorHex)}"/></w:rPr>'
            '<w:t>${_xml(letterhead.logoInitials)}</w:t></w:r></w:p>';

    body.writeln('<w:tbl><w:tblPr><w:tblW w:w="9360" w:type="dxa"/></w:tblPr><w:tr>');
    body.writeln('<w:tc><w:tcPr><w:tcW w:w="1200" w:type="dxa"/></w:tcPr>$logoCell</w:tc>');
    body.writeln('<w:tc><w:tcPr><w:tcW w:w="5400" w:type="dxa"/></w:tcPr>');
    body.writeln('<w:p><w:r><w:rPr><w:b/><w:sz w:val="28"/></w:rPr><w:t>${_xml(letterhead.schoolName)}</w:t></w:r></w:p>');
    for (final line in [
      if (letterhead.address.isNotEmpty) letterhead.address,
      _join([letterhead.phone, letterhead.email], ' | '),
      if (letterhead.registrationNumber.isNotEmpty) 'Reg. No: ${letterhead.registrationNumber}',
    ]) {
      body.writeln('<w:p><w:r><w:rPr><w:sz w:val="18"/><w:color w:val="666666"/></w:rPr><w:t>${_xml(line)}</w:t></w:r></w:p>');
    }
    body.writeln('</w:tc>');
    body.writeln('<w:tc><w:tcPr><w:tcW w:w="2760" w:type="dxa"/></w:tcPr>');
    if (referenceNo.isNotEmpty) {
      body.writeln('<w:p><w:r><w:t>${_xml('$referenceLabel: $referenceNo')}</w:t></w:r></w:p>');
    }
    body.writeln('<w:p><w:r><w:rPr><w:color w:val="666666"/></w:rPr>'
        '<w:t>${_xml('Date: ${generatedAt.toUtc().toIso8601String().substring(0, 10)}')}</w:t></w:r></w:p>');
    body.writeln('</w:tc></w:tr></w:tbl>');

    body.writeln('<w:p><w:pPr><w:spacing w:after="120"/></w:pPr></w:p>');
    body.writeln('<w:p><w:pPr><w:pStyle w:val="Title"/></w:pPr>'
        '<w:r><w:rPr><w:b/><w:sz w:val="26"/></w:rPr><w:t>${_xml(documentTitle.toUpperCase())}</w:t></w:r></w:p>');

    for (final section in sections) {
      body.writeln('<w:p><w:pPr><w:spacing w:before="180" w:after="60"/></w:pPr>'
          '<w:r><w:rPr><w:b/><w:color w:val="1E40AF"/></w:rPr><w:t>${_xml(section.title.toUpperCase())}</w:t></w:r></w:p>');
      for (final field in section.fields) {
        if (field.isEmpty) continue;
        body.writeln('<w:p><w:r><w:rPr><w:b/></w:rPr><w:t xml:space="preserve">${_xml('${field.label}: ')}</w:t></w:r>'
            '<w:r><w:t xml:space="preserve">${_xml(field.value)}</w:t></w:r></w:p>');
      }
      for (final note in section.notes) {
        body.writeln('<w:p><w:r><w:t xml:space="preserve">${_xml(note)}</w:t></w:r></w:p>');
      }
      for (final item in section.checklist) {
        body.writeln('<w:p><w:r><w:t xml:space="preserve">${_xml('[x] $item')}</w:t></w:r></w:p>');
      }
    }

    if (signatures.isNotEmpty) {
      body.writeln('<w:p><w:pPr><w:spacing w:before="240"/></w:pPr></w:p>');
      for (final sig in signatures) {
        body.writeln('<w:p><w:r><w:t>${_xml('${sig.label}: _________________________    Date: __________')}</w:t></w:r></w:p>');
      }
    }

    body.writeln('<w:p><w:pPr><w:spacing w:before="240"/></w:pPr>'
        '<w:r><w:rPr><w:color w:val="888888"/><w:sz w:val="16"/></w:rPr><w:t>${_xml(footerNote)}</w:t></w:r></w:p>');
    body.writeln('<w:sectPr><w:pgSz w:w="12240" w:h="15840"/>'
        '<w:pgMar w:top="1080" w:right="1080" w:bottom="1080" w:left="1080"/></w:sectPr>');

    final documentXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
        'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" '
        'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
        'xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">'
        '<w:body>$body</w:body></w:document>';

    const rels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>''';

    final docRels = letterhead.hasLogoImage
        ? '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/logo1.${_logoExtension()}"/>
</Relationships>'''
        : '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"/>''';

    const contentTypesBase = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>''';

    final contentTypes = letterhead.hasLogoImage
        ? '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Default Extension="${_logoExtension()}" ContentType="${_logoContentType()}"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>'''
        : contentTypesBase;

    final archive = Archive()
      ..addFile(ArchiveFile('[Content_Types].xml', contentTypes.length, contentTypes.codeUnits))
      ..addFile(ArchiveFile('_rels/.rels', rels.length, rels.codeUnits))
      ..addFile(ArchiveFile('word/document.xml', documentXml.length, documentXml.codeUnits))
      ..addFile(ArchiveFile('word/_rels/document.xml.rels', docRels.length, docRels.codeUnits));

    if (letterhead.hasLogoImage) {
      final ext = _logoExtension();
      archive.addFile(
        ArchiveFile(
          'word/media/logo1.$ext',
          letterhead.logoBytes!.length,
          letterhead.logoBytes!,
        ),
      );
    }

    return Uint8List.fromList(ZipEncoder().encode(archive)!);
  }

  String _logoCellXml() => '''
<w:p>
  <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="914400" cy="914400"/>
        <wp:docPr id="1" name="School logo"/>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr><pic:cNvPr id="0" name="logo"/><pic:cNvPicPr/></pic:nvPicPr>
              <pic:blipFill><a:blip r:embed="rId2"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>
              <pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="914400" cy="914400"/></a:xfrm>
              <a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
  </w:r>
</w:p>''';

  String _logoExtension() {
    final mime = letterhead.logoMimeType?.toLowerCase() ?? '';
    if (mime.contains('jpeg') || mime.contains('jpg')) return 'jpeg';
    return 'png';
  }

  String _logoContentType() {
    return _logoExtension() == 'jpeg'
        ? 'image/jpeg'
        : 'image/png';
  }

  static String _xml(String value) =>
      value.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

  static String _hexNoHash(String hex) => hex.replaceAll('#', '');

  static String _join(List<String> parts, String sep) =>
      parts.map((p) => p.trim()).where((p) => p.isNotEmpty).join(sep);
}

String docxToBase64(Uint8List bytes) => base64Encode(bytes);
