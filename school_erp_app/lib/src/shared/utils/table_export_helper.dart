import 'package:flutter/services.dart';

/// Client-side CSV export for PremiumDataTable / ErpDataTable.
class TableExportHelper {
  static String toCsv({required List<String> columns, required List<List<String>> rows}) {
    final buffer = StringBuffer();
    buffer.writeln(columns.map(_escape).join(','));
    for (final row in rows) {
      buffer.writeln(row.map(_escape).join(','));
    }
    return buffer.toString();
  }

  static Future<void> copyCsvToClipboard({
    required List<String> columns,
    required List<List<String>> rows,
  }) async {
    await Clipboard.setData(ClipboardData(text: toCsv(columns: columns, rows: rows)));
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
