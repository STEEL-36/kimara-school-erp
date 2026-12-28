void downloadFile({
  required List<int> bytes,
  required String filename,
  String? mimeType,
}) {
  throw UnsupportedError('File download is only supported on web in this build.');
}
