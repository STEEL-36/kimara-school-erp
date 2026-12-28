import 'package:school_erp_server/src/models/school_structure_type.dart';

class SchoolConfig {
  const SchoolConfig({
    required this.id,
    this.code = '',
    required this.name,
    this.shortName = '',
    required this.registrationNumber,
    required this.region,
    required this.district,
    required this.ward,
    this.address = '',
    required this.phone,
    required this.email,
    this.logoFileName,
    required this.structureType,
    required this.isActive,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String code;
  final String name;
  final String shortName;
  final String registrationNumber;
  final String region;
  final String district;
  final String ward;
  final String address;
  final String phone;
  final String email;
  final String? logoFileName;
  final SchoolStructureType structureType;
  final bool isActive;
  final String createdAt;
  final String? updatedAt;

  String get locationLabel =>
      address.isNotEmpty ? address : '$ward, $district, $region';

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code.isNotEmpty ? code : id,
        'name': name,
        'shortName': shortName,
        'registrationNumber': registrationNumber,
        'region': region,
        'district': district,
        'ward': ward,
        'address': address,
        'phone': phone,
        'email': email,
        'logoFileName': logoFileName,
        'structureType': structureType.code,
        'structureTypeLabel': structureType.label,
        'status': isActive ? 'ACTIVE' : 'INACTIVE',
        'isActive': isActive,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'location': locationLabel,
      };

  factory SchoolConfig.fromJson(Map<String, dynamic> json) {
    final type = SchoolStructureType.fromCode(json['structureType'] as String?) ??
        SchoolStructureType.primary;
    final status = json['status'] as String?;
    final active = status != null ? status.toUpperCase() == 'ACTIVE' : json['isActive'] as bool? ?? true;
    final id = json['id'] as String? ?? '';
    return SchoolConfig(
      id: id,
      code: json['code'] as String? ?? id,
      name: json['name'] as String? ?? '',
      shortName: json['shortName'] as String? ?? '',
      registrationNumber: json['registrationNumber'] as String? ?? '',
      region: json['region'] as String? ?? '',
      district: json['district'] as String? ?? '',
      ward: json['ward'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      logoFileName: json['logoFileName'] as String?,
      structureType: type,
      isActive: active,
      createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
      updatedAt: json['updatedAt'] as String?,
    );
  }

  SchoolConfig copyWith({
    String? code,
    String? name,
    String? shortName,
    String? registrationNumber,
    String? region,
    String? district,
    String? ward,
    String? address,
    String? phone,
    String? email,
    String? logoFileName,
    SchoolStructureType? structureType,
    bool? isActive,
    String? updatedAt,
  }) {
    return SchoolConfig(
      id: id,
      code: code ?? this.code,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      region: region ?? this.region,
      district: district ?? this.district,
      ward: ward ?? this.ward,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      logoFileName: logoFileName ?? this.logoFileName,
      structureType: structureType ?? this.structureType,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
