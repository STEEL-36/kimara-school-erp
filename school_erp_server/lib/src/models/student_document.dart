class StudentDocument {
  const StudentDocument({
    required this.id,
    required this.schoolId,
    required this.studentId,
    required this.documentType,
    required this.fileName,
    required this.fileUrl,
    required this.version,
    required this.uploadedAt,
    this.mimeType,
    this.fileContent,
  });

  final String id;
  final String schoolId;
  final String studentId;
  final String documentType;
  final String fileName;
  final String fileUrl;
  final int version;
  final String uploadedAt;
  final String? mimeType;
  final String? fileContent;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'studentId': studentId,
        'documentType': documentType,
        'fileName': fileName,
        'fileUrl': fileUrl,
        'version': version,
        'uploadedAt': uploadedAt,
        if (mimeType != null) 'mimeType': mimeType,
        if (fileContent != null) 'fileContent': fileContent,
      };
}
