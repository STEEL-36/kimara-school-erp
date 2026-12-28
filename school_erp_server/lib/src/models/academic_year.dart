class AcademicTerm {
  const AcademicTerm({
    required this.id,
    required this.academicYearId,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  final String id;
  final String academicYearId;
  final String name;
  final String startDate;
  final String endDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'academicYearId': academicYearId,
        'name': name,
        'startDate': startDate,
        'endDate': endDate,
        'status': status,
      };

  factory AcademicTerm.fromJson(Map<String, dynamic> json) => AcademicTerm(
        id: json['id'] as String? ?? '',
        academicYearId: json['academicYearId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );

  AcademicTerm copyWith({String? status}) => AcademicTerm(
        id: id,
        academicYearId: academicYearId,
        name: name,
        startDate: startDate,
        endDate: endDate,
        status: status ?? this.status,
      );
}

class AcademicYear {
  const AcademicYear({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.terms = const [],
  });

  final String id;
  final String name;
  final String startDate;
  final String endDate;
  final String status;
  final List<AcademicTerm> terms;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startDate': startDate,
        'endDate': endDate,
        'status': status,
        'terms': terms.map((t) => t.toJson()).toList(),
      };

  factory AcademicYear.fromJson(Map<String, dynamic> json) => AcademicYear(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
        terms: (json['terms'] as List<dynamic>? ?? [])
            .map((e) => AcademicTerm.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  AcademicYear copyWith({
    String? status,
    List<AcademicTerm>? terms,
  }) =>
      AcademicYear(
        id: id,
        name: name,
        startDate: startDate,
        endDate: endDate,
        status: status ?? this.status,
        terms: terms ?? this.terms,
      );
}
