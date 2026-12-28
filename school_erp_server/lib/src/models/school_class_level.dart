class SchoolClassLevel {
  const SchoolClassLevel({
    required this.id,
    required this.schoolId,
    required this.academicBand,
    required this.className,
    required this.sortOrder,
    required this.isActive,
  });

  final String id;
  final String schoolId;
  final String academicBand;
  final String className;
  final int sortOrder;
  final bool isActive;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'academicBand': academicBand,
        'className': className,
        'sortOrder': sortOrder,
        'isActive': isActive,
      };

  factory SchoolClassLevel.fromJson(Map<String, dynamic> json) => SchoolClassLevel(
        id: json['id'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? '',
        academicBand: json['academicBand'] as String? ?? '',
        className: json['className'] as String? ?? '',
        sortOrder: json['sortOrder'] as int? ?? 0,
        isActive: json['isActive'] as bool? ?? true,
      );
}
