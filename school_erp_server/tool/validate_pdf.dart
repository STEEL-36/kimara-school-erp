import 'dart:io';

void main(List<String> args) {
  final path = args.isNotEmpty
      ? args.first
      : r'C:\Users\MUKASA\Downloads\report-card-student-5 (6).pdf';
  final data = File(path).readAsBytesSync();
  final s = String.fromCharCodes(data);
  print('size: ${data.length}');
  print('header: ${s.substring(0, 8)}');

  final xrefPos = int.parse(RegExp(r'startxref\s+(\d+)').firstMatch(s)!.group(1)!);
  print('startxref: $xrefPos');
  print('xref snippet: ${s.substring(xrefPos, xrefPos + 100)}');

  final content = RegExp(r'7 0 obj<< /Length (\d+) >>stream\n(.*?)endstream', dotAll: true).firstMatch(s);
  if (content != null) {
    final declared = int.parse(content.group(1)!);
    final body = content.group(2)!;
    print('content length declared=$declared actual=${body.length} match=${declared == body.length}');
    print('has STUDENT: ${body.contains('STUDENT')}');
  }

  final logo = RegExp(r'5 0 obj<<.*?/Length (\d+) >>stream\n', dotAll: true).firstMatch(s);
  if (logo != null) {
    final declared = int.parse(logo.group(1)!);
    final streamStart = s.indexOf('stream\n', s.indexOf('5 0 obj')) + 7;
    final streamEnd = s.indexOf('endstream', streamStart);
    final actual = streamEnd - streamStart;
    print('logo length declared=$declared actual=$actual match=${declared == actual}');
    final jpeg = data.sublist(streamStart, streamEnd);
    const needle = [0x65, 0x6E, 0x64, 0x73, 0x74, 0x72, 0x65, 0x61, 0x6D]; // endstream
    for (var i = 0; i < jpeg.length - needle.length; i++) {
      var ok = true;
      for (var j = 0; j < needle.length; j++) {
        if (jpeg[i + j] != needle[j]) {
          ok = false;
          break;
        }
      }
      if (ok) print('WARNING: endstream bytes inside JPEG at $i');
    }
  }

  // xref object offsets vs actual positions
  final xrefLines = s.substring(xrefPos).split('\n');
  final count = int.parse(xrefLines[1].trim().split(' ').last);
  print('xref entries: $count');
  for (var i = 1; i < count; i++) {
    final offset = int.parse(xrefLines[i + 2].substring(0, 10));
    final at = String.fromCharCodes(data.skip(offset).take(20));
    print('obj $i @ $offset => ${at.replaceAll('\n', '\\n')}');
  }
}
