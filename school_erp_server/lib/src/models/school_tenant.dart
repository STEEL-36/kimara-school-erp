class SchoolTenant {
  const SchoolTenant({
    required this.id,
    required this.name,
    required this.location,
    required this.level,
    required this.isActive,
  });

  final String id;
  final String name;
  final String location;
  final String level;
  final bool isActive;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'level': level,
        'isActive': isActive,
      };

  factory SchoolTenant.fromJson(Map<String, dynamic> json) => SchoolTenant(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        location: json['location'] as String? ?? '',
        level: json['level'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? true,
      );
}
