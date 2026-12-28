String? passportPhotoDocumentId(Map<String, dynamic> student) {
  final direct = student['passportPhotoDocumentId']?.toString();
  if (direct != null && direct.isNotEmpty) return direct;

  final docs = student['documents'] as List? ?? const [];
  for (final item in docs) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    if (map['documentType'] == 'PASSPORT_PHOTO') {
      final id = map['id']?.toString();
      if (id != null && id.isNotEmpty) return id;
    }
  }
  return null;
}

bool isStudentImageMime(String? mime, {String? fileName}) {
  if (mime != null && mime.startsWith('image/')) return true;
  final name = fileName?.toLowerCase() ?? '';
  return name.endsWith('.png') || name.endsWith('.jpg') || name.endsWith('.jpeg');
}

bool isStudentPdfMime(String? mime, {String? fileName}) {
  if (mime == 'application/pdf') return true;
  return fileName?.toLowerCase().endsWith('.pdf') ?? false;
}

String mimeForStudentFileName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  return 'application/octet-stream';
}
