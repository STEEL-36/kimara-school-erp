import 'file_view_stub.dart' if (dart.library.html) 'file_view_web.dart' as impl;

void viewFile({
  required List<int> bytes,
  required String filename,
  String? mimeType,
}) {
  impl.viewFile(bytes: bytes, filename: filename, mimeType: mimeType);
}

bool get canViewFileInBrowser => impl.canViewFileInBrowser;
