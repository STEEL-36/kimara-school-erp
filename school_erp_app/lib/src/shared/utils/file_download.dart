import 'file_download_stub.dart' if (dart.library.html) 'file_download_web.dart' as impl;

void downloadFile({
  required List<int> bytes,
  required String filename,
  String? mimeType,
}) {
  impl.downloadFile(bytes: bytes, filename: filename, mimeType: mimeType);
}
