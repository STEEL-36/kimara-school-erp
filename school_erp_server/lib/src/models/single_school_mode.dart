import 'package:school_erp_server/src/models/institution.dart';

/// When enabled, hides multi-school APIs and forces one combined institution.
abstract final class SingleSchoolMode {
  static const enabled = false;

  static Map<String, dynamic> institutionJson() => {
        'id': Institution.legacySchoolId,
        'name': Institution.lowerName,
        'code': Institution.code,
        'location': '',
        'level': 'COMBINED',
        'isActive': true,
        'academicUnits': ['LOWER', 'SECONDARY'],
      };
}
