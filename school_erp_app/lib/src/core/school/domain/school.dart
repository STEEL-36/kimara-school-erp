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
    this.status = 'ACTIVE',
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
  final String status;

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  String get displayName => shortName.isNotEmpty ? shortName : name;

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
        status: json['status'] as String? ?? (json['isActive'] == false ? 'INACTIVE' : 'ACTIVE'),
      );
}
