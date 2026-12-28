// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

bool get canViewFileInBrowser => true;

void viewFile({
  required List<int> bytes,
  required String filename,
  String? mimeType,
}) {
  final contentType = mimeType ?? 'application/octet-stream';
  final blob = html.Blob([bytes], contentType);
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.window.open(url, '_blank');
  Future<void>.delayed(const Duration(seconds: 60), () {
    html.Url.revokeObjectUrl(url);
  });
}
