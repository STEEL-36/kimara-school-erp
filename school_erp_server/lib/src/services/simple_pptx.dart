import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Minimal PPTX (OOXML) presentation writer — no external PowerPoint libraries.
class SimplePptx {
  SimplePptx({required this.title, required this.bullets});

  final String title;
  final List<String> bullets;

  Uint8List build() {
    final chunks = <List<String>>[];
    const perSlide = 12;
    for (var i = 0; i < bullets.length; i += perSlide) {
      chunks.add(bullets.sublist(i, (i + perSlide).clamp(0, bullets.length)));
    }
    if (chunks.isEmpty) chunks.add(const ['No data']);

    final archive = Archive();
    final contentTypeOverrides = StringBuffer();
    final presRels = StringBuffer();
    final sldIdList = StringBuffer();

    for (var i = 0; i < chunks.length; i++) {
      final slideNo = i + 1;
      final rId = 'rId$slideNo';
      final sldId = 256 + i;
      contentTypeOverrides.writeln(
        '  <Override PartName="/ppt/slides/slide$slideNo.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>',
      );
      presRels.writeln(
        '  <Relationship Id="$rId" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="slides/slide$slideNo.xml"/>',
      );
      sldIdList.writeln('    <p:sldId id="$sldId" r:id="$rId"/>');

      final slideXml = _slideXml(
        slideNo == 1 ? title : '$title (cont. $slideNo)',
        chunks[i],
      );
      final slideBytes = utf8.encode(slideXml);
      archive.addFile(ArchiveFile('ppt/slides/slide$slideNo.xml', slideBytes.length, slideBytes));
      final slideRel = utf8.encode(
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>'
        '</Relationships>',
      );
      archive.addFile(ArchiveFile('ppt/slides/_rels/slide$slideNo.xml.rels', slideRel.length, slideRel));
    }

    final masterRId = 'rId${chunks.length + 1}';
    presRels.writeln(
      '  <Relationship Id="$masterRId" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="slideMasters/slideMaster1.xml"/>',
    );

    final contentTypes = utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-officedocument.presentationml.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>
  <Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>
  <Override PartName="/ppt/slideLayouts/slideLayout1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>
$contentTypeOverrides</Types>''');

    final rootRels = utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/>
</Relationships>''');

    final presXml = utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:presentation xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"
                xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
                xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="$masterRId"/></p:sldMasterIdLst>
  <p:sldIdLst>
$sldIdList  </p:sldIdLst>
  <p:sldSz cx="9144000" cy="6858000" type="screen4x3"/>
  <p:notesSz cx="6858000" cy="9144000"/>
</p:presentation>''');

    final presRelsBytes = utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
$presRels</Relationships>''');

    final slideLayoutXml = utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sldLayout xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"
             xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
             xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" type="titleAndObj" preserve="1">
  <p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/></p:spTree></p:cSld>
</p:sldLayout>''');

    final slideLayoutRels = utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="../slideMasters/slideMaster1.xml"/>
</Relationships>''');

    final slideMasterXml = utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sldMaster xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"
             xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
             xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/></p:spTree></p:cSld>
  <p:sldLayoutIdLst><p:sldLayoutId id="2147483649" r:id="rId1"/></p:sldLayoutIdLst>
</p:sldMaster>''');

    final slideMasterRels = utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>
</Relationships>''');

    archive
      ..addFile(ArchiveFile('[Content_Types].xml', contentTypes.length, contentTypes))
      ..addFile(ArchiveFile('_rels/.rels', rootRels.length, rootRels))
      ..addFile(ArchiveFile('ppt/presentation.xml', presXml.length, presXml))
      ..addFile(ArchiveFile('ppt/_rels/presentation.xml.rels', presRelsBytes.length, presRelsBytes))
      ..addFile(ArchiveFile('ppt/slideLayouts/slideLayout1.xml', slideLayoutXml.length, slideLayoutXml))
      ..addFile(ArchiveFile('ppt/slideLayouts/_rels/slideLayout1.xml.rels', slideLayoutRels.length, slideLayoutRels))
      ..addFile(ArchiveFile('ppt/slideMasters/slideMaster1.xml', slideMasterXml.length, slideMasterXml))
      ..addFile(ArchiveFile('ppt/slideMasters/_rels/slideMaster1.xml.rels', slideMasterRels.length, slideMasterRels));

    return Uint8List.fromList(ZipEncoder().encode(archive)!);
  }

  String _slideXml(String heading, List<String> lines) {
    final bulletsXml = lines
        .map((line) => '<a:p><a:r><a:rPr lang="en-US" sz="1800"/><a:t>• ${_xml(line)}</a:t></a:r></a:p>')
        .join();
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"
       xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
       xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld>
    <p:spTree>
      <p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>
      <p:grpSpPr/>
      <p:sp>
        <p:nvSpPr><p:cNvPr id="2" name="Title"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr>
        <p:spPr><a:xfrm><a:off x="457200" y="274638"/><a:ext cx="8229600" cy="914400"/></a:xfrm></p:spPr>
        <p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:r><a:rPr lang="en-US" sz="2800" b="1"/><a:t>${_xml(heading)}</a:t></a:r></a:p></p:txBody>
      </p:sp>
      <p:sp>
        <p:nvSpPr><p:cNvPr id="3" name="Content"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr>
        <p:spPr><a:xfrm><a:off x="457200" y="1371600"/><a:ext cx="8229600" cy="4800600"/></a:xfrm></p:spPr>
        <p:txBody><a:bodyPr/><a:lstStyle/>$bulletsXml</p:txBody>
      </p:sp>
    </p:spTree>
  </p:cSld>
</p:sld>''';
  }

  static String _xml(String value) =>
      value.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
}

String pptxToBase64(Uint8List bytes) => base64Encode(bytes);
