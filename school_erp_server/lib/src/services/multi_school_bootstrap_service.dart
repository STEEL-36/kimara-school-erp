import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/repositories/repository_factory.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';

/// Ensures demo lower + secondary schools exist as separate registrations on the platform.
class MultiSchoolBootstrapService {
  MultiSchoolBootstrapService({
    required DotEnv env,
    SchoolSetupService? setup,
    SchoolConfigRepository? schools,
    UserSchoolMembershipRepository? memberships,
  })  : _env = env,
        _setup = setup,
        _schools = schools,
        _memberships = memberships;

  final DotEnv _env;
  final SchoolSetupService? _setup;
  final SchoolConfigRepository? _schools;
  final UserSchoolMembershipRepository? _memberships;

  Future<void> run() async {
    if ((_env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() != 'true') return;

    final schools = _schools ?? buildSchoolConfigRepository(_env);
    final setup = _setup ?? SchoolSetupService(schools);
    final db = MysqlDatabase.shared(_env);
    final conn = await db.connection();

    await _ensureSchool(
      setup: setup,
      schools: schools,
      id: Institution.lowerSchoolId,
      name: Institution.lowerName,
      code: Institution.lowerCode,
      structureType: SchoolStructureType.prePrimaryPrimary,
    );
    await _ensureSchool(
      setup: setup,
      schools: schools,
      id: Institution.secondarySchoolId,
      name: Institution.secondaryName,
      code: Institution.secondaryCode,
      structureType: SchoolStructureType.secondaryOLevel,
    );
    await _syncDisplayNames(conn);

    final lowerSchool = await schools.getSchool(Institution.lowerSchoolId);
    final secondarySchool = await schools.getSchool(Institution.secondarySchoolId);
    if (lowerSchool != null && secondarySchool != null) {
      await _reconcileStudentSchools(conn);
      await _splitDemoMemberships(conn);
      return;
    }

    await _migrateLegacySch1(conn);
    await _splitDemoMemberships(conn);
    await _copyBrandingIfMissing(conn);
  }

  Future<void> _ensureSchool({
    required SchoolSetupService setup,
    required SchoolConfigRepository schools,
    required String id,
    required String name,
    required String code,
    required SchoolStructureType structureType,
  }) async {
    final existing = await schools.getSchool(id);
    if (existing != null) return;
    await setup.onboardSchool({
      'id': id,
      'name': name,
      'code': code,
      'structureType': structureType.code,
      'region': 'Dar es Salaam',
      'district': 'Kinondoni',
    });
  }

  Future<void> _syncDisplayNames(dynamic conn) async {
    const legacyNames = {
      'Dello Institution',
      'Dello School',
      'Shule ya Msingi na Sekondari ya Dello',
      'Chalinze Modern Pre & Primary School',
      'Chalinze Modern Secondary School',
      'Chalinze Modern School',
      'KIMARA ISLAMIC CENTRE — Pre & Primary',
      'KIMARA ISLAMIC CENTRE — Secondary',
    };

    final updates = <String, ({String name, String code})>{
      Institution.lowerSchoolId: (name: Institution.lowerName, code: Institution.lowerCode),
      Institution.secondarySchoolId: (name: Institution.secondaryName, code: Institution.secondaryCode),
    };

    for (final entry in updates.entries) {
      await conn.execute(
        'UPDATE schools SET name = :name, code = :code WHERE id = :id',
        {'id': entry.key, 'name': entry.value.name, 'code': entry.value.code},
      );

      final branding = await conn.execute(
        'SELECT school_name, app_name, short_name FROM school_branding WHERE school_id = :schoolId LIMIT 1',
        {'schoolId': entry.key},
      );
      if (branding.rows.isEmpty) continue;

      final row = branding.rows.first.assoc();
      final schoolName = row['school_name']?.toString() ?? '';
      final appName = row['app_name']?.toString() ?? '';
      final shortName = row['short_name']?.toString() ?? '';
      final syncSchoolName = schoolName.trim().isEmpty || legacyNames.contains(schoolName.trim());
      final syncAppName = appName.trim().isEmpty || legacyNames.contains(appName.trim()) || appName == schoolName;

      if (!syncSchoolName && !syncAppName) continue;

      await conn.execute(
        '''
        UPDATE school_branding
        SET school_name = :schoolName,
            app_name = :appName,
            short_name = :shortName,
            updated_at = NOW()
        WHERE school_id = :schoolId
        ''',
        {
          'schoolId': entry.key,
          'schoolName': syncSchoolName ? entry.value.name : schoolName,
          'appName': syncAppName ? entry.value.name : appName,
          'shortName': syncSchoolName ? _shortName(entry.value.name) : shortName,
        },
      );
    }
  }

  Future<void> _migrateLegacySch1(dynamic conn) async {
    final lower = Institution.lowerSchoolId;
    final secondary = Institution.secondarySchoolId;
    final legacy = Institution.legacySchoolId;

    await conn.execute('''
      UPDATE students
      SET school_id = :secondary
      WHERE (school_id = :legacy OR school_id = :lower)
        AND id LIKE 'std-rc-%'
    ''', {'secondary': secondary, 'legacy': legacy, 'lower': lower});

    await conn.execute('''
      UPDATE students
      SET school_id = :lower, academic_unit = 'LOWER'
      WHERE (school_id = :legacy OR school_id = :secondary)
        AND id LIKE 'std-lower-%'
    ''', {'lower': lower, 'legacy': legacy, 'secondary': secondary});

    await conn.execute('''
      UPDATE academic_records SET school_id = :lower
      WHERE school_id = :legacy AND (id LIKE '%lower%' OR id LIKE 'ms-lower%' OR id LIKE 'year-lower%' OR id LIKE 'term-lower%')
    ''', {'lower': lower, 'legacy': legacy});

    await conn.execute('''
      UPDATE academic_records SET school_id = :secondary
      WHERE school_id = :legacy AND (id LIKE '%rc-%' OR id LIKE 'ms-rc%')
    ''', {'secondary': secondary, 'legacy': legacy});

    await conn.execute('''
      UPDATE staff_class_assignments SET school_id = :lower
      WHERE school_id = :legacy AND user_id IN ('demo-classTeacher', 'demo-headmasterLower', 'demo-academicMasterLower')
    ''', {'lower': lower, 'legacy': legacy});

    await conn.execute('''
      UPDATE staff_class_assignments SET school_id = :secondary
      WHERE school_id = :legacy AND user_id IN ('demo-classTeacherSec', 'demo-headmasterSecondary', 'demo-academicMasterSecondary')
    ''', {'secondary': secondary, 'legacy': legacy});

    await conn.execute('''
      UPDATE staff_subject_assignments SET school_id = :lower
      WHERE school_id = :legacy AND user_id IN ('demo-subjectTeacher', 'demo-classTeacher')
    ''', {'lower': lower, 'legacy': legacy});

    await conn.execute('''
      UPDATE staff_subject_assignments SET school_id = :secondary
      WHERE school_id = :legacy AND user_id IN ('demo-subjectTeacherSec', 'demo-classTeacherSec')
    ''', {'secondary': secondary, 'legacy': legacy});

    await conn.execute('''
      UPDATE subject_teacher_records SET school_id = :lower
      WHERE school_id = :legacy AND (id LIKE 'assess-lower%' OR user_id = 'demo-subjectTeacher')
    ''', {'lower': lower, 'legacy': legacy});

    await conn.execute('''
      UPDATE hr_departments SET school_id = :lower
      WHERE school_id = :legacy
    ''', {'lower': lower, 'legacy': legacy});

    await conn.execute('''
      UPDATE erp_catalog_records SET school_id = :lower
      WHERE school_id = :legacy
        AND (id LIKE 'demo-disc-lower%' OR id LIKE 'demo-warn-lower%' OR id LIKE 'demo-med-lower%'
          OR id LIKE 'demo-bed-lower%' OR id LIKE 'demo-gate%' OR id LIKE 'demo-visitor-1')
    ''', {'lower': lower, 'legacy': legacy});

    await conn.execute('''
      UPDATE erp_catalog_records SET school_id = :secondary
      WHERE school_id = :legacy
        AND (id LIKE 'demo-disc-sec%' OR id LIKE 'demo-print%' OR id LIKE 'demo-visit-1')
    ''', {'secondary': secondary, 'legacy': legacy});

    await conn.execute('''
      UPDATE school_class_levels SET school_id = :lower
      WHERE school_id = :legacy AND (class_name LIKE 'Standard%' OR class_name LIKE 'Baby%' OR class_name LIKE 'Pre%')
    ''', {'lower': lower, 'legacy': legacy});

    await conn.execute('''
      UPDATE school_class_levels SET school_id = :secondary
      WHERE school_id = :legacy AND class_name LIKE 'Form%'
    ''', {'secondary': secondary, 'legacy': legacy});

    await conn.execute('''
      DELETE FROM finance_accounts WHERE school_id = :legacy
    ''', {'legacy': legacy});

    await conn.execute('''
      UPDATE hr_employees SET school_id = :secondary
      WHERE school_id = :legacy
        AND user_id IN ('demo-headmasterSecondary', 'demo-academicMasterSecondary', 'demo-classTeacherSec', 'demo-subjectTeacherSec')
    ''', {'secondary': secondary, 'legacy': legacy});

    await conn.execute('''
      UPDATE hr_employees SET school_id = :lower
      WHERE school_id = :legacy
        AND user_id IN ('demo-headmasterLower', 'demo-academicMasterLower', 'demo-classTeacher', 'demo-subjectTeacher')
    ''', {'lower': lower, 'legacy': legacy});

    await conn.execute('''
      UPDATE schools SET status = 'ARCHIVED', name = CONCAT(name, ' (archived)')
      WHERE id = :legacy AND status = 'ACTIVE'
    ''', {'legacy': legacy});
  }

  Future<void> _reconcileStudentSchools(dynamic conn) async {
    final lower = Institution.lowerSchoolId;
    final secondary = Institution.secondarySchoolId;
    await conn.execute('''
      UPDATE students SET school_id = :secondary, academic_unit = 'SECONDARY'
      WHERE id LIKE 'std-rc-%'
    ''', {'secondary': secondary});
    await conn.execute('''
      UPDATE students SET school_id = :lower, academic_unit = 'LOWER'
      WHERE id LIKE 'std-lower-%'
    ''', {'lower': lower});
  }

  Future<void> _splitDemoMemberships(dynamic conn) async {
    final lower = Institution.lowerSchoolId;
    final secondary = Institution.secondarySchoolId;
    final legacy = Institution.legacySchoolId;

    final lowerParents = [
      'demo-par-hassan',
      'demo-par-mwangi',
      'demo-par-joseph',
      'demo-par-kimaro',
    ];
    final secondaryParents = [
      'demo-par-mollel',
      'demo-par-nyoni',
      'demo-par-mushi',
      'demo-par-omary',
    ];

    for (final userId in lowerParents) {
      await conn.execute(
        '''
        INSERT INTO user_school_memberships (user_id, school_id, status, assigned_at)
        VALUES (:userId, :schoolId, 'ACTIVE', NOW())
        ON DUPLICATE KEY UPDATE status = 'ACTIVE'
        ''',
        {'userId': userId, 'schoolId': lower},
      );
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :legacy',
        {'userId': userId, 'legacy': legacy},
      );
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :secondary',
        {'userId': userId, 'secondary': secondary},
      );
    }

