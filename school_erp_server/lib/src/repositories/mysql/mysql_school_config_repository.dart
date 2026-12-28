import 'dart:convert';

import 'package:mysql_client/mysql_client.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/school_branding.dart';
import 'package:school_erp_server/src/models/school_document_branding.dart';
import 'package:school_erp_server/src/models/school_class_level.dart';
import 'package:school_erp_server/src/models/school_config.dart';
import 'package:school_erp_server/src/models/school_deployment.dart';
import 'package:school_erp_server/src/models/school_domain.dart';
import 'package:school_erp_server/src/models/school_runtime_config.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/models/school_theme.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';

/// School foundation data from MySQL `schools` and related tables.
class MysqlSchoolConfigRepository implements SchoolConfigRepository {
  MysqlSchoolConfigRepository(this._db);
  final MysqlDatabase _db;

  SchoolStructureType _parseStructure(String? raw) {
    return SchoolStructureType.fromCode(raw) ?? SchoolStructureType.primarySecondary;
  }

  @override
  Future<List<SchoolConfig>> listSchools({bool? activeOnly}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM schools';
    if (activeOnly == true) sql += ' WHERE is_active = 1';
    sql += ' ORDER BY name';
    final result = await conn.execute(sql);
    return result.rows.map((r) => _mapSchool(r.assoc())).toList();
  }

  SchoolConfig _mapSchool(Map<String, String?> d) {
    final status = d['status'] ?? 'ACTIVE';
    return SchoolConfig(
      id: d['id'] ?? '',
      code: d['code'] ?? '',
      name: d['name'] ?? '',
      shortName: d['short_name'] ?? '',
      registrationNumber: d['registration_number'] ?? '',
      region: d['region'] ?? '',
      district: d['district'] ?? '',
      ward: d['ward'] ?? '',
      address: d['address'] ?? '',
      phone: d['phone'] ?? '',
      email: d['email'] ?? '',
      logoFileName: d['logo_file_name'],
      structureType: _parseStructure(d['structure_type']),
      isActive: status.toUpperCase() == 'ACTIVE' || (d['is_active'] ?? '1') == '1',
      createdAt: d['created_at']?.toString() ?? DateTime.now().toUtc().toIso8601String(),
      updatedAt: d['updated_at']?.toString(),
    );
  }

  @override
  Future<SchoolConfig?> getSchool(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM schools WHERE id = :id LIMIT 1', {'id': id});
    if (result.rows.isEmpty) return null;
    return _mapSchool(result.rows.first.assoc());
  }

