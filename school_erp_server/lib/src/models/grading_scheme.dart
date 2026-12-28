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

  Map<String, dynamic> toJson() => {
        'minScore': minScore,
        'maxScore': maxScore,
        'grade': grade,
        'remark': remark,
      };

  factory GradingBand.fromJson(Map<String, dynamic> json) => GradingBand(
        minScore: (json['minScore'] as num?)?.toInt() ?? 0,
        maxScore: (json['maxScore'] as num?)?.toInt() ?? 0,
        grade: json['grade'] as String? ?? '',
        remark: json['remark'] as String? ?? '',
      );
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'schemeType': schemeType,
        'applicableClass': applicableClass,
        'bands': bands.map((b) => b.toJson()).toList(),
      };

  factory GradingScheme.fromJson(Map<String, dynamic> json) => GradingScheme(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        schemeType: json['schemeType'] as String? ?? 'GENERAL',
        applicableClass: json['applicableClass'] as String?,
        bands: (json['bands'] as List<dynamic>? ?? [])
            .map((e) => GradingBand.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
