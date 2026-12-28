/// HR teacher qualification profile (stored in employee profile academicInfo + subject rows).
class TeacherQualificationProfile {
  const TeacherQualificationProfile({
    this.qualification = '',
    this.degree = '',
    this.diploma = '',
    this.certificate = '',
    this.majorSubject = '',
    this.teachingSubjects = const [],
    this.registrationNumber = '',
    this.teachingLicenseNumber = '',
    this.experienceYears = 0,
  });

  final String qualification;
  final String degree;
  final String diploma;
  final String certificate;
  final String majorSubject;
  final List<String> teachingSubjects;
  final String registrationNumber;
  final String teachingLicenseNumber;
  final int experienceYears;

  Map<String, dynamic> toJson() => {
        'qualification': qualification,
        'degree': degree,
        'diploma': diploma,
        'certificate': certificate,
        'majorSubject': majorSubject,
        'teachingSubjects': teachingSubjects,
        'registrationNumber': registrationNumber,
        'teachingLicenseNumber': teachingLicenseNumber,
        'experienceYears': experienceYears,
      };

  factory TeacherQualificationProfile.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return const TeacherQualificationProfile();
    return TeacherQualificationProfile(
      qualification: json['qualification'] as String? ?? '',
      degree: json['degree'] as String? ?? '',
      diploma: json['diploma'] as String? ?? '',
      certificate: json['certificate'] as String? ?? '',
      majorSubject: json['majorSubject'] as String? ?? '',
      teachingSubjects: (json['teachingSubjects'] as List? ?? []).map((e) => e.toString()).toList(),
      registrationNumber: json['registrationNumber'] as String? ?? '',
      teachingLicenseNumber: json['teachingLicenseNumber'] as String? ?? '',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
    );
  }
}

class TeacherSubjectQualification {
  const TeacherSubjectQualification({
    required this.id,
    required this.schoolId,
    required this.teacherId,
    required this.subjectId,
    required this.subjectName,
    this.level = 'SECONDARY',
    this.isPrimarySubject = false,
    this.createdAt,
  });

  final String id;
  final String schoolId;
  final String teacherId;
  final String subjectId;
  final String subjectName;
  final String level;
  final bool isPrimarySubject;
  final String? createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'teacherId': teacherId,
        'subjectId': subjectId,
        'subjectName': subjectName,
        'level': level,
        'isPrimarySubject': isPrimarySubject,
        if (createdAt != null) 'createdAt': createdAt,
      };

  factory TeacherSubjectQualification.fromJson(Map<String, dynamic> json) => TeacherSubjectQualification(
        id: json['id'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? '',
        teacherId: json['teacherId'] as String? ?? '',
        subjectId: json['subjectId'] as String? ?? '',
        subjectName: json['subjectName'] as String? ?? '',
        level: json['level'] as String? ?? 'SECONDARY',
        isPrimarySubject: json['isPrimarySubject'] == true || json['isPrimarySubject']?.toString() == '1',
        createdAt: json['createdAt'] as String?,
      );
}