  @override
  Future<SchoolConfig> saveSchool(SchoolConfig school) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO schools (id, code, name, short_name, registration_number, region, district, ward, address, phone, email,
        logo_file_name, structure_type, status, is_active, created_at, updated_at)
      VALUES (:id, :code, :name, :shortName, :registrationNumber, :region, :district, :ward, :address, :phone, :email,
        :logo, :structure, :status, :active, NOW(), NOW())
      ON DUPLICATE KEY UPDATE code = VALUES(code), name = VALUES(name), short_name = VALUES(short_name),
        registration_number = VALUES(registration_number), region = VALUES(region), district = VALUES(district),
        ward = VALUES(ward), address = VALUES(address), phone = VALUES(phone), email = VALUES(email),
        logo_file_name = VALUES(logo_file_name), structure_type = VALUES(structure_type),
        status = VALUES(status), is_active = VALUES(is_active), updated_at = NOW()
      ''',
      {
        'id': school.id,
        'code': school.code.isNotEmpty ? school.code : school.id,
        'name': school.name,
        'shortName': school.shortName,
        'registrationNumber': school.registrationNumber,
        'region': school.region,
        'district': school.district,
        'ward': school.ward,
        'address': school.address,
        'phone': school.phone,
        'email': school.email,
        'logo': school.logoFileName,
        'structure': school.structureType.code,
        'status': school.isActive ? 'ACTIVE' : 'INACTIVE',
        'active': school.isActive ? 1 : 0,
      },
    );
    return school;
  }

  @override
  Future<SchoolStructure?> getSchoolStructure(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM school_structures WHERE school_id = :schoolId LIMIT 1',
      {'schoolId': schoolId},
    );
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    return SchoolStructure(
      id: d['id'] ?? schoolId,
      schoolId: schoolId,
      structureType: _parseStructure(d['structure_type']),
      prePrimaryEnabled: (d['pre_primary_enabled'] ?? '0') == '1',
      primaryEnabled: (d['primary_enabled'] ?? '0') == '1',
      secondaryEnabled: (d['secondary_enabled'] ?? '0') == '1',
      aLevelEnabled: (d['a_level_enabled'] ?? '0') == '1',
      boardingEnabled: (d['boarding_enabled'] ?? '0') == '1',
      transportEnabled: (d['transport_enabled'] ?? '0') == '1',
      healthEnabled: (d['health_enabled'] ?? '1') == '1',
      disciplineEnabled: (d['discipline_enabled'] ?? '1') == '1',
      libraryEnabled: (d['library_enabled'] ?? '0') == '1',
      securityEnabled: (d['security_enabled'] ?? '0') == '1',
      createdAt: d['created_at']?.toString() ?? DateTime.now().toUtc().toIso8601String(),
      updatedAt: d['updated_at']?.toString(),
    );
  }

  @override
  Future<SchoolStructure> saveSchoolStructure(SchoolStructure structure) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO school_structures (id, school_id, structure_type, pre_primary_enabled, primary_enabled,
        secondary_enabled, a_level_enabled, boarding_enabled, transport_enabled, health_enabled,
        discipline_enabled, library_enabled, security_enabled, created_at, updated_at)
      VALUES (:id, :schoolId, :type, :pre, :pri, :sec, :alevel, :board, :transport, :health,
        :discipline, :library, :security, NOW(), NOW())
      ON DUPLICATE KEY UPDATE structure_type = VALUES(structure_type),
        pre_primary_enabled = VALUES(pre_primary_enabled), primary_enabled = VALUES(primary_enabled),
        secondary_enabled = VALUES(secondary_enabled), a_level_enabled = VALUES(a_level_enabled),
        boarding_enabled = VALUES(boarding_enabled), transport_enabled = VALUES(transport_enabled),
        health_enabled = VALUES(health_enabled), discipline_enabled = VALUES(discipline_enabled),
        library_enabled = VALUES(library_enabled), security_enabled = VALUES(security_enabled),
        updated_at = NOW()
      ''',
      {
        'id': structure.id.isNotEmpty ? structure.id : 'ss-${structure.schoolId}',
        'schoolId': structure.schoolId,
        'type': structure.structureType.code,
        'pre': structure.prePrimaryEnabled ? 1 : 0,
        'pri': structure.primaryEnabled ? 1 : 0,
        'sec': structure.secondaryEnabled ? 1 : 0,
        'alevel': structure.aLevelEnabled ? 1 : 0,
        'board': structure.boardingEnabled ? 1 : 0,
        'transport': structure.transportEnabled ? 1 : 0,
        'health': structure.healthEnabled ? 1 : 0,
        'discipline': structure.disciplineEnabled ? 1 : 0,
        'library': structure.libraryEnabled ? 1 : 0,
        'security': structure.securityEnabled ? 1 : 0,
      },
    );
    return structure;
  }

  @override
  Future<List<SchoolClassLevel>> listClasses(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM school_class_levels WHERE school_id = :schoolId ORDER BY sort_order',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return SchoolClassLevel(
        id: d['id'] ?? '',
        schoolId: schoolId,
        academicBand: d['academic_band'] ?? '',
        className: d['class_name'] ?? '',
        sortOrder: int.tryParse(d['sort_order'] ?? '0') ?? 0,
        isActive: (d['is_active'] ?? '1') == '1',
      );
    }).toList();
  }

  @override
  Future<void> replaceClasses(String schoolId, List<SchoolClassLevel> classes) async {
    final conn = await _db.connection();
    await conn.execute('DELETE FROM school_class_levels WHERE school_id = :schoolId', {'schoolId': schoolId});
    for (final c in classes) {
      await conn.execute(
        '''
        INSERT INTO school_class_levels (id, school_id, academic_band, class_name, sort_order, is_active, created_at)
        VALUES (:id, :schoolId, :band, :name, :sort, :active, NOW())
        ''',
        {
          'id': c.id,
          'schoolId': schoolId,
          'band': c.academicBand,
          'name': c.className,
          'sort': c.sortOrder,
          'active': c.isActive ? 1 : 0,
        },
      );
    }
  }

  @override
  Future<List<SchoolModuleActivation>> listModules(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM school_modules WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return SchoolModuleActivation(
        moduleCode: d['module_code'] ?? '',
        moduleName: d['module_name'] ?? '',
        enabled: (d['enabled'] ?? '1') == '1',
      );
    }).toList();
  }

  @override
  Future<void> replaceModules(String schoolId, List<SchoolModuleActivation> modules) async {
    final conn = await _db.connection();
    await conn.execute('DELETE FROM school_modules WHERE school_id = :schoolId', {'schoolId': schoolId});
    for (final m in modules) {
      await conn.execute(
        '''
        INSERT INTO school_modules (id, school_id, module_code, module_name, enabled, created_at)
        VALUES (UUID(), :schoolId, :code, :name, :enabled, NOW())
        ''',
        {'schoolId': schoolId, 'code': m.moduleCode, 'name': m.moduleName, 'enabled': m.enabled ? 1 : 0},
      );
    }
  }

  @override
  Future<List<SchoolRoleVisibilityEntry>> listRoleVisibility(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM school_role_visibility WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return SchoolRoleVisibilityEntry(
        roleCode: d['role_code'] ?? '',
        roleName: d['role_name'] ?? '',
        visible: (d['visible'] ?? '1') == '1',
      );
    }).toList();
  }

  @override
  Future<void> replaceRoleVisibility(String schoolId, List<SchoolRoleVisibilityEntry> roles) async {
    final conn = await _db.connection();
    await conn.execute('DELETE FROM school_role_visibility WHERE school_id = :schoolId', {'schoolId': schoolId});
    for (final r in roles) {
      await conn.execute(
        '''
        INSERT INTO school_role_visibility (id, school_id, role_code, role_name, visible, created_at)
        VALUES (UUID(), :schoolId, :code, :name, :visible, NOW())
        ''',
        {'schoolId': schoolId, 'code': r.roleCode, 'name': r.roleName, 'visible': r.visible ? 1 : 0},
      );
    }
  }

  @override
  Future<List<SchoolWorkflowDefinition>> listWorkflows(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT workflow_type, stage_code, stage_order FROM school_workflow_stages WHERE school_id = :schoolId ORDER BY workflow_type, stage_order',
      {'schoolId': schoolId},
    );
    final grouped = <String, List<String>>{};
    for (final row in result.rows) {
      final d = row.assoc();
      final type = d['workflow_type'] ?? '';
      grouped.putIfAbsent(type, () => []).add(d['stage_code'] ?? '');
    }
    return grouped.entries
        .map((e) => SchoolWorkflowDefinition(workflowType: e.key, stages: e.value))
        .toList();
  }

  @override
  Future<void> replaceWorkflows(String schoolId, List<SchoolWorkflowDefinition> workflows) async {
    final conn = await _db.connection();
    await conn.execute('DELETE FROM school_workflow_stages WHERE school_id = :schoolId', {'schoolId': schoolId});
    for (final w in workflows) {
      for (var i = 0; i < w.stages.length; i++) {
        await conn.execute(
          '''
          INSERT INTO school_workflow_stages (id, school_id, workflow_type, stage_order, stage_code, created_at)
          VALUES (UUID(), :schoolId, :type, :ord, :code, NOW())
          ''',
          {'schoolId': schoolId, 'type': w.workflowType, 'ord': i, 'code': w.stages[i]},
        );
      }
    }
  }

  @override
  Future<SchoolBranding?> getBranding(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM school_branding WHERE school_id = :schoolId LIMIT 1',
      {'schoolId': schoolId},
    );
    if (result.rows.isEmpty) return null;
    return _mapBranding(result.rows.first.assoc());
  }

  @override
  Future<SchoolBranding> saveBranding(SchoolBranding branding) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO school_branding (
        id, school_id, school_name, short_name, logo_url, logo_print_base64, favicon_url, primary_color, secondary_color,
        app_name, app_short_name, domain, email_from_name, email_address, sms_sender_id,
        support_phone, support_email, privacy_policy_url, terms_url, document_branding_json, created_at, updated_at
      ) VALUES (
        :id, :schoolId, :schoolName, :shortName, :logoUrl, :logoPrintBase64, :faviconUrl, :primaryColor, :secondaryColor,
        :appName, :appShortName, :domain, :emailFromName, :emailAddress, :smsSenderId,
        :supportPhone, :supportEmail, :privacyPolicyUrl, :termsUrl, :documentBrandingJson, NOW(), NOW()
      )
      ON DUPLICATE KEY UPDATE
        school_name = VALUES(school_name),
        short_name = VALUES(short_name),
        logo_url = VALUES(logo_url),
        logo_print_base64 = VALUES(logo_print_base64),
        favicon_url = VALUES(favicon_url),
        primary_color = VALUES(primary_color),
        secondary_color = VALUES(secondary_color),
        app_name = VALUES(app_name),
        app_short_name = VALUES(app_short_name),
        domain = VALUES(domain),
        email_from_name = VALUES(email_from_name),
        email_address = VALUES(email_address),
        sms_sender_id = VALUES(sms_sender_id),
        support_phone = VALUES(support_phone),
        support_email = VALUES(support_email),
        privacy_policy_url = VALUES(privacy_policy_url),
        terms_url = VALUES(terms_url),
        document_branding_json = VALUES(document_branding_json),
        updated_at = NOW()
      ''',
      {
        'id': branding.id.isNotEmpty ? branding.id : 'brand-${branding.schoolId}',
        'schoolId': branding.schoolId,
        'schoolName': branding.schoolName,
        'shortName': branding.shortName,
        'logoUrl': branding.logoUrl,
        'logoPrintBase64': branding.logoPrintBase64,
        'faviconUrl': branding.faviconUrl,
        'primaryColor': branding.primaryColor,
        'secondaryColor': branding.secondaryColor,
        'appName': branding.appName,
        'appShortName': branding.appShortName,
        'domain': branding.domain,
        'emailFromName': branding.emailFromName,
        'emailAddress': branding.emailAddress,
        'smsSenderId': branding.smsSenderId,
        'supportPhone': branding.supportPhone,
        'supportEmail': branding.supportEmail,
        'privacyPolicyUrl': branding.privacyPolicyUrl,
        'termsUrl': branding.termsUrl,
        'documentBrandingJson': jsonEncode(branding.documentBranding.toJson()),
      },
    );
    return branding;
  }

  SchoolBranding _mapBranding(Map<String, String?> d) {
    SchoolDocumentBranding documentBranding = SchoolDocumentBranding.defaults();
    final rawDoc = d['document_branding_json'];
    if (rawDoc != null && rawDoc.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawDoc);
        if (decoded is Map) {
          documentBranding = SchoolDocumentBranding.fromJson(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
    }
    return SchoolBranding(
      id: d['id'] ?? '',
      schoolId: d['school_id'] ?? '',
      schoolName: d['school_name'] ?? '',
      shortName: d['short_name'] ?? '',
      logoUrl: d['logo_url'] ?? '',
      logoPrintBase64: d['logo_print_base64'] ?? '',
      faviconUrl: d['favicon_url'] ?? '',
      primaryColor: d['primary_color'] ?? '#2563EB',
      secondaryColor: d['secondary_color'] ?? '#1E40AF',
      appName: d['app_name'] ?? '',
      appShortName: d['app_short_name'] ?? '',
      domain: d['domain'] ?? '',
      emailFromName: d['email_from_name'] ?? '',
      emailAddress: d['email_address'] ?? '',
      smsSenderId: d['sms_sender_id'] ?? '',
      supportPhone: d['support_phone'] ?? '',
      supportEmail: d['support_email'] ?? '',
      privacyPolicyUrl: d['privacy_policy_url'] ?? '',
      termsUrl: d['terms_url'] ?? '',
      documentBranding: documentBranding,
      createdAt: d['created_at']?.toString() ?? DateTime.now().toUtc().toIso8601String(),
      updatedAt: d['updated_at']?.toString(),
    );
  }

  @override
  Future<SchoolTheme?> getTheme(String schoolId) async => null;

  @override
  Future<SchoolTheme> saveTheme(SchoolTheme theme) async => theme;

  @override
  Future<List<SchoolDomain>> listDomains(String schoolId) async => [];

  @override
  Future<SchoolDomain?> findDomainByHostname(String hostname) async => null;

  @override
  Future<SchoolDomain> saveDomain(SchoolDomain domain) async => domain;

  @override
  Future<void> replaceDomains(String schoolId, List<SchoolDomain> domains) async {}

  @override
  Future<SchoolDeployment?> getDeployment(String schoolId) async => null;

  @override
  Future<SchoolDeployment> saveDeployment(SchoolDeployment deployment) async => deployment;

  @override
  Future<void> deleteSchoolOnboarding(String schoolId) async {}

  @override
  Future<bool> schoolHasOperationalData(String schoolId) async {
    final conn = await _db.connection();
    final students = await conn.execute(
      'SELECT COUNT(*) AS cnt FROM students WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    final studentCount = int.tryParse(students.rows.first.assoc()['cnt'] ?? '0') ?? 0;
    return studentCount > 0;
  }

  @override
  Future<void> deleteSchool(String schoolId, {bool cascade = false}) async {
    final conn = await _db.connection();
    if (cascade) {
      await _purgeSchoolOperationalData(conn, schoolId);
    }
    await conn.execute(
      'DELETE FROM user_school_memberships WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    await _executeOptional(
      conn,
      'DELETE FROM user_schools WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    await conn.execute('DELETE FROM schools WHERE id = :schoolId', {'schoolId': schoolId});
  }

  Future<void> _executeOptional(
    MySQLConnectionPool conn,
    String sql,
    Map<String, dynamic> parameters,
  ) async {
    try {
      await conn.execute(sql, parameters);
    } catch (_) {
      // Table may be absent on older schemas.
    }
  }

  Future<void> _purgeSchoolOperationalData(MySQLConnectionPool conn, String schoolId) async {
    const studentJoinDeletes = <String>[
      '''
      DELETE wa FROM workflow_actions wa
      INNER JOIN workflow_requests wr ON wr.id = wa.workflow_request_id
      INNER JOIN students s ON s.id = wr.student_id
      WHERE s.school_id = :schoolId
      ''',
      '''
      DELETE wr FROM workflow_requests wr
      INNER JOIN students s ON s.id = wr.student_id
      WHERE s.school_id = :schoolId
      ''',
      '''
      DELETE sp FROM student_parents sp
      INNER JOIN students s ON s.id = sp.student_id
      WHERE s.school_id = :schoolId
      ''',
      '''
      DELETE ar FROM attendance_records ar
      INNER JOIN students s ON s.id = ar.student_id
      WHERE s.school_id = :schoolId
      ''',
      '''
      DELETE i FROM invoices i
      INNER JOIN students s ON s.id = i.student_id
      WHERE s.school_id = :schoolId
      ''',
    ];
    for (final sql in studentJoinDeletes) {
      await _executeOptional(conn, sql, {'schoolId': schoolId});
    }

    const schoolScopedTables = <String>[
      'boarding_assignments',
      'boarding_ops_records',
      'boarding_rooms',
      'boarding_hostels',
      'student_documents',
      'fee_adjustments',
      'payment_transactions',
      'erp_catalog_records',
      'academic_records',
      'staff_class_assignments',
      'staff_subject_assignments',
      'teacher_subject_qualifications',
      'teacher_workload_summary',
      'allocation_audit',
      'subject_teacher_records',
      'audit_events',
      'security_audit_log',
      'finance_accounts',
      'campuses',
      'automation_rules',
      'automation_runs',
      'automation_run_steps',
      'payroll_runs',
      'payroll_entries',
      'journal_entries',
      'workflow_requests',
    ];
    for (final table in schoolScopedTables) {
      await _executeOptional(
        conn,
        'DELETE FROM $table WHERE school_id = :schoolId',
        {'schoolId': schoolId},
      );
    }

    await _executeOptional(
      conn,
      'DELETE FROM students WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
  }
}
