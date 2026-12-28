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

  factory AcademicTerm.fromJson(Map<String, dynamic> json) => AcademicTerm(
        id: json['id'] as String? ?? '',
        academicYearId: json['academicYearId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'startDate': startDate,
        'endDate': endDate,
        'status': status,
      };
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

  Map<String, dynamic> toJson() => {
        'name': name,
        'startDate': startDate,
        'endDate': endDate,
        'status': status,
      };
}

abstract final class AcademicYearStatus {
  static const draft = 'DRAFT';
  static const active = 'ACTIVE';
  static const closed = 'CLOSED';

  static const labels = {
    draft: 'Draft',
    active: 'Active',
    closed: 'Closed',
  };
}

abstract final class TermStatus {
  static const open = 'OPEN';
  static const closed = 'CLOSED';
  static const locked = 'LOCKED';

  static const labels = {
    open: 'Open',
    closed: 'Closed',
    locked: 'Locked',
  };
}
