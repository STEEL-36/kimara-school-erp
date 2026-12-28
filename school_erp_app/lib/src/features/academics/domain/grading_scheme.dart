class GradingBand {
  const GradingBand({
    required this.minScore,
    required this.maxScore,
    required this.grade,
    required this.remark,
  });

  final int minScore;
  final int maxScore;
  final String grade;
  final String remark;

  factory GradingBand.fromJson(Map<String, dynamic> json) => GradingBand(
        minScore: (json['minScore'] as num?)?.toInt() ?? 0,
        maxScore: (json['maxScore'] as num?)?.toInt() ?? 0,
        grade: json['grade'] as String? ?? '',
        remark: json['remark'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'minScore': minScore,
        'maxScore': maxScore,
        'grade': grade,
        'remark': remark,
      };
}

class GradingScheme {
  const GradingScheme({
    required this.id,
    required this.name,
    required this.schemeType,
    this.applicableClass,
    this.bands = const [],
  });

  final String id;
  final String name;
  final String schemeType;
  final String? applicableClass;
  final List<GradingBand> bands;

  factory GradingScheme.fromJson(Map<String, dynamic> json) => GradingScheme(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        schemeType: json['schemeType'] as String? ?? 'GENERAL',
        applicableClass: json['applicableClass'] as String?,
        bands: (json['bands'] as List<dynamic>? ?? [])
            .map((e) => GradingBand.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'schemeType': schemeType,
        'applicableClass': applicableClass,
        'bands': bands.map((b) => b.toJson()).toList(),
      };
}

abstract final class GradingSchemeType {
  static const general = 'GENERAL';
  static const classSpecific = 'CLASS_SPECIFIC';
  static const national = 'NATIONAL';

  static const labels = {
    general: 'General',
    classSpecific: 'Class-specific',
    national: 'National examination',
  };
}
