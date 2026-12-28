/// Lightweight CSV parser for enterprise import previews (no external deps).
class CsvImportParser {
  static List<Map<String, String>> parse(String text) {
    final lines = text.split(RegExp(r'\r?\n')).where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) return [];

    final headers = _splitLine(lines.first).map((h) => h.trim()).toList();
    final rows = <Map<String, String>>[];

    for (var i = 1; i < lines.length; i++) {
      final cells = _splitLine(lines[i]);
      final map = <String, String>{};
      for (var c = 0; c < headers.length; c++) {
        map[headers[c]] = c < cells.length ? cells[c].trim() : '';
      }
      rows.add(map);
    }
    return rows;
  }

  static List<String> _splitLine(String line) {
    final result = <String>[];
    final buffer = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
        continue;
      }
      if (ch == ',' && !inQuotes) {
        result.add(buffer.toString());
        buffer.clear();
        continue;
      }
      buffer.write(ch);
    }
    result.add(buffer.toString());
    return result;
  }

  static String templateCsv(List<String> headers, List<List<String>> sampleRows) {
    final buffer = StringBuffer()..writeln(headers.join(','));
    for (final row in sampleRows) {
      buffer.writeln(row.map(_escape).join(','));
    }
    return buffer.toString();
  }

  static String _escape(String v) {
    if (v.contains(',') || v.contains('"') || v.contains('\n')) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }
}
