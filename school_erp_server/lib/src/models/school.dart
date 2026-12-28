import 'package:school_erp_server/src/models/school_config.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';

/// Core school tenant entity (multi-school foundation).
class School {
  const School({
    required this.id,
    required this.code,
    required this.name,
    this.shortName = '',
    this.registrationNumber = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.region = '',
    this.district = '',
    this.ward = '',
    this.status = SchoolStatus.active,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String code;
  final String name;
  final String shortName;
  final String registrationNumber;
  final String phone;
  final String email;
  final String address;
  final String region;
  final String district;
  final String ward;
  final SchoolStatus status;
  final String createdAt;
  final String? updatedAt;

  String get locationLabel => address.isNotEmpty ? address : '$ward, $district, $region';

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'shortName': shortName,
        'registrationNumber': registrationNumber,
        'phone': phone,
        'email': email,
        'address': address,
        'region': region,
        'district': district,
        'ward': ward,
        'status': status.code,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'location': locationLabel,
      };

  factory School.fromJson(Map<String, dynamic> json) => School(
        id: json['id'] as String? ?? '',
        code: json['code'] as String? ?? json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        shortName: json['shortName'] as String? ?? '',
        registrationNumber: json['registrationNumber'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        address: json['address'] as String? ?? '',
        region: json['region'] as String? ?? '',
        district: json['district'] as String? ?? '',
        ward: json['ward'] as String? ?? '',
        status: SchoolStatus.fromCode(json['status'] as String?) ??
            (json['isActive'] == false ? SchoolStatus.inactive : SchoolStatus.active),
        createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
        updatedAt: json['updatedAt'] as String?,
      );

  factory School.fromConfig(SchoolConfig config) => School(
        id: config.id,
        code: config.code,
        name: config.name,
        shortName: config.shortName,
        registrationNumber: config.registrationNumber,
        phone: config.phone,
        email: config.email,
        address: config.address,
        region: config.region,
        district: config.district,
        ward: config.ward,
        status: config.isActive ? SchoolStatus.active : SchoolStatus.inactive,
        createdAt: config.createdAt,
        updatedAt: config.updatedAt,
      );

  SchoolConfig toConfig({SchoolStructureType? structureType}) => SchoolConfig(
        id: id,
        code: code,
        name: name,
        shortName: shortName,
        registrationNumber: registrationNumber,
        region: region,
        district: district,
        ward: ward,
        address: address,
        phone: phone,
        email: email,
        structureType: structureType ?? SchoolStructureType.primary,
        isActive: status == SchoolStatus.active,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

enum SchoolStatus {
  active('ACTIVE'),
  inactive('INACTIVE'),
  suspended('SUSPENDED');

  const SchoolStatus(this.code);
  final String code;

  static SchoolStatus? fromCode(String? raw) {
    if (raw == null) return null;
    for (final s in SchoolStatus.values) {
      if (s.code == raw.toUpperCase()) return s;
    }
    return null;
  }
}
