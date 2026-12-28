bool get canViewFileInBrowser => false;

void viewFile({
  required List<int> bytes,
  required String filename,
  String? mimeType,
}) {
  throw UnsupportedError('In-browser file preview is only supported on web in this build.');
}
