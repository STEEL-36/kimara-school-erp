import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Minimal DOCX (OOXML) writer — no external Word libraries.
class SimpleDocx {
  SimpleDocx({required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;

  Uint8List build() {
    final body = StringBuffer()
      ..writeln('<w:p><w:pPr><w:pStyle w:val="Title"/></w:pPr><w:r><w:t xml:space="preserve">${_xml(title)}</w:t></w:r></w:p>');
    for (final p in paragraphs) {
      body.writeln('<w:p><w:r><w:t xml:space="preserve">${_xml(p)}</w:t></w:r></w:p>');
    }
    body.writeln('<w:sectPr><w:pgSz w:w="12240" w:h="15840"/>'
        '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440"/></w:sectPr>');

    final documentXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>$body</w:body></w:document>';

    const contentTypes = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>''';

    const rels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>''';

    const docRels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"/>''';

    final archive = Archive()
      ..addFile(ArchiveFile('[Content_Types].xml', contentTypes.length, contentTypes.codeUnits))
      ..addFile(ArchiveFile('_rels/.rels', rels.length, rels.codeUnits))
      ..addFile(ArchiveFile('word/document.xml', documentXml.length, documentXml.codeUnits))
      ..addFile(ArchiveFile('word/_rels/document.xml.rels', docRels.length, docRels.codeUnits));

    return Uint8List.fromList(ZipEncoder().encode(archive)!);
  }

  static String _xml(String value) =>
      value.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
}

String docxToBase64(Uint8List bytes) => base64Encode(bytes);
