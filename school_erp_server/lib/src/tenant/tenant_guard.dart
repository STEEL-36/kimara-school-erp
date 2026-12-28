import 'package:school_erp_server/src/tenant/tenant_context.dart';

/// Service/repository layer enforcement helpers.
class TenantGuard {
  const TenantGuard._();

  static void assertRead(TenantContext tenant, {required String? resourceSchoolId}) {
    tenant.assertResourceSchool(resourceSchoolId);
  }

  static void assertWrite(TenantContext tenant, {required String resourceSchoolId}) {
    tenant.assertSchoolAccess(resourceSchoolId);
  }

  static String requireActiveSchool(TenantContext tenant) {
    if (tenant.activeSchoolId.isEmpty) {
      throw TenantAccessDenied('No active school in security context');
    }
    return tenant.activeSchoolId;
  }

  /// Stamps schoolId on create payloads; rejects body override to another school.
  static Map<String, dynamic> stampCreate(TenantContext tenant, Map<String, dynamic> body) {
    final schoolId = requireActiveSchool(tenant);
    final supplied = body['schoolId'] as String?;
    if (supplied != null && supplied.isNotEmpty && supplied != schoolId && !tenant.isPlatformOperator) {
      throw TenantAccessDenied('Cannot create resources for another institution');
    }
    final unit = tenant.activeAcademicUnit;
    return {
      ...body,
      'schoolId': schoolId,
      if (unit != null && unit.isNotEmpty) 'academicUnit': unit,
    };
  }
}