    for (final userId in secondaryParents) {
      await conn.execute(
        '''
        INSERT INTO user_school_memberships (user_id, school_id, status, assigned_at)
        VALUES (:userId, :schoolId, 'ACTIVE', NOW())
        ON DUPLICATE KEY UPDATE status = 'ACTIVE'
        ''',
        {'userId': userId, 'schoolId': secondary},
      );
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :legacy',
        {'userId': userId, 'legacy': legacy},
      );
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :lower',
        {'userId': userId, 'lower': lower},
      );
    }

    const lowerStaff = [
      'demo-headmasterLower',
      'demo-academicMasterLower',
      'demo-classTeacher',
      'demo-subjectTeacher',
      'demo-teacherLower',
    ];
    const secondaryStaff = [
      'demo-headmasterSecondary',
      'demo-academicMasterSecondary',
      'demo-classTeacherSec',
      'demo-subjectTeacherSec',
      'demo-teacherSecondary',
    ];
    const sharedStaff = [
      'demo-administration',
      'demo-accountsStaff',
      'demo-hrStaff',
      'demo-schoolDoctor',
      'demo-headSecurity',
      'demo-headChef',
      'demo-headDriver',
      'demo-schoolSecretary',
      'demo-disciplineOfficer',
      'demo-boardingGuardian',
      'demo-securityGuard',
      'demo-driver',
      'demo-printingOfficer',
    ];

    for (final userId in lowerStaff) {
      await _ensureMembership(conn, userId, lower);
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :legacy',
        {'userId': userId, 'legacy': legacy},
      );
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :secondary',
        {'userId': userId, 'secondary': secondary},
      );
    }
    for (final userId in secondaryStaff) {
      await _ensureMembership(conn, userId, secondary);
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :legacy',
        {'userId': userId, 'legacy': legacy},
      );
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :lower',
        {'userId': userId, 'lower': lower},
      );
    }
    for (final userId in sharedStaff) {
      await _ensureMembership(conn, userId, lower);
      await _ensureMembership(conn, userId, secondary);
      await conn.execute(
        'DELETE FROM user_school_memberships WHERE user_id = :userId AND school_id = :legacy',
        {'userId': userId, 'legacy': legacy},
      );
    }

    final memberships = _memberships;
    if (memberships != null) return;
  }

  Future<void> _ensureMembership(dynamic conn, String userId, String schoolId) async {
    await conn.execute(
      '''
      INSERT INTO user_school_memberships (user_id, school_id, status, assigned_at)
      SELECT :userId, :schoolId, 'ACTIVE', NOW()
      FROM DUAL
      WHERE EXISTS (SELECT 1 FROM users WHERE id = :userId)
      ON DUPLICATE KEY UPDATE status = 'ACTIVE'
      ''',
      {'userId': userId, 'schoolId': schoolId},
    );
  }

  Future<void> _copyBrandingIfMissing(dynamic conn) async {
    final legacy = Institution.legacySchoolId;
    for (final target in [Institution.lowerSchoolId, Institution.secondarySchoolId]) {
      final exists = await conn.execute(
        'SELECT 1 FROM school_branding WHERE school_id = :schoolId LIMIT 1',
        {'schoolId': target},
      );
      if (exists.rows.isNotEmpty) continue;
      await conn.execute('''
        INSERT INTO school_branding (
          school_id, school_name, short_name, motto, address, phone, email,
          logo_base64, logo_print_base64, letterhead_json, updated_at
        )
        SELECT :target, school_name, short_name, motto, address, phone, email,
          logo_base64, logo_print_base64, letterhead_json, NOW()
        FROM school_branding
        WHERE school_id = :legacy
        LIMIT 1
      ''', {'target': target, 'legacy': legacy});
    }
  }

  static String _shortName(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.isEmpty) return name;
    if (words.length == 1) {
      final word = words.first;
      return word.length <= 12 ? word : word.substring(0, 12);
    }
    return words.take(2).join(' ');
  }
}
