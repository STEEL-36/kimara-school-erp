String? passportPhotoDocumentId(Map<String, dynamic> employee) {
  final direct = employee['passportPhotoDocumentId']?.toString();
  if (direct != null && direct.isNotEmpty) return direct;

  final docs = employee['documents'] as List? ?? const [];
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

bool isImageMime(String? mime, {String? fileName}) {
  if (mime != null && mime.startsWith('image/')) return true;
  final name = fileName?.toLowerCase() ?? '';
  return name.endsWith('.png') || name.endsWith('.jpg') || name.endsWith('.jpeg');
}

bool isPdfMime(String? mime, {String? fileName}) {
  if (mime == 'application/pdf') return true;
  return fileName?.toLowerCase().endsWith('.pdf') ?? false;
}
