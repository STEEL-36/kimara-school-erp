import 'package:school_erp_server/src/models/institution.dart';

/// School letterhead metadata for printable exports.
class ExportLetterhead {
  const ExportLetterhead({
    required this.schoolName,
    this.shortName = '',
    this.address = '',
    this.phone = '',
    this.email = '',
    this.registrationNumber = '',
    this.website = '',
    this.primaryColorHex = '#2563EB',
    this.logoBytes,
    this.logoMimeType,
  });

  final String schoolName;
  final String shortName;
  final String address;
  final String phone;
  final String email;
  final String registrationNumber;
  final String website;
  final String primaryColorHex;
  final List<int>? logoBytes;
  final String? logoMimeType;

  bool get hasLogoImage => logoBytes != null && logoBytes!.isNotEmpty;

  factory ExportLetterhead.defaults({String schoolName = Institution.genericSchoolFallback}) => ExportLetterhead(
        schoolName: schoolName,
        shortName: '',
        address: 'Dar es Salaam, Tanzania',
        phone: '+255 000 000 000',
        email: 'info@demo.school.tz',
        registrationNumber: 'REG-0001',
      );

  factory ExportLetterhead.fromMaps({
    Map<String, dynamic>? school,
    Map<String, dynamic>? branding,
    String fallbackName = Institution.genericSchoolFallback,
    List<int>? logoBytes,
    String? logoMimeType,
    String? letterheadAddressOverride,
    String? registrationNumberOverride,
  }) {
    final name = _firstNonEmpty([
      school?['name'],
      branding?['appName'],
      branding?['schoolName'],
      fallbackName,
    ]);
    final location = school?['location']?.toString() ??
        _joinNonEmpty([
          school?['address'],
          school?['ward'],
          school?['district'],
          school?['region'],
        ], ', ');
    final address = _firstNonEmpty([letterheadAddressOverride, location]);
    final regNo = _firstNonEmpty([
      registrationNumberOverride,
      school?['registrationNumber'],
    ]);
    return ExportLetterhead(
      schoolName: name,
      shortName: _firstNonEmpty([school?['shortName'], branding?['shortName']]),
      address: address,
      phone: _firstNonEmpty([school?['phone'], branding?['supportPhone']]),
      email: _firstNonEmpty([school?['email'], branding?['supportEmail'], branding?['emailAddress']]),
      registrationNumber: regNo,
      website: branding?['domain']?.toString() ?? '',
      primaryColorHex: branding?['primaryColor']?.toString() ?? '#2563EB',
      logoBytes: logoBytes,
      logoMimeType: logoMimeType,
    );
  }

  String get logoInitials {
    final parts = schoolName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'S';
    String initial(String s) => s.isNotEmpty ? s[0] : '';
    if (parts.length == 1) {
      final word = parts.first.toUpperCase();
      return word.length >= 2 ? word.substring(0, 2) : word;
    }
    return '${initial(parts[0])}${initial(parts[1])}'.toUpperCase();
  }

  static String _firstNonEmpty(List<Object?> values) {
    for (final v in values) {
      final text = v?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  static String _joinNonEmpty(List<Object?> values, String sep) {
    return values.map((v) => v?.toString().trim() ?? '').where((v) => v.isNotEmpty).join(sep);
  }
}
