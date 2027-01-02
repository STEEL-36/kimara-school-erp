import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/endpoints/auth_endpoint.dart';
import 'package:school_erp_server/src/endpoints/workflow_endpoint.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/communication_item.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/http/boarding_guardian_routes.dart';
import 'package:school_erp_server/src/http/discipline_officer_routes.dart';
import 'package:school_erp_server/src/http/head_chef_routes.dart';
import 'package:school_erp_server/src/http/school_doctor_routes.dart';
import 'package:school_erp_server/src/http/school_nurse_routes.dart';
import 'package:school_erp_server/src/http/head_security_routes.dart';
import 'package:school_erp_server/src/http/security_guard_routes.dart';
import 'package:school_erp_server/src/http/school_branding_routes.dart';
import 'package:school_erp_server/src/http/school_secretary_routes.dart';
import 'package:school_erp_server/src/http/printing_officer_routes.dart';
import 'package:school_erp_server/src/http/school_director_routes.dart';
import 'package:school_erp_server/src/http/headmaster_routes.dart';
import 'package:school_erp_server/src/http/parent_routes.dart';
import 'package:school_erp_server/src/http/student_leave_routes.dart';
import 'package:school_erp_server/src/http/communication_center_routes.dart';
import 'package:school_erp_server/src/http/timetable_routes.dart';
import 'package:school_erp_server/src/http/hr_routes.dart';
import 'package:school_erp_server/src/http/automation_routes.dart';
import 'package:school_erp_server/src/http/sms_routes.dart';
import 'package:school_erp_server/src/services/automation_service.dart';
import 'package:school_erp_server/src/automation/automation_event_bus.dart';
import 'package:school_erp_server/src/models/automation_models.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_staff_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/repository_factory.dart';
import 'package:school_erp_server/src/services/staff_assignment_sync.dart';
import 'package:school_erp_server/src/services/staff_scope_service.dart';
import 'package:school_erp_server/src/services/school_analytics_service.dart';
import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/config/security_config.dart';
import 'package:school_erp_server/src/observability/prometheus_metrics.dart';
import 'package:school_erp_server/src/repositories/analytics_trends_repository.dart';
import 'package:school_erp_server/src/repositories/campus_repository.dart';
import 'package:school_erp_server/src/payments/payment_gateway_provider.dart';
import 'package:school_erp_server/src/payments/mpesa_payment_gateway.dart';
import 'package:school_erp_server/src/http/pagination.dart';
import 'package:school_erp_server/src/cache/redis_service.dart';
import 'package:school_erp_server/src/http/rate_limit_middleware.dart';
import 'package:school_erp_server/src/http/request_context.dart';
import 'package:school_erp_server/src/http/security_headers.dart';
import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/hr_staff_batch_service.dart';
import 'package:school_erp_server/src/services/timetable_service.dart';
import 'package:school_erp_server/src/services/communication_center_service.dart';
import 'package:school_erp_server/src/services/message_audience_resolver.dart';
import 'package:school_erp_server/src/repositories/school_director_repository.dart';
import 'package:school_erp_server/src/services/boarding_guardian_service.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';
import 'package:school_erp_server/src/services/head_chef_service.dart';
import 'package:school_erp_server/src/services/school_doctor_service.dart';
import 'package:school_erp_server/src/services/school_nurse_service.dart';
import 'package:school_erp_server/src/services/head_security_service.dart';
import 'package:school_erp_server/src/services/security_guard_service.dart';
import 'package:school_erp_server/src/services/school_secretary_service.dart';
import 'package:school_erp_server/src/services/printing_officer_service.dart';
import 'package:school_erp_server/src/services/school_director_service.dart';
import 'package:school_erp_server/src/services/headmaster_support_service.dart';
import 'package:school_erp_server/src/services/headmaster_service.dart';
import 'package:school_erp_server/src/http/head_boarding_routes.dart';
import 'package:school_erp_server/src/http/head_driver_routes.dart';
import 'package:school_erp_server/src/services/head_boarding_service.dart';
import 'package:school_erp_server/src/http/school_driver_routes.dart';
import 'package:school_erp_server/src/services/head_driver_service.dart';
import 'package:school_erp_server/src/services/school_driver_service.dart';
import 'package:school_erp_server/src/http/subject_teacher_routes.dart';
import 'package:school_erp_server/src/services/subject_teacher_service.dart';
import 'package:school_erp_server/src/http/class_teacher_routes.dart';
import 'package:school_erp_server/src/services/class_teacher_service.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/audit_event_repository.dart';
import 'package:school_erp_server/src/repositories/escalation_event_repository.dart';
import 'package:school_erp_server/src/repositories/login_attempt_repository.dart';
import 'package:school_erp_server/src/repositories/settings_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/token_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/academic_results_read_service.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/marks_pipeline_service.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/services/fee_billing_service.dart';
import 'package:school_erp_server/src/services/in_memory_fee_billing_service.dart';
import 'package:school_erp_server/src/services/payment_gateway_service.dart';
import 'package:school_erp_server/src/services/finance_service.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/notification_service.dart';
import 'package:school_erp_server/src/services/parent_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/settings_service.dart';
import 'package:school_erp_server/src/services/student_leave_service.dart';
import 'package:school_erp_server/src/services/student_batch_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:school_erp_server/src/workflows/workflow_engine.dart';
import 'package:school_erp_server/src/auth/jwt_service.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/academic_unit_filter.dart';
import 'package:school_erp_server/src/tenant/staff_academic_unit_service.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/tenant/tenant_guard.dart';
import 'package:school_erp_server/src/tenant/tenant_school_scope.dart';
import 'package:school_erp_server/src/tenant/tenant_resolver.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/repositories/security_audit_repository.dart';

import 'package:school_erp_server/src/http/cors_support.dart';
import 'package:school_erp_server/src/http/academic_structure_routes.dart';
import 'package:school_erp_server/src/http/academics_routes.dart';
import 'package:school_erp_server/src/http/catalog_crud_routes.dart';
import 'package:school_erp_server/src/http/module_routes.dart';
import 'package:school_erp_server/src/repositories/catalog_repository_factory.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/services/erp_modules_service.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/http/system_owner_routes.dart';
import 'package:school_erp_server/src/http/school_context_routes.dart';
import 'package:school_erp_server/src/http/white_label_routes.dart';
import 'package:school_erp_server/src/services/school_context_service.dart';
import 'package:school_erp_server/src/security/pii_cipher.dart';
import 'package:school_erp_server/src/services/object_storage_service.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/white_label_service.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/school_config_seed.dart';
import 'package:school_erp_server/src/http/school_user_routes.dart';
import 'package:school_erp_server/src/services/school_admin_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_user_management_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:school_erp_server/src/services/parent_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';
import 'package:school_erp_server/src/logging/app_logger.dart';
import 'package:school_erp_server/src/repositories/catalog_demo_fallback.dart';
import 'package:school_erp_server/src/services/production_bootstrap_service.dart';
import 'package:school_erp_server/src/database/sql_migration_runner.dart';
import 'package:school_erp_server/src/realtime/realtime_hub.dart';
import 'package:school_erp_server/src/services/school_branding_storage.dart';
import 'package:school_erp_server/src/storage/object_storage.dart';
import 'package:school_erp_server/src/auth/oidc_sso_service.dart';
import 'package:school_erp_server/src/services/enterprise_suite_service.dart';
import 'package:school_erp_server/src/http/enterprise_suite_routes.dart';
import 'package:school_erp_server/src/services/enterprise_complete_service.dart';
import 'package:school_erp_server/src/http/enterprise_complete_routes.dart';

const _searchablePages = <Map<String, String>>[
  {'title': 'Dashboard', 'category': 'Overview', 'route': '/dashboard', 'keywords': 'home start'},
  {'title': 'Students', 'category': 'People', 'route': '/students', 'keywords': 'admission scholar'},
  {'title': 'Academics', 'category': 'Academics', 'route': '/academics', 'keywords': 'classes subjects exams'},
  {'title': 'Finance', 'category': 'Finance', 'route': '/finance', 'keywords': 'fees invoice payment'},
  {'title': 'Workflow', 'category': 'Administration', 'route': '/workflow', 'keywords': 'approval request'},
  {'title': 'Communication center', 'category': 'Administration', 'route': '/communication-center', 'keywords': 'inbox approval announcement emergency message notification'},
  {'title': 'Timetable engine', 'category': 'Academics', 'route': '/academics/timetable-engine', 'keywords': 'schedule periods clash generator'},
  {'title': 'Human resources', 'category': 'HR', 'route': '/hr', 'keywords': 'employees payroll leave staff'},
  {'title': 'Automation & rules', 'category': 'Administration', 'route': '/automation', 'keywords': 'rules triggers workflow scheduler'},
  {'title': 'Calendar', 'category': 'Academics', 'route': '/calendar', 'keywords': 'schedule timetable events'},
  {'title': 'Enterprise suite', 'category': 'Operations', 'route': '/enterprise-suite', 'keywords': 'library lms quiz necta telemetry gps biometric procurement assets ledger'},
  {'title': 'Reports', 'category': 'Administration', 'route': '/reports', 'keywords': 'analytics export'},
  {'title': 'Settings', 'category': 'Administration', 'route': '/settings', 'keywords': 'configuration school'},
  {'title': 'Boarding', 'category': 'Operations', 'route': '/boarding', 'keywords': 'hostel dorm'},
  {'title': 'Health', 'category': 'Operations', 'route': '/health', 'keywords': 'clinic medical'},
  {'title': 'Security', 'category': 'Operations', 'route': '/security', 'keywords': 'gate visitor'},
  {'title': 'Parents', 'category': 'People', 'route': '/parents', 'keywords': 'guardian family'},
  {'title': 'Approval center', 'category': 'Executive', 'route': '/school-director/approvals', 'keywords': 'director principal executive approve'},
  {'title': 'Executive analytics', 'category': 'Executive', 'route': '/school-director/analytics', 'keywords': 'director insights performance'},
  {'title': 'Department monitoring', 'category': 'Executive', 'route': '/school-director/departments', 'keywords': 'director departments oversight'},
  {'title': 'Strategic goals', 'category': 'Executive', 'route': '/school-director/strategic-planning', 'keywords': 'director planning targets'},
  {'title': 'Risk & compliance', 'category': 'Executive', 'route': '/school-director/risk-compliance', 'keywords': 'director risk compliance audit'},
  {'title': 'Admissions oversight', 'category': 'Executive', 'route': '/school-director/admissions', 'keywords': 'director enrollment applications'},
  {'title': 'Executive reports', 'category': 'Executive', 'route': '/school-director/reports', 'keywords': 'director export pdf excel'},
  {'title': 'Audit logs', 'category': 'Executive', 'route': '/school-director/audit', 'keywords': 'director activity logs'},
  {'title': 'Communication center', 'category': 'Executive', 'route': '/school-director/communications', 'keywords': 'director announcements policy'},
  {'title': 'Headmaster dashboard', 'category': 'Leadership', 'route': '/headmaster', 'keywords': 'headmaster headmistress operational leader'},
  {'title': 'Register student', 'category': 'Admissions', 'route': '/headmaster/admissions', 'keywords': 'headmaster admission register enrollment'},
  {'title': 'Student management', 'category': 'Students', 'route': '/headmaster/students', 'keywords': 'headmaster students promote transfer'},
  {'title': 'Academic oversight', 'category': 'Academics', 'route': '/headmaster/academics', 'keywords': 'headmaster results exams promotions'},
  {'title': 'Staff management', 'category': 'HR', 'route': '/headmaster/staff', 'keywords': 'headmaster teachers leave attendance'},
  {'title': 'Discipline management', 'category': 'Discipline', 'route': '/headmaster/discipline', 'keywords': 'headmaster suspension expulsion'},
  {'title': 'Headmaster approvals', 'category': 'Approvals', 'route': '/headmaster/approvals', 'keywords': 'headmaster approve reject'},
  {'title': 'Headmaster reports', 'category': 'Reports', 'route': '/headmaster/reports', 'keywords': 'headmaster export pdf excel'},
];

class SchoolErpServer {
  SchoolErpServer({
    required this.host,
    required this.port,
    required CatalogStore catalogStore,
    required DotEnv env,
  })  : _env = env,
        _catalogStore = catalogStore,
        _schoolConfigRepository = buildSchoolConfigRepository(env),
        _jwt = JwtService(SecurityConfig.jwtSecret(env)),
        _userRepository = _buildUserRepository(env),
        _membershipRepository = _buildMembershipRepository(env),
        _unitAssignmentRepository = buildAcademicUnitAssignmentRepository(env),
        _securityAuditRepository = _buildSecurityAuditRepository(env),
        _rbac = RbacService(),
        _workflowEndpoint = WorkflowEndpoint(),
        _studentService = StudentService(_buildStudentRepository(env)),
        _academicStructureService = AcademicStructureService(
          buildAcademicStructureRepository(env, 'sch-1'),
          headmaster: buildHeadmasterRepository(env, catalogStore),
        ),
        _modulesService = ErpModulesService(catalogStore),
        _subjectTeacherService = SubjectTeacherService(
          buildSubjectTeacherRepository(env),
          _buildStudentRepository(env),
          StaffScopeService(
            buildClassTeacherRepository(env, catalogStore),
            buildSubjectTeacherRepository(env),
          ),
          academicRepoFactory: (schoolId) => buildAcademicStructureRepository(env, schoolId),
          qualifications: buildTeacherQualificationRepository(env),
          marksPipeline: MarksPipelineService(
            academicRepoFactory: (schoolId) => buildAcademicStructureRepository(env, schoolId),
            subjectTeacherRepo: buildSubjectTeacherRepository(env),
          ),
          studentLeave: buildStudentLeaveRepository(env),
          assignmentSync: StaffAssignmentSync(
            buildHrRepository(env),
            useMysqlRepositories(env) ? MysqlStaffAssignmentLookup(MysqlDatabase.shared(env)) : null,
            db: useMysqlRepositories(env) ? MysqlDatabase.shared(env) : null,
          ),
          attendanceRecords: buildAttendanceRecordsRepository(env),
        ),
        _headDriverService = HeadDriverService(buildHeadDriverRepository(env, catalogStore)),
        _schoolDriverService = SchoolDriverService(
          buildHeadDriverRepository(env, catalogStore),
          buildSchoolDriverRepository(env, catalogStore),
        ),
        _headBoardingService = HeadBoardingService(
          buildHeadBoardingRepository(env, catalogStore),
          students: _buildStudentRepository(env),
        ),
        _boardingGuardianService = BoardingGuardianService(
          buildHeadBoardingRepository(env, catalogStore),
          buildBoardingGuardianRepository(env, catalogStore),
        ),
        _disciplineOfficerService = DisciplineOfficerService(buildDisciplineOfficerRepository(env, catalogStore)),
        _headChefService = HeadChefService(buildHeadChefRepository(env, catalogStore)),
        _schoolDoctorService = SchoolDoctorService(buildSchoolHealthRepository(env, catalogStore)),
        _schoolNurseService = SchoolNurseService(buildSchoolHealthRepository(env, catalogStore)),
        _headSecurityService = HeadSecurityService(buildHeadSecurityRepository(env, catalogStore)),
        _securityGuardService = SecurityGuardService(
          buildHeadSecurityRepository(env, catalogStore),
          buildSecurityGuardRepository(env, catalogStore),
        ),
        _schoolDirectorRepository = buildSchoolDirectorRepository(env, catalogStore),
        _schoolSecretaryService = SchoolSecretaryService(buildSchoolSecretaryRepository(env, catalogStore)),
        _printingOfficerService = PrintingOfficerService(buildPrintingOfficerRepository(env, catalogStore)),
        _exportService = ExportService(),
        _headmasterService = HeadmasterService(
          buildHeadmasterRepository(env, catalogStore),
          exportService: ExportService(),
        ),
        _settingsService = SettingsService(_buildSettingsRepository(env)),
        _notificationService = NotificationService(),
        _financeService = FinanceService(
          _buildFinanceRepository(env),
          students: _buildStudentRepository(env),
        ),
        _feeAdjustments = buildFeeAdjustmentsRepository(env),
        _auditEvents = _buildAuditEventRepository(env),
        _escalationEventRepository = _buildEscalationEventRepository(env),
        _log = AppLogger.instance {
    _authEndpoint = _buildAuthEndpoint(
      env,
      userRepository: _userRepository,
      membershipRepository: _membershipRepository,
      schoolConfigRepository: _schoolConfigRepository,
      unitAssignmentRepository: _unitAssignmentRepository,
      securityAudit: _securityAuditRepository,
      hrRepository: buildHrRepository(env),
      studentRepository: _buildStudentRepository(env),
    );
  }

  final String host;
  final int port;
  HttpServer? _httpServer;
  Timer? _schedulerTimer;
  int? _boundPort;
  int get boundPort => _boundPort ?? port;
  final DotEnv _env;
  final JwtService _jwt;
  final UserRepository _userRepository;
  final UserSchoolMembershipRepository _membershipRepository;
  final AcademicUnitAssignmentRepository _unitAssignmentRepository;
  final SecurityAuditRepository _securityAuditRepository;
  final RbacService _rbac;
  late final AuthEndpoint _authEndpoint;
  late final TenantResolver _tenantResolver = TenantResolver(
    jwt: _jwt,
    users: _userRepository,
    unitAssignments: _unitAssignmentRepository,
    securityAudit: _securityAuditRepository,
  );
  late final ResolveTenant _resolveTenant = createResolveTenant(_tenantResolver);
  final WorkflowEndpoint _workflowEndpoint;
  final StudentService _studentService;
  late final StudentBatchService _studentBatchService = StudentBatchService(_studentService);
  final AcademicStructureService _academicStructureService;
  late final StaffAssignmentSync _staffAssignmentSync = StaffAssignmentSync(
    buildHrRepository(_env),
    useMysqlRepositories(_env) ? MysqlStaffAssignmentLookup(MysqlDatabase.shared(_env)) : null,
    db: useMysqlRepositories(_env) ? MysqlDatabase.shared(_env) : null,
  );

  late final ClassTeacherService _classTeacherService = ClassTeacherService(
    buildClassTeacherRepository(_env, _catalogStore),
    _buildStudentRepository(_env),
    StaffScopeService(
      buildClassTeacherRepository(_env, _catalogStore),
      buildSubjectTeacherRepository(_env),
    ),
    attendanceRecords: buildAttendanceRecordsRepository(_env),
    assignmentSync: _staffAssignmentSync,
    academicRepoFactory: (schoolId) => buildAcademicStructureRepository(_env, schoolId),
  );
  final SubjectTeacherService _subjectTeacherService;
  final HeadDriverService _headDriverService;
  final SchoolDriverService _schoolDriverService;
  final HeadBoardingService _headBoardingService;
  final BoardingGuardianService _boardingGuardianService;
  final DisciplineOfficerService _disciplineOfficerService;
  final HeadChefService _headChefService;
  final SchoolDoctorService _schoolDoctorService;
  final SchoolNurseService _schoolNurseService;
  final HeadSecurityService _headSecurityService;
  final SecurityGuardService _securityGuardService;
  final SchoolSecretaryService _schoolSecretaryService;
  final PrintingOfficerService _printingOfficerService;
  final HeadmasterService _headmasterService;
  final SchoolDirectorRepository _schoolDirectorRepository;
  late SchoolAnalyticsService _analytics;
  dynamic _feeBillingService;
  PaymentGatewayService? _paymentGateway;
  MessageDeliveryService? _messageDelivery;
  final ExportService _exportService;
  final SchoolConfigRepository _schoolConfigRepository;
  late final SchoolAdminProvisioningService _schoolAdminProvisioning = SchoolAdminProvisioningService(
    users: _userRepository,
    memberships: _membershipRepository,
  );
  late final SchoolUserProvisioningService _schoolUserProvisioning = SchoolUserProvisioningService(
    users: _userRepository,
    memberships: _membershipRepository,
    unitAssignments: _unitAssignmentRepository,
  );
  late final ParentProvisioningService _parentProvisioningService = ParentProvisioningService(
    users: _userRepository,
    provisioning: _schoolUserProvisioning,
    students: _buildStudentRepository(_env),
  );
  late final SchoolUserManagementService _schoolUserManagement = SchoolUserManagementService(
    provisioning: _schoolUserProvisioning,
    users: _userRepository,
    memberships: _membershipRepository,
    hr: buildHrRepository(_env),
    students: _buildStudentRepository(_env),
    finance: _buildFinanceRepository(_env),
    workflowStates: _buildWorkflowStateRepository(_env),
    communications: _communicationCenterRepo,
  );
  late final SchoolSetupService _schoolSetupService = SchoolSetupService(
    _schoolConfigRepository,
    schoolAdminProvisioning: _schoolAdminProvisioning,
  );
  late final SchoolRuntimeService _schoolRuntimeService = SchoolRuntimeService(_schoolConfigRepository);
  late final SchoolContextService _schoolContextService = SchoolContextService(_schoolConfigRepository);
  late final WhiteLabelService _whiteLabelService = WhiteLabelService(_schoolConfigRepository);
  late final SchoolBrandingService _schoolBrandingService = SchoolBrandingService(
    _schoolConfigRepository,
    storage: SchoolBrandingStorage(objectStorage: ObjectStorage.fromEnv(_env)),
  );
  late final OidcSsoService _oidcSsoService = OidcSsoService(_env);
  late final EnterpriseSuiteService _enterpriseSuiteService = EnterpriseSuiteService(
    db: useMysqlRepositories(_env) ? MysqlDatabase.shared(_env) : null,
    exportService: _exportService,
  );
  late final EnterpriseSuiteRoutes _enterpriseSuiteRoutes = EnterpriseSuiteRoutes(
    service: _enterpriseSuiteService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
    realtimeHub: _realtimeHub,
    deviceApiKey: _env['TELEMETRY_DEVICE_API_KEY'],
  );
  late final EnterpriseCompleteService _enterpriseCompleteService = EnterpriseCompleteService(
    db: useMysqlRepositories(_env) ? MysqlDatabase.shared(_env) : null,
    exportService: _exportService,
  );
  late final EnterpriseCompleteRoutes _enterpriseCompleteRoutes = EnterpriseCompleteRoutes(
    service: _enterpriseCompleteService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );
  late final SmsRoutes _smsRoutes = SmsRoutes(
    resolveTenant: _resolveTenant,
    getDelivery: () => _messageDelivery,
    writeJson: _writeJson,
    recordAudit: _recordAuditEvent,
  );
  RealtimeHub? _realtimeHub;
  late final TenantResolutionService _tenantResolutionService =
      TenantResolutionService(_schoolConfigRepository);
  late final SchoolDirectorService _schoolDirectorService = SchoolDirectorService(
    _schoolDirectorRepository,
    exportService: _exportService,
    schoolSetupService: _schoolSetupService,
  );
  late final WorkflowActionService _workflowActionService = WorkflowActionService(
    RbacService(),
    WorkflowTransitionService(
      _buildWorkflowStateRepository(_env),
      runtimeService: _schoolRuntimeService,
    ),
    _buildWorkflowActionRepository(_env),
  );
  final SettingsService _settingsService;
  final NotificationService _notificationService;
  final FinanceService _financeService;
  final FeeAdjustmentsRepository _feeAdjustments;
  final AuditEventRepository _auditEvents;
  final EscalationEventRepository _escalationEventRepository;
  final CatalogStore _catalogStore;
  final ErpModulesService _modulesService;
  final AppLogger _log;
  late final ModuleRoutes _moduleRoutes = ModuleRoutes(
    modules: _modulesService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final ClassTeacherRoutes _classTeacherRoutes = ClassTeacherRoutes(
    service: _classTeacherService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
    env: _env,
    studentService: _studentService,
  );

  late final SubjectTeacherRoutes _subjectTeacherRoutes = SubjectTeacherRoutes(
    service: _subjectTeacherService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final HeadDriverRoutes _headDriverRoutes = HeadDriverRoutes(
    service: _headDriverService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SchoolDriverRoutes _schoolDriverRoutes = SchoolDriverRoutes(
    service: _schoolDriverService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final HeadBoardingRoutes _headBoardingRoutes = HeadBoardingRoutes(
    service: _headBoardingService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final BoardingGuardianRoutes _boardingGuardianRoutes = BoardingGuardianRoutes(
    service: _boardingGuardianService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final DisciplineOfficerRoutes _disciplineOfficerRoutes = DisciplineOfficerRoutes(
    service: _disciplineOfficerService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final HeadChefRoutes _headChefRoutes = HeadChefRoutes(
    service: _headChefService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SchoolDoctorRoutes _schoolDoctorRoutes = SchoolDoctorRoutes(
    service: _schoolDoctorService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SchoolNurseRoutes _schoolNurseRoutes = SchoolNurseRoutes(
    service: _schoolNurseService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final HeadSecurityRoutes _headSecurityRoutes = HeadSecurityRoutes(
    service: _headSecurityService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SecurityGuardRoutes _securityGuardRoutes = SecurityGuardRoutes(
    service: _securityGuardService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SchoolSecretaryRoutes _schoolSecretaryRoutes = SchoolSecretaryRoutes(
    service: _schoolSecretaryService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final PrintingOfficerRoutes _printingOfficerRoutes = PrintingOfficerRoutes(
    service: _printingOfficerService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SystemOwnerRoutes _systemOwnerRoutes = SystemOwnerRoutes(
    setupService: _schoolSetupService,
    runtimeService: _schoolRuntimeService,
    whiteLabelService: _whiteLabelService,
    schoolAdminProvisioning: _schoolAdminProvisioning,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final WhiteLabelRoutes _whiteLabelRoutes = WhiteLabelRoutes(
    whiteLabelService: _whiteLabelService,
    tenantResolution: _tenantResolutionService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SchoolRuntimeRoutes _schoolRuntimeRoutes = SchoolRuntimeRoutes(
    runtimeService: _schoolRuntimeService,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SchoolBrandingRoutes _schoolBrandingRoutes = SchoolBrandingRoutes(
    brandingService: _schoolBrandingService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final SchoolContextRoutes _schoolContextRoutes = SchoolContextRoutes(
    contextService: _schoolContextService,
    runtimeService: _schoolRuntimeService,
    setupService: _schoolSetupService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
    campusRepository: CampusRepository(_env),
  );

  PaymentGatewayRegistry? _paymentRegistry;

  late final SchoolDirectorRoutes _schoolDirectorRoutes = SchoolDirectorRoutes(
    service: _schoolDirectorService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final HeadmasterSupportService _headmasterSupportService =
      HeadmasterSupportService(_userRepository, StaffAcademicUnitService(_unitAssignmentRepository));

  late final HeadmasterRoutes _headmasterRoutes = HeadmasterRoutes(
    service: _headmasterService,
    supportService: _headmasterSupportService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
    auditRecorder: _recordAuditEvent,
  );

  late final AcademicResultsReadService _academicResultsReadService = AcademicResultsReadService(
    (schoolId) => buildAcademicStructureRepository(_env, schoolId),
    students: _studentService,
    brandingService: _schoolBrandingService,
  );

  late final ParentService _parentService = ParentService(
    _studentService,
    _financeService,
    academics: _academicResultsReadService,
    catalog: _catalogStore,
    attendanceRecords: buildAttendanceRecordsRepository(_env),
  );

  late final StudentLeaveService _studentLeaveService = StudentLeaveService(
    buildStudentLeaveRepository(_env),
    _studentService,
    _workflowActionService,
    brandingService: _schoolBrandingService,
  );

  late final StudentLeaveRoutes _studentLeaveRoutes = StudentLeaveRoutes(
    service: _studentLeaveService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final CommunicationCenterRepository _communicationCenterRepo =
      buildCommunicationCenterRepository(_env);

  late final CommunicationCenterService _communicationCenterService = CommunicationCenterService(
    repository: _communicationCenterRepo,
    rbac: _rbac,
    workflowActions: _workflowActionService,
    studentLeave: _studentLeaveService,
    modules: _modulesService,
    parentService: _parentService,
    academicStructure: _academicStructureService,
    audienceResolver: MessageAudienceResolver(
      schoolUsers: _schoolUserManagement,
      students: _buildStudentRepository(_env),
      users: _userRepository,
      hr: buildHrRepository(_env),
    ),
  );

  late final TimetableService _timetableService = TimetableService(
    buildTimetableRepository(_env),
    buildAcademicStructureRepository(_env, Institution.id),
  );

  late final HrService _hrService = HrService(
    buildHrRepository(_env),
    _workflowActionService,
    _rbac,
    finance: _financeService,
    qualifications: buildTeacherQualificationRepository(_env),
    brandingService: _schoolBrandingService,
    onEmployeeSaved: (employee) async {
      await _staffAssignmentSync.syncFromEmployee(employee);
      if (employee.userId == null || employee.userId!.isEmpty) {
        await _communicationCenterRepo.save(
          CommunicationItem(
            id: 'hr-pending-emp-${employee.id}',
            schoolId: employee.schoolId,
            category: 'approval',
            sourceModule: 'HR',
            title: 'Pending Account Request: ${employee.fullName}',
            body: 'HR added ${employee.fullName} (${employee.roleId}). Open Staff Accounts → Pending HR Profiles to create their account.',
            priority: 'HIGH',
            actionRoute: '/school-admin/staff-accounts/assign-profiles',
            actionType: 'ASSIGN_LOGIN',
            resourceId: employee.id,
            resourceType: 'hr_employee',
            targetRoles: const ['administration'],
            metadata: {
              'employeeId': employee.id,
              'email': employee.email,
              'roleId': employee.roleId,
            },
          ),
        );
      }
    },
  );

  late final HrStaffBatchService _hrStaffBatchService = HrStaffBatchService(
    _hrService,
    schoolConfig: _schoolConfigRepository,
  );

  late final HrRoutes _hrRoutes = HrRoutes(
    service: _hrService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
    writeBytes: _writeBytes,
    staffBatch: _hrStaffBatchService,
    syncEmployeeRecords: _schoolUserManagement.syncMissingEmployeeRecords,
  );

  late final SchoolUserRoutes _schoolUserRoutes = SchoolUserRoutes(
    service: _schoolUserManagement,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final AutomationService _automationService = AutomationService(
    buildAutomationRepository(_env),
    buildCommunicationCenterRepository(_env),
    _workflowActionService,
    _rbac,
  );

  late final AutomationRoutes _automationRoutes = AutomationRoutes(
    service: _automationService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final TimetableRoutes _timetableRoutes = TimetableRoutes(
    service: _timetableService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final CommunicationCenterRoutes _communicationCenterRoutes = CommunicationCenterRoutes(
    service: _communicationCenterService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final ParentRoutes _parentRoutes = ParentRoutes(
    service: _parentService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
  );

  late final AcademicStructureRoutes _academicStructureRoutes = AcademicStructureRoutes(
    env: _env,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
    auditRecorder: _recordAuditEvent,
    studentService: _studentService,
    academicResultsRead: _academicResultsReadService,
    catalogStore: _catalogStore,
    exportService: _exportService,
    brandingService: _schoolBrandingService,
  );

  late final AcademicsRoutes _academicsRoutes = AcademicsRoutes(
    modules: _modulesService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
    auditRecorder: _recordAuditEvent,
    attendanceRecords: buildAttendanceRecordsRepository(_env),
    academicRepoFactory: (schoolId) => buildAcademicStructureRepository(_env, schoolId),
    timetableService: _timetableService,
  );

  late final CatalogCrudRoutes _catalogCrudRoutes = CatalogCrudRoutes(
    modules: _modulesService,
    rbac: _rbac,
    resolveTenant: _resolveTenant,
    writeJson: _writeJson,
    auditRecorder: _recordAuditEvent,
  );

  factory SchoolErpServer.fromEnv(DotEnv env) {
    SecurityConfig.validateStartup(env);
    final catalogStore = buildCatalogStore(env);
    return SchoolErpServer(
      host: env['SERVER_HOST'] ?? '0.0.0.0',
      port: int.tryParse(env['SERVER_PORT'] ?? '8080') ?? 8080,
      catalogStore: catalogStore,
      env: env,
    );
  }

  Future<void> start() async {
    PasswordHasher.allowLegacyFormats = SecurityConfig.allowLegacyPasswordFormats(_env);
    _seedInMemoryDevUsers();
    await seedSchoolConfigsIfEmpty(_schoolConfigRepository);
    try {
      await _schoolBrandingService.repairStoredLogos();
    } catch (e) {
      stderr.writeln('School branding logo repair skipped: $e');
    }
    _analytics = SchoolAnalyticsService(
      students: _buildStudentRepository(_env),
      finance: _buildFinanceRepository(_env),
      hr: _hrService,
      studentLeave: buildStudentLeaveRepository(_env),
      workflowStates: _buildWorkflowStateRepository(_env),
      env: _env,
      academics: _academicStructureService,
      catalog: _modulesService.catalog,
      communication: _communicationCenterService,
      trends: SecurityConfig.useMysql(_env) ? AnalyticsTrendsRepository(_env) : null,
    );
    _headmasterService.bindAnalytics(_analytics);
    _headmasterService.bindStaffScope(
      staffUnits: StaffAcademicUnitService(_unitAssignmentRepository),
      users: _userRepository,
    );
    _headmasterService.bindAcademics(_academicStructureService);
    _studentService.bindParentProvisioning(_parentProvisioningService);
    _studentService.bindBrandingService(_schoolBrandingService);
    _studentService.bindSchoolConfig(_schoolConfigRepository);
    _studentService.bindObjectStorage(ObjectStorageService(_env));
    _enterpriseSuiteService.bindFiscalPeriodGuard(_enterpriseCompleteService.assertDateInOpenPeriod);
    _enterpriseSuiteService.bindBudgetProvider(_enterpriseCompleteService.listBudgets);
    _enterpriseCompleteService.bindPoCreator(_enterpriseSuiteService.createPurchaseOrder);
    _financeService.bindFiscalPeriodGuard(_enterpriseCompleteService.assertDateInOpenPeriod);
    _financeService.bindBrandingService(_schoolBrandingService);
    final _unusedPiiReady = PiiCipher(secret: _env['PII_ENCRYPTION_KEY'] ?? _env['JWT_SECRET']).isEnabled;
    if (_unusedPiiReady) {
      _log.info('pii_cipher_configured');
    }
    _headBoardingService.bindDisciplineOfficer(_disciplineOfficerService);
    _boardingGuardianService.bindDisciplineOfficer(_disciplineOfficerService);
    _classTeacherService.bindDisciplineOfficer(_disciplineOfficerService);
    _subjectTeacherService.bindDisciplineOfficer(_disciplineOfficerService);
    _disciplineOfficerService.bindStudents(_buildStudentRepository(_env));
    _schoolDriverService.bindLeaveRepository(_studentLeaveService.leaveRepo, students: _studentService);
    _headDriverService.bindLeaveRepository(_studentLeaveService.leaveRepo, students: _studentService);
    _academicStructureService.bindBranding(_schoolBrandingService, schoolId: 'sch-1');
    _headmasterService.bindBranding(_schoolBrandingService);
    _schoolDirectorService.bindBranding(_schoolBrandingService);
    _headmasterService.bindStudents(_studentService);
    _systemOwnerRoutes.bindAnalytics(_analytics);
    _schoolDirectorService.bindAnalytics(_analytics);
    if ((_env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      final mysql = MysqlDatabase.shared(_env);
      if ((_env['AUTO_RUN_MIGRATIONS'] ?? 'true').toLowerCase() != 'false') {
        try {
          final applied = await SqlMigrationRunner(mysql).runPending();
          if (applied.isNotEmpty) {
            _log.info('sql_migrations_applied', fields: {'count': applied.length, 'files': applied});
          }
        } catch (e) {
          _log.error('sql_migrations_failed', err: '$e');
          rethrow;
        }
      }
      await mysql.warmUp(6);
      _feeBillingService = FeeBillingService(mysql, _buildStudentRepository(_env), _feeAdjustments);
      _paymentGateway = PaymentGatewayService(_env, mysql, _buildFinanceRepository(_env));
      _paymentRegistry = PaymentGatewayRegistry({
        'MPESA': MpesaPaymentGateway(_paymentGateway!),
      });
      _messageDelivery = MessageDeliveryService(_env, db: mysql);
    } else {
      _feeBillingService = InMemoryFeeBillingService(_buildStudentRepository(_env), _buildFinanceRepository(_env), _feeAdjustments);
      _messageDelivery = MessageDeliveryService(_env);
    }
    _financeService.bindMessageDelivery(_messageDelivery);
    _parentProvisioningService.bindMessageDelivery(_messageDelivery);
    _studentBatchService.bindUserProvisioning(_schoolUserProvisioning, users: _userRepository);
    _studentBatchService.bindFeeBilling(_feeBillingService);
    _studentBatchService.bindTemplateDataSources(
      headDriver: _headDriverService,
      headBoarding: _headBoardingService,
      hr: _hrService,
      catalog: _modulesService.catalog,
      schoolConfig: _schoolConfigRepository,
    );
    _schoolAdminProvisioning.bindMessageDelivery(_messageDelivery);
    _schoolUserProvisioning.bindMessageDelivery(_messageDelivery);
    _automationService.bindMessageDelivery(_messageDelivery);
    _headmasterService.bindMessageDelivery(_messageDelivery);
    _headmasterService.bindDiscipline(_disciplineOfficerService);
    _disciplineOfficerService.bindMessageDelivery(_messageDelivery);
    _automationService.registerEventBus();
    CatalogDemoFallback.enabled =
        !SecurityConfig.isStrict(_env) && (_env['TEST_FIXTURES'] ?? 'false').toLowerCase() == 'true';
    await _seedTestFixturesIfEnabled();
    final redis = await RedisService.tryConnect(_env);
    configureRateLimiters(redis: redis, env: _env);
    _realtimeHub = RealtimeHub(redis: redis);
    await _realtimeHub!.startRedisBridge();
    _startTimeoutScheduler();
    await ProductionBootstrapService(
      env: _env,
      finance: _buildFinanceRepository(_env),
      unitAssignments: _unitAssignmentRepository,
    ).run();
    final server = await HttpServer.bind(host, port);
    _httpServer = server;
    _boundPort = server.port;
    unawaited(
      server.forEach((request) async {
        final sw = Stopwatch()..start();
        final requestId = request.headers.value('x-request-id') ?? RequestContext.newId();
        final correlationId = request.headers.value('x-correlation-id') ?? requestId;
        request.response.headers.set('x-request-id', requestId);
        request.response.headers.set('x-correlation-id', correlationId);
        SecurityHeaders.apply(request.response);
        CorsSupport.apply(
          request,
          request.response,
          allowedOrigins: SecurityConfig.corsAllowedOrigins(_env),
        );
        if (CorsSupport.isPreflight(request)) {
          request.response.statusCode = HttpStatus.noContent;
          await request.response.close();
          return;
        }

        final path = request.uri.path;
        final method = request.method.toUpperCase();
        final isSse = path == '/api/v1/communication-center/events';
        final isWs = path == '/api/v1/ws' || path == '/api/v1/notifications/ws';
        final isMetrics = path == '/metrics';
        final isApiDocs = path.startsWith('/api/docs') || path == '/api/openapi.yaml';
        if (!isSse && !isWs && !isMetrics && !isApiDocs) {
          request.response.headers.contentType = ContentType.json;
        }

        if (path.startsWith('/api/') &&
            path != '/api/v1/auth/login' &&
            path != '/api/v1/auth/refresh' &&
            !await apiRateLimiter.allow(request, bucket: 'api')) {
          _writeJson(request.response, HttpStatus.tooManyRequests, {'error': 'Rate limit exceeded'});
          return;
        }

        try {
          await TenantSchoolScope.runScoped(() => _handleRequest(request, path, method));
        } on TenantAccessDenied catch (e) {
          _writeJson(request.response, HttpStatus.forbidden, {'error': 'Forbidden', 'message': e.message});
        } catch (e, st) {
          _log.error('request_unhandled', fields: {'path': path, 'method': method}, err: '$e\n$st');
          try {
            _writeJson(request.response, HttpStatus.internalServerError, {'error': 'Internal server error'});
          } catch (_) {}
        } finally {
          PrometheusMetrics.instance.recordRequest(
            path: path,
            statusCode: request.response.statusCode,
            durationMs: sw.elapsedMilliseconds,
          );
          _log.info('http_request', fields: {
            'requestId': requestId,
            'correlationId': correlationId,
            'method': method,
            'path': path,
            'statusCode': request.response.statusCode,
            'durationMs': sw.elapsedMilliseconds,
          });
        }
      }),
    );
  }

  Future<void> _handleRequest(HttpRequest request, String path, String method) async {

        if (path == '/metrics' && method == 'GET') {
          _writeText(
            request.response,
            HttpStatus.ok,
            PrometheusMetrics.instance.exposition(),
            contentType: 'text/plain; version=0.0.4; charset=utf-8',
          );
          return;
        }

        if (path == '/api/openapi.yaml' && method == 'GET') {
          final spec = File('openapi/openapi.yaml');
          if (!spec.existsSync()) {
            _writeJson(request.response, HttpStatus.notFound, {'error': 'OpenAPI spec not found'});
            return;
          }
          _writeText(
            request.response,
            HttpStatus.ok,
            spec.readAsStringSync(),
            contentType: 'application/yaml; charset=utf-8',
          );
          return;
        }

        if (path == '/api/docs' && method == 'GET') {
          _writeText(
            request.response,
            HttpStatus.ok,
            '''
<!DOCTYPE html>
<html><head><title>Kimara Islamic Centre ERP API</title>
<link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5/swagger-ui.css"/></head>
<body><div id="swagger-ui"></div>
<script src="https://unpkg.com/swagger-ui-dist@5/swagger-ui-bundle.js"></script>
<script>SwaggerUIBundle({url:'/api/openapi.yaml',dom_id:'#swagger-ui'});</script>
</body></html>''',
            contentType: 'text/html; charset=utf-8',
          );
          return;
        }

        if (path == '/health/live') {
          _writeJson(request.response, HttpStatus.ok, {
            'status': 'alive',
            'service': 'school_erp_server',
            'timestamp': DateTime.now().toUtc().toIso8601String(),
          });
          return;
        }

        if (path == '/health/ready' || path == '/health') {
          final useMysql = SecurityConfig.useMysql(_env);
          final checks = <String, dynamic>{
            'persistence': useMysql ? 'mysql' : 'memory',
            'workflow': 'ok',
            'rateLimit': RedisService.isConfigured ? 'redis' : 'memory',
          };
          if (RedisService.isConfigured) {
            final redisOk = await RedisService.shared!.ping();
            checks['redis'] = redisOk ? 'ok' : 'degraded';
          } else if ((_env['REDIS_HOST'] ?? '').trim().isNotEmpty) {
            checks['redis'] = 'unavailable';
          }
          if (useMysql) {
            try {
              final conn = await MysqlDatabase.shared(_env).connection();
              await conn.execute('SELECT 1');
              checks['mysql'] = 'ok';
            } catch (e) {
              checks['mysql'] = 'error';
              _writeJson(request.response, HttpStatus.serviceUnavailable, {
                'status': 'degraded',
                'service': 'school_erp_server',
                'checks': checks,
                'timestamp': DateTime.now().toUtc().toIso8601String(),
              });
              return;
            }
          }
          _writeJson(request.response, HttpStatus.ok, {
            'status': 'ok',
            'service': 'school_erp_server',
            'checks': checks,
            'timestamp': DateTime.now().toUtc().toIso8601String(),
          });
          return;
        }

        if (path == '/api/v1/auth/sso/config' && method == 'GET') {
          _writeJson(
            request.response,
            HttpStatus.ok,
            _oidcSsoService.publicConfig(
              state: request.uri.queryParameters['state'],
              redirectUri: request.uri.queryParameters['redirectUri'],
            ),
          );
          return;
        }

        if (path == '/api/v1/auth/sso/callback' && method == 'POST') {
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final code = (data['code'] as String?)?.trim() ?? '';
          if (code.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'code is required'});
            return;
          }
          final exchange = await _oidcSsoService.exchangeCode(
            code: code,
            redirectUri: data['redirectUri'] as String?,
          );
          if (exchange.email == null) {
            _writeJson(
              request.response,
              HttpStatus.unauthorized,
              {'error': exchange.error ?? 'SSO authentication failed'},
            );
            return;
          }
          final ipAddress = request.connectionInfo?.remoteAddress.address ?? 'unknown';
          final result = await _authEndpoint.loginWithSsoEmail(
            email: exchange.email!,
            ipAddress: ipAddress,
          );
          if (result.containsKey('error')) {
            _writeJson(request.response, HttpStatus.unauthorized, result);
            return;
          }
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }

        if (path == '/api/v1/auth/login' && method == 'POST') {
          final testFixtures = (_env['TEST_FIXTURES'] ?? 'false').toLowerCase() == 'true';
          if (!testFixtures && !await authRateLimiter.allow(request, bucket: 'auth-login')) {
            _writeJson(request.response, HttpStatus.tooManyRequests, {'error': 'Too many login attempts'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final email = (data['email'] as String?)?.trim();
          final password = data['password'] as String? ?? '';
          final mfaCode = data['mfaCode'] as String?;
          final userId = data['userId'] as String?;
          final allowUserIdLogin = SecurityConfig.allowUserIdLogin(_env);
          final Map<String, dynamic> result;
          if (email != null && email.isNotEmpty) {
            final remoteIp = request.connectionInfo?.remoteAddress.address ?? 'unknown';
            result = await _authEndpoint.loginWithEmail(
              email: email,
              password: password,
              lockKey: '${email.toLowerCase()}|$remoteIp',
              mfaCode: mfaCode,
            );
          } else if (userId != null && userId.isNotEmpty) {
            if (!allowUserIdLogin) {
              result = {'error': 'Email and password are required'};
            } else {
              result = await _authEndpoint.loginWithUserId(userId: userId);
            }
          } else {
            result = {'error': 'Email and password are required'};
          }
          if (result['mfaRequired'] == true) {
            _writeJson(request.response, HttpStatus.ok, result);
            return;
          }
          if (result.containsKey('error')) {
            final isLocked = result['error'].toString().contains('locked');
            await _recordAuditEvent(
              actorUserId: (userId ?? email ?? 'anonymous').toString(),
              actorRole: 'unknown',
              action: isLocked ? 'AUTH_ACCOUNT_LOCKED' : 'AUTH_LOGIN_FAILED',
              resourceType: 'auth',
              metadata: {
                'path': path,
                'email': email,
                'reason': result['error'],
                if (result['retryAfterSeconds'] != null)
                  'retryAfterSeconds': result['retryAfterSeconds'],
              },
            );
            _writeJson(request.response, HttpStatus.unauthorized, result);
            return;
          }
          await _recordAuditEvent(
            actorUserId: (result['user'] as Map?)?['id']?.toString() ?? (userId ?? email ?? 'unknown').toString(),
            actorRole: 'authenticated',
            action: 'AUTH_LOGIN_SUCCESS',
            resourceType: 'auth',
            metadata: {'path': path, 'email': email},
          );
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }
        if (path == '/api/v1/auth/refresh' && method == 'POST') {
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final refreshToken = (data['refreshToken'] as String?) ?? '';
          final ip = request.connectionInfo?.remoteAddress.address;
          final tokens = await _authEndpoint.refresh(refreshToken: refreshToken, ipAddress: ip);
          if (tokens.containsKey('error')) {
            _writeJson(request.response, HttpStatus.unauthorized, tokens);
            return;
          }
          _writeJson(request.response, HttpStatus.ok, tokens);
          return;
        }
        if (path == '/api/v1/auth/switch-academic-unit' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final targetUnit = (data['academicUnit'] as String?)?.trim() ?? '';
          if (targetUnit.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'academicUnit is required (LOWER or SECONDARY)'});
            return;
          }
          final result = await _authEndpoint.switchAcademicUnit(
            user: tenant.user,
            currentClaims: tenant.claims,
            targetUnit: targetUnit,
            ipAddress: tenant.clientIp,
          );
          final status = result.containsKey('error') ? HttpStatus.forbidden : HttpStatus.ok;
          _writeJson(request.response, status, result);
          return;
        }
        if (path == '/api/v1/auth/switch-school' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final targetSchoolId = (data['schoolId'] as String?)?.trim() ?? '';
          if (targetSchoolId.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'schoolId is required'});
            return;
          }
          final result = await _authEndpoint.switchSchool(
            user: tenant.user,
            currentClaims: tenant.claims,
            targetSchoolId: targetSchoolId,
            ipAddress: tenant.clientIp,
          );
          final status = result.containsKey('error') ? HttpStatus.forbidden : HttpStatus.ok;
          _writeJson(request.response, status, result);
          return;
        }
        if (path == '/api/v1/auth/switch-role' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final targetRole = (data['role'] as String?)?.trim() ?? '';
          if (targetRole.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'role is required'});
            return;
          }
          final result = await _authEndpoint.switchRole(
            user: tenant.user,
            currentClaims: tenant.claims,
            targetRole: targetRole,
            ipAddress: tenant.clientIp,
          );
          final status = result.containsKey('error') ? HttpStatus.forbidden : HttpStatus.ok;
          _writeJson(request.response, status, result);
          return;
        }
        if (path == '/api/v1/auth/logout' && method == 'POST') {
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final refreshToken = (data['refreshToken'] as String?) ?? '';
          final result = await _authEndpoint.logout(refreshToken: refreshToken);
          await _recordAuditEvent(
            actorUserId: 'unknown',
            actorRole: 'authenticated',
            action: 'AUTH_LOGOUT',
            resourceType: 'auth',
            metadata: {'path': path},
          );
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }

        if (path == '/api/v1/auth/password-policy' && method == 'GET') {
          _writeJson(request.response, HttpStatus.ok, _authEndpoint.passwordPolicy());
          return;
        }

        if (path == '/api/v1/search' && method == 'GET') {
          final q = (request.uri.queryParameters['q'] ?? '').trim().toLowerCase();
          final items = <Map<String, dynamic>>[];
          if (q.isNotEmpty) {
            final tenant = await _resolveTenant(request);
            final hrOnly = tenant?.activeRole == ErpRole.hrStaff;
            for (final page in _searchablePages) {
              final route = page['route'] ?? '';
              if (hrOnly && !route.startsWith('/hr') && route != '/communication-center') {
                continue;
              }
              final haystack = '${page['title']} ${page['category']} ${page['keywords']}'.toLowerCase();
              if (haystack.contains(q)) {
                items.add({
                  'type': 'page',
                  'title': page['title'],
                  'subtitle': page['category'],
                  'route': page['route'],
                });
              }
            }
            if (tenant != null && !hrOnly) {
              final students = await _studentService.searchStudents(
                schoolId: tenant.activeSchoolId,
                query: q,
                limit: 20,
              );
              for (final s in students) {
                items.add({
                  'type': 'student',
                  'title': s.fullName,
                  'subtitle': '${s.className} · ${s.admissionNo}',
                  'route': '/students/${s.id}',
                });
              }
            }
            if (tenant != null && _rbac.canAccessSchoolDirector(tenant.activeRole)) {
              final schoolId = tenant.activeSchoolId;
              final executive = await _schoolDirectorService.searchExecutiveContent(q, schoolId: schoolId);
              items.addAll(executive);
            }
          }
          _writeJson(request.response, HttpStatus.ok, {'items': items.take(20).toList()});
          return;
        }

        if (path == '/api/v1/auth/change-password' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final user = await _userRepository.findById(tenant.userId);
          if (user == null) {
            _writeJson(request.response, HttpStatus.notFound, {'error': 'User not found'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final result = await _authEndpoint.changePassword(
            user: user,
            currentPassword: data['currentPassword'] as String? ?? '',
            newPassword: data['newPassword'] as String? ?? '',
          );
          final status = result.containsKey('error') ? HttpStatus.badRequest : HttpStatus.ok;
          _writeJson(request.response, status, result);
          return;
        }

        if (path == '/api/v1/auth/mfa/status' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _authEndpoint.mfa.status(tenant.userId));
          return;
        }

        if (path == '/api/v1/auth/mfa/enroll' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final result = await _authEndpoint.mfa.beginEnrollment(
            userId: tenant.userId,
            method: data['method'] as String? ?? 'totp',
          );
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }

        if (path == '/api/v1/auth/mfa/verify' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final result = await _authEndpoint.mfa.verify(
            userId: tenant.userId,
            code: data['code'] as String? ?? '',
          );
          final status = result.containsKey('error') ? HttpStatus.badRequest : HttpStatus.ok;
          _writeJson(request.response, status, result);
          return;
        }

        if (path == '/api/v1/students' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
          if (!_rbac.canViewStudents(role)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final pagination = PaginationParams.fromUri(request.uri);
          var all = role == ErpRole.parent
              ? (await _studentService.listStudentsForParent(tenant.userId))
                  .map((e) => e.toJson())
                  .toList()
              : await _studentService.listStudentSummaries(schoolId: tenant.activeSchoolId);
          all = filterStudentSummaryMaps(all, listFilterAcademicUnit(tenant));
          final slice = all.skip(pagination.offset).take(pagination.limit).toList();
          _writeJson(
            request.response,
            HttpStatus.ok,
            {
              'items': slice,
              ...pagination.meta(all.length),
            },
          );
          return;
        }

        if (path == '/api/v1/students' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final outcome = await _studentService.admitStudent(TenantGuard.stampCreate(tenant, data));
            final created = outcome.student;
            await _recordAuditEvent(
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              action: 'STUDENT_ADMISSION_CREATE',
              resourceType: 'student',
              resourceId: created.id,
              afterData: created.toJson(),
              metadata: {
                'path': path,
                if (outcome.parentAccount != null) 'parentAccount': outcome.parentAccount!.toJson(),
              },
            );
            _writeJson(
              request.response,
              HttpStatus.created,
              {
                ...created.toJson(),
                if (outcome.parentAccount != null) 'parentAccount': outcome.parentAccount!.toJson(),
              },
            );
          } catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
          }
          return;
        }

        if (path == '/api/v1/students/batch-register/template' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          try {
            final bytes = await _studentBatchService.generateTemplateBytesForSchool(
              schoolId: tenant.activeSchoolId,
            );
            _writeBytes(
              request.response,
              HttpStatus.ok,
              bytes,
              contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
              filename: StudentBatchService.templateFileName,
            );
          } catch (e) {
            _writeJson(request.response, HttpStatus.internalServerError, {'error': e.toString()});
          }
          return;
        }

        if (path == '/api/v1/students/batch-register' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final fileBase64 = data['fileBase64'] as String? ?? '';
          try {
            final result = await _studentBatchService.registerFromBase64(
              fileBase64,
              schoolId: tenant.activeSchoolId,
              approvedBy: tenant.userId,
            );
            if (result.created > 0) {
              await _recordAuditEvent(
                actorUserId: tenant.userId,
                actorRole: tenant.activeRole.name,
                action: 'STUDENT_BATCH_REGISTER',
                resourceType: 'student',
                resourceId: 'batch',
                afterData: result.toJson(),
                metadata: {'path': path, 'created': result.created, 'failed': result.failed},
              );
            }
            _writeJson(request.response, HttpStatus.ok, result.toJson());
          } catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
          }
          return;
        }

        if (path == '/api/v1/students/pending-assignments' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final area = request.uri.queryParameters['area'] ?? '';
          if (area.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'Query parameter area is required'});
            return;
          }
          final allowed = switch (area) {
            'academic' => _rbac.canAssignAcademicStudents(tenant.activeRole),
            'transport' => _rbac.canAssignTransportStudents(tenant.activeRole),
            'boarding' => _rbac.canAssignBoardingStudents(tenant.activeRole),
            'boarding-dormitory' => _rbac.canAssignBoardingDormitoryStudents(tenant.activeRole),
            'boarding-bed' => _rbac.canAssignBoardingBedStudents(tenant.activeRole),
            'finance' => _rbac.canAssignFinanceStudents(tenant.activeRole),
            _ => false,
          };
          if (!allowed) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          try {
            final items = await _studentService.listPendingAssignments(
              area,
              schoolId: tenant.activeSchoolId,
            );
            _writeJson(
              request.response,
              HttpStatus.ok,
              {'items': items.map((e) => e.toJson()).toList()},
            );
          } catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
          }
          return;
        }

        final studentAssignMatch =
            RegExp(r'^/api/v1/students/([^/]+)/assignments/(academic|transport|boarding|boarding-dormitory|boarding-bed|finance)$')
                .firstMatch(path);
        if (studentAssignMatch != null && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final studentId = studentAssignMatch.group(1)!;
          final area = studentAssignMatch.group(2)!;
          final allowed = switch (area) {
            'academic' => _rbac.canAssignAcademicStudents(tenant.activeRole),
            'transport' => _rbac.canAssignTransportStudents(tenant.activeRole),
            'boarding' => _rbac.canAssignBoardingStudents(tenant.activeRole),
            'boarding-dormitory' => _rbac.canAssignBoardingDormitoryStudents(tenant.activeRole),
            'boarding-bed' => _rbac.canAssignBoardingBedStudents(tenant.activeRole),
            'finance' => _rbac.canAssignFinanceStudents(tenant.activeRole),
            _ => false,
          };
          if (!allowed) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final updated = switch (area) {
              'academic' => await _studentService.assignAcademic(
                  studentId: studentId,
                  className: (data['className'] as String?) ?? '',
                  streamName: (data['streamName'] as String?) ?? '',
                  approvedBy: tenant.userId,
                ),
              'transport' => await _studentService.assignTransport(
                  studentId: studentId,
                  route: (data['route'] as String?) ?? '',
                  vehicle: (data['vehicle'] as String?) ?? '',
                  driver: (data['driver'] as String?) ?? '',
                  pickupPoint: data['pickupPoint'] as String?,
                  approvedBy: tenant.userId,
                ),
              'boarding' => await _studentService.assignBoarding(
                  studentId: studentId,
                  dormitory: (data['dormitory'] as String?) ?? '',
                  room: (data['room'] as String?) ?? '',
                  bed: (data['bed'] as String?) ?? '',
                  approvedBy: tenant.userId,
                ),
              'boarding-dormitory' => await _studentService.assignBoardingDormitory(
                  studentId: studentId,
                  dormitory: (data['dormitory'] as String?) ?? '',
                  approvedBy: tenant.userId,
                ),
              'boarding-bed' => await _studentService.assignBoardingBed(
                  studentId: studentId,
                  room: (data['room'] as String?) ?? '',
                  bed: (data['bed'] as String?) ?? '',
                  approvedBy: tenant.userId,
                ),
              'finance' => await _studentService.assignFinance(
                  studentId: studentId,
                  feeCharges: (data['feeCharges'] as List<dynamic>? ?? [])
                      .map((e) => Map<String, dynamic>.from(e as Map))
                      .toList(),
                  approvedBy: tenant.userId,
                  bankControlNumber: (data['bankControlNumber'] ?? data['controlNumber'])?.toString(),
                ),
              _ => throw ArgumentError('Invalid area'),
            };
            if (area == 'finance') {
              final billing = _feeBillingService;
              if (billing is FeeBillingService) {
                await billing.createInvoicesForStudentCharges(
                  studentId: studentId,
                  feeCharges: updated.assignedFeeCharges,
                );
              } else if (billing is InMemoryFeeBillingService) {
                await billing.createInvoicesForStudentCharges(
                  studentId: studentId,
                  feeCharges: updated.assignedFeeCharges,
                );
              }
            }
            await _recordAuditEvent(
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              action: 'STUDENT_ASSIGN_${area.toUpperCase()}',
              resourceType: 'student',
              resourceId: studentId,
              afterData: updated.toJson(),
              metadata: {'path': path},
            );
            _writeJson(request.response, HttpStatus.ok, updated.toJson());
          } catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
          }
          return;
        }

        if (path == '/api/v1/students/bulk-assign/academic' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAssignAcademicStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final assignments = (data['assignments'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          try {
            final updated = await _studentService.bulkAssignAcademic(
              assignments: assignments,
              approvedBy: tenant.userId,
            );
            _writeJson(request.response, HttpStatus.ok, {'items': updated.map((e) => e.toJson()).toList()});
          } catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
          }
          return;
        }

        final studentTransferMatch = RegExp(r'^/api/v1/students/([^/]+)/transfer$').firstMatch(path);
        if (studentTransferMatch != null && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAssignAcademicStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final studentId = studentTransferMatch.group(1)!;
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final updated = await _studentService.transferStudent(
              studentId: studentId,
              className: data['className'] as String? ?? '',
              streamName: data['streamName'] as String? ?? '',
              transferredBy: tenant.userId,
            );
            _writeJson(request.response, HttpStatus.ok, updated.toJson());
          } catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
          }
          return;
        }

        final studentDocDetail = RegExp(r'^/api/v1/students/documents/([^/]+)$').firstMatch(path);
        if (studentDocDetail != null && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final doc = await _studentService.getDocument(studentDocDetail.group(1)!);
          if (doc == null) {
            _writeJson(request.response, HttpStatus.notFound, {'error': 'Document not found'});
            return;
          }
          final student = await _studentService.getStudentInSchool(
            doc.studentId,
            schoolId: tenant.activeSchoolId,
          );
          if (student == null) {
            _writeJson(request.response, HttpStatus.notFound, {'error': 'Student not found'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, doc.toJson());
          return;
        }

        if (path == '/api/v1/students/documents' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          try {
            final body = await utf8.decoder.bind(request).join();
            final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
            data['schoolId'] = tenant.activeSchoolId;
            final saved = await _studentService.uploadDocument(data);
            _writeJson(request.response, HttpStatus.created, saved);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          } catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
          }
          return;
        }

        final admissionConfirmMatch = RegExp(r'^/api/v1/students/([^/]+)/admission-confirmation$').firstMatch(path);
        if (admissionConfirmMatch != null && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final studentId = admissionConfirmMatch.group(1)!;
          try {
            _writeJson(
              request.response,
              HttpStatus.ok,
              await _studentService.exportAdmissionConfirmation(studentId),
            );
          } catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
          }
          return;
        }

        final studentDetailMatch = RegExp(r'^/api/v1/students/([^/]+)$').firstMatch(path);
        if (studentDetailMatch != null && (method == 'GET' || method == 'PATCH')) {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final studentId = studentDetailMatch.group(1)!;
          if (method == 'PATCH') {
            if (!_rbac.canManageStudents(tenant.activeRole)) {
              _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
              return;
            }
            final body = await utf8.decoder.bind(request).join();
            final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
            try {
              final updated = await _studentService.updateStudent(studentId, data);
              await _recordAuditEvent(
                actorUserId: tenant.userId,
                actorRole: tenant.activeRole.name,
                action: 'STUDENT_UPDATE',
                resourceType: 'student',
                resourceId: studentId,
                afterData: updated.toJson(),
                metadata: {'path': path},
              );
              _writeJson(
                request.response,
                HttpStatus.ok,
                await _studentService.studentDetailJson(updated),
              );
            } catch (e) {
              _writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
            }
            return;
          }
          if (!_rbac.canViewStudents(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final detail = await _studentService.getStudentInSchool(
            studentId,
            schoolId: tenant.activeSchoolId,
          );
          if (detail == null) {
            _writeJson(request.response, HttpStatus.notFound, {'error': 'Student not found'});
            return;
          }
          if (tenant.activeRole == ErpRole.parent) {
            final linked = await _studentService.listStudentsForParent(tenant.userId);
            if (!linked.any((s) => s.id == studentId)) {
              _writeJson(request.response, HttpStatus.forbidden, {'error': 'Not linked to student'});
              return;
            }
          }
          _writeJson(
            request.response,
            HttpStatus.ok,
            await _studentService.studentDetailJson(detail),
          );
          return;
        }


        if (path == '/api/v1/dashboard/class-teacher' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessClassTeacher(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Class teacher role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _classTeacherService.dashboardOverview(tenant));
          return;
        }

        if (path == '/api/v1/dashboard/subject-teacher' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessSubjectTeacher(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Subject teacher role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _subjectTeacherService.dashboardOverview(tenant));
          return;
        }

        if (path == '/api/v1/dashboard/accounts' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessFinance(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Accounts role required'});
            return;
          }
          final admin = await _analytics.adminOverview(tenant.activeSchoolId);
          final financeOps = await _analytics.accountsOperationsCenter(tenant.activeSchoolId);
          final pendingFinance = await _studentService.listPendingAssignments(
            'finance',
            schoolId: tenant.activeSchoolId,
          );
          _writeJson(request.response, HttpStatus.ok, {
            'financeSummary': {
              'feeBalanceTzs': admin['feeBalanceTzs'],
              'feeDefaulters': admin['feeDefaulters'],
              'totalStudents': admin['totalStudents'],
              'collectedTzs': financeOps['revenue']?['collectedTzs'],
              'outstandingTzs': financeOps['revenue']?['outstandingTzs'],
            },
            'pendingApprovals': {'pendingAdmissions': pendingFinance.length},
            'commandCenter': financeOps,
          });
          return;
        }

        if (path == '/api/v1/dashboard/head-driver' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessHeadDriver(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Head driver role required'});
            return;
          }
          final overview = await _headDriverService.dashboardOverview();
          final pendingTransport = await _studentService.listPendingAssignments(
            'transport',
            schoolId: tenant.activeSchoolId,
          );
          overview['pendingApprovals'] = {
            'pendingAdmissions': pendingTransport.length,
          };
          _writeJson(request.response, HttpStatus.ok, overview);
          return;
        }

        if (path == '/api/v1/dashboard/driver' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessDriver(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Driver role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _schoolDriverService.dashboardOverview(tenant.userId));
          return;
        }

        if (path == '/api/v1/dashboard/head-boarding' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessHeadBoarding(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Head boarding role required'});
            return;
          }
          final overview = await _headBoardingService.dashboardOverview();
          final pendingBoarding = await _studentService.listPendingAssignments(
            'boarding-dormitory',
            schoolId: tenant.activeSchoolId,
          );
          overview['pendingApprovals'] = {
            'pendingAdmissions': pendingBoarding.length,
          };
          overview['commandCenter'] = await _analytics.boardingOperationsCenter(tenant.activeSchoolId);
          _writeJson(request.response, HttpStatus.ok, overview);
          return;
        }

        if (path == '/api/v1/dashboard/boarding-guardian' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessBoardingGuardian(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Matron/patron role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _boardingGuardianService.dashboardOverview(tenant.userId));
          return;
        }

        if (path == '/api/v1/dashboard/discipline-officer' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessDisciplineOfficer(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Discipline officer role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _disciplineOfficerService.dashboardOverview());
          return;
        }

        if (path == '/api/v1/discipline/staff-reports/students' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canReportStudentToDiscipline(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Staff role required'});
            return;
          }
          final q = request.uri.queryParameters['q'] ?? '';
          final items = await _disciplineOfficerService.searchStudentsForReport(
            tenant.activeSchoolId,
            query: q,
          );
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }

        if (path == '/api/v1/discipline/staff-reports' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canReportStudentToDiscipline(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Staff role required'});
            return;
          }
          final items = await _disciplineOfficerService.listCasesByReporter(tenant.userId);
          _writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
          return;
        }

        if (path == '/api/v1/discipline/staff-reports' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canReportStudentToDiscipline(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Staff role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : Map<String, dynamic>.from(jsonDecode(body) as Map);
          final reporter = await _userRepository.findById(tenant.userId);
          try {
            final created = await _disciplineOfficerService.submitStaffReport(
              schoolId: tenant.activeSchoolId,
              reporterUserId: tenant.userId,
              reporterName: reporter?.fullName ?? '',
              reporterRole: tenant.activeRole.name,
              body: data,
            );
            await _recordAuditEvent(
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              action: 'DISCIPLINE_STAFF_REPORT',
              resourceType: 'discipline_case',
              resourceId: created.id,
              afterData: created.toJson(),
            );
            _writeJson(request.response, HttpStatus.created, created.toJson());
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }

        if (path == '/api/v1/dashboard/head-chef' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessHeadChef(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Head chef role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _headChefService.dashboardOverview());
          return;
        }

        if (path == '/api/v1/dashboard/school-doctor' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessSchoolDoctor(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'School doctor role required'});
            return;
          }
          final doctorOverview = await _schoolDoctorService.dashboardOverview();
          doctorOverview['commandCenter'] = await _analytics.healthOperationsCenter(tenant.activeSchoolId);
          _writeJson(request.response, HttpStatus.ok, doctorOverview);
          return;
        }

        if (path == '/api/v1/dashboard/school-nurse' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessSchoolNurse(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'School nurse role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _schoolNurseService.dashboardOverview());
          return;
        }

        if (path == '/api/v1/dashboard/head-security' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessHeadSecurity(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Head of security role required'});
            return;
          }
          final securityOverview = await _headSecurityService.dashboardOverview();
          securityOverview['commandCenter'] = await _analytics.securityOperationsCenter(tenant.activeSchoolId);
          _writeJson(request.response, HttpStatus.ok, securityOverview);
          return;
        }

        if (path == '/api/v1/dashboard/security-guard' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessSecurityGuard(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Security guard role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _securityGuardService.dashboardOverview(tenant.userId));
          return;
        }

        if (path == '/api/v1/dashboard/school-secretary' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessSchoolSecretary(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'School secretary role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _schoolSecretaryService.dashboardOverview());
          return;
        }

        if (path == '/api/v1/dashboard/printing-officer' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessPrintingOfficer(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Printing officer role required'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, await _printingOfficerService.dashboardOverview());
          return;
        }

        if (path == '/api/v1/dashboard/school-director' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessSchoolDirector(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'School director role required'});
            return;
          }
          final schoolId = tenant.activeSchoolId;
          _writeJson(request.response, HttpStatus.ok, await _schoolDirectorService.dashboardOverview(schoolId: schoolId));
          return;
        }

        if (path == '/api/v1/dashboard/headmaster' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessHeadmaster(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Headmaster role required'});
            return;
          }
          _writeJson(
            request.response,
            HttpStatus.ok,
            await _headmasterService.dashboardOverview(tenant.activeSchoolId),
          );
          return;
        }

        if (path == '/api/v1/dashboard/admin' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (tenant.isPlatformOperator && tenant.activeSchoolId.isEmpty) {
            final schools = await _whiteLabelService.listPlatformSchools();
            _writeJson(request.response, HttpStatus.ok, {
              'platform': true,
              'totalSchools': schools.length,
              'activeSchools': schools.where((s) => s['isActive'] != false).length,
              'totalStudents': 0,
              'totalEmployees': 0,
              'pendingWorkflows': 0,
              'pendingStudentLeaves': 0,
              'attendanceRate': 0.0,
              'feeBalanceTzs': 0,
              'feeDefaulters': 0,
            });
            return;
          }
          _writeJson(
            request.response,
            HttpStatus.ok,
            await _analytics.adminOverview(tenant.activeSchoolId),
          );
          return;
        }

        if (path == '/api/v1/dashboard/academic-master' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageAcademics(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Academic role required'});
            return;
          }
          _writeJson(
            request.response,
            HttpStatus.ok,
            await _analytics.academicMasterOverview(tenant.activeSchoolId),
          );
          return;
        }

        if (path == '/api/v1/workflow/routes' && method == 'GET') {
          final type = request.uri.queryParameters['type'] ?? 'boarding';
          final parsedType = switch (type) {
            'boarding' => WorkflowType.boarding,
            'medical' => WorkflowType.medical,
            _ => WorkflowType.dayScholar,
          };
          _writeJson(
            request.response,
            HttpStatus.ok,
            {'type': type, 'stages': _workflowEndpoint.routeFor(parsedType)},
          );
          return;
        }

        if (path == '/api/v1/notifications/stream' && method == 'GET') {
          _writeJson(request.response, HttpStatus.ok, {
            ..._notificationService.realtimeConfig(),
            'sseEndpoint': '/api/v1/communication-center/events',
            'wsEndpoint': '/api/v1/ws',
            'redisPubSub': RedisService.isConfigured,
            'wsClients': _realtimeHub?.clientCount ?? 0,
            'pushProvider': 'firebase_messaging',
          });
          return;
        }

        if ((path == '/api/v1/ws' || path == '/api/v1/notifications/ws') &&
            WebSocketTransformer.isUpgradeRequest(request)) {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          await _realtimeHub?.attachClient(
            request: request,
            schoolId: tenant.activeSchoolId,
            userId: tenant.userId,
            role: tenant.activeRole.name,
          );
          return;
        }

        if (path == '/api/v1/notifications/devices' && (method == 'POST' || method == 'DELETE')) {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final token = (data['token'] ?? '').toString().trim();
          if (token.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'token is required'});
            return;
          }
          if (method == 'POST') {
            await _messageDelivery?.deviceTokens.register(
              schoolId: tenant.activeSchoolId,
              userId: tenant.userId,
              token: token,
              platform: (data['platform'] ?? 'unknown').toString(),
            );
            _writeJson(request.response, HttpStatus.ok, {'registered': true});
          } else {
            await _messageDelivery?.deviceTokens.unregister(tenant.activeSchoolId, tenant.userId, token);
            _writeJson(request.response, HttpStatus.ok, {'unregistered': true});
          }
          return;
        }

        if (path == '/api/v1/finance/payment-providers' && method == 'GET') {
          final registry = _paymentRegistry;
          _writeJson(request.response, HttpStatus.ok, {
            'providers': registry?.availableProviders ?? ['MPESA'],
          });
          return;
        }
        if (path == '/api/v1/workflow/requests' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    if (role != ErpRole.parent) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Only parent can initiate requests'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final requestId = (data['requestId'] as String?) ?? '';
          final studentId = (data['studentId'] as String?) ?? '';
          final requesterUserId = (data['requesterUserId'] as String?) ?? '';
          if (requestId.isEmpty || studentId.isEmpty || requesterUserId.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'requestId, studentId, requesterUserId are required'});
            return;
          }
          if (requesterUserId != tenant.userId) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'requesterUserId must match authenticated user'});
            return;
          }
          final result = await _workflowActionService.createRequest(
            requestId: requestId,
            workflowType: _workflowTypeFromRaw(data['workflowType'] as String?),
            studentId: studentId,
            requesterUserId: requesterUserId,
          );
          if (result.containsKey('error')) {
            _writeJson(request.response, HttpStatus.conflict, result);
            return;
          }
          await _recordAuditEvent(
            actorUserId: tenant.userId,
            actorRole: role.name,
            action: 'WORKFLOW_REQUEST_CREATE',
            resourceType: 'workflow_request',
            resourceId: requestId,
            afterData: result,
            metadata: {'path': path, 'studentId': studentId},
          );
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }
        if (path == '/api/v1/workflow/requests' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    final stage = request.uri.queryParameters['stage'];
          final result = await _workflowActionService.listRequests(
            actorRole: role,
            stage: stage,
            schoolId: tenant.activeSchoolId,
          );
          _writeJson(request.response, HttpStatus.ok, {'items': result});
          return;
        }
        if (path == '/api/v1/workflow/actions' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    final actorUserId = tenant.userId;
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final policy = await _settingsService.getWorkflowPolicyBundle();
          final escalationMatrix = Map<String, String>.from(
            policy['escalationMatrix'] as Map? ?? const {},
          );
          final notificationChannels = Map<String, bool>.from(
            policy['notificationChannels'] as Map? ?? const {},
          );
          final result = await _workflowActionService.addAction(
            requestId: (data['requestId'] as String?) ?? '',
            actorUserId: actorUserId,
            actorRole: role,
            actionType: (data['actionType'] as String?) ?? 'REVIEW',
            workflowType: _workflowTypeFromRaw(data['workflowType'] as String?),
            escalationMatrix: escalationMatrix,
            notes: data['notes'] as String?,
          );
          if (result.containsKey('error')) {
            _writeJson(request.response, HttpStatus.forbidden, result);
            return;
          }
          await _recordAuditEvent(
            actorUserId: actorUserId,
            actorRole: role.name,
            action: 'WORKFLOW_ACTION',
            resourceType: 'workflow_request',
            resourceId: result['workflowRequestId']?.toString(),
            afterData: result,
            metadata: {
              'path': path,
              'actionType': data['actionType']?.toString(),
              'requestId': data['requestId']?.toString(),
            },
          );
          final notification = _notificationService.workflowStageChanged(
            requestId: result['workflowRequestId']?.toString() ?? '',
            currentStage: result['currentStage']?.toString() ?? '',
            status: result['status']?.toString() ?? 'PENDING',
            notificationChannels: notificationChannels,
            escalationTargetRole: result['escalationTargetRole']?.toString(),
          );
          _writeJson(request.response, HttpStatus.ok, result);
          unawaited(
            _realtimeHub?.publish(
                  eventType: 'workflow_stage_changed',
                  schoolId: tenant.activeSchoolId,
                  payload: notification,
                  targetRole: result['escalationTargetRole']?.toString(),
                ) ??
                Future<void>.value(),
          );
          unawaited(
            Future<void>.delayed(
              const Duration(milliseconds: 1),
              () => stdout.writeln('Notification queued: ${jsonEncode(notification)}'),
            ),
          );
          return;
        }
        if (path == '/api/v1/workflow/automation/scan-timeouts' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    final policy = await _settingsService.getWorkflowPolicyBundle();
          final stageTimeouts = Map<String, int>.from(
            policy['stageTimeouts'] as Map? ?? const {},
          );
          final escalationMatrix = Map<String, String>.from(
            policy['escalationMatrix'] as Map? ?? const {},
          );
          final notificationChannels = Map<String, bool>.from(
            policy['notificationChannels'] as Map? ?? const {},
          );
          final scan = await _runTimeoutScanAndQueue(
            actorRole: role,
            stageTimeouts: stageTimeouts,
            escalationMatrix: escalationMatrix,
            notificationChannels: notificationChannels,
            reason: 'manual_scan',
          );
          if (scan.containsKey('error')) {
            _writeJson(request.response, HttpStatus.forbidden, scan);
            return;
          }
          _writeJson(request.response, HttpStatus.ok, scan);
          return;
        }
        if (path == '/api/v1/workflow/automation/events' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    if (!(role == ErpRole.administration || role == ErpRole.superAdmin)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Admin role required'});
            return;
          }
          final limit = int.tryParse(request.uri.queryParameters['limit'] ?? '50') ?? 50;
          final items = await _escalationEventRepository.listRecent(limit: limit);
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }
        if (path == '/api/v1/workflow/actions' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final requestId = request.uri.queryParameters['requestId'] ?? '';
          if (requestId.isEmpty) {
            _writeJson(request.response, HttpStatus.ok, {'items': <Map<String, dynamic>>[]});
            return;
          }
          final wf = await _workflowActionService.getRequestForTenant(tenant: tenant, requestId: requestId);
          if (wf == null) {
            _writeJson(request.response, HttpStatus.notFound, {'error': 'Workflow request not found'});
            return;
          }
          _writeJson(
            request.response,
            HttpStatus.ok,
            {'items': await _workflowActionService.listActions(requestId: requestId)},
          );
          return;
        }
        if (path == '/api/v1/workflow/timeline' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final requestId = request.uri.queryParameters['requestId'] ?? '';
          if (requestId.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'requestId is required'});
            return;
          }
          final wf = await _workflowActionService.getRequestForTenant(tenant: tenant, requestId: requestId);
          if (wf == null) {
            _writeJson(request.response, HttpStatus.notFound, {'error': 'Workflow request not found'});
            return;
          }
          final result = await _workflowActionService.timeline(requestId: requestId);
          if (result.containsKey('error')) {
            _writeJson(request.response, HttpStatus.notFound, result);
            return;
          }
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }
        if (path == '/api/v1/workflow/analytics' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    final result = await _workflowActionService.analytics(actorRole: role);
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }
        if (path == '/api/v1/workflow/analytics/trends' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    final days = int.tryParse(request.uri.queryParameters['days'] ?? '7') ?? 7;
          final slaHours = int.tryParse(request.uri.queryParameters['slaHours'] ?? '48') ?? 48;
          final profile = await _settingsService.getWorkflowSlaProfiles();
          final result = await _workflowActionService.analyticsTrends(
            actorRole: role,
            days: days,
            slaHours: slaHours,
            slaProfileHours: profile,
          );
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }
        if (path == '/api/v1/settings/sla-profiles' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    if (!(role == ErpRole.administration || role == ErpRole.superAdmin)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Admin role required'});
            return;
          }
          final profiles = await _settingsService.getWorkflowSlaProfiles();
          _writeJson(request.response, HttpStatus.ok, {'profiles': profiles});
          return;
        }
        if (path == '/api/v1/settings/sla-profiles' && method == 'PUT') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    if (!(role == ErpRole.administration || role == ErpRole.superAdmin)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Admin role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final profiles = await _settingsService.updateWorkflowSlaProfiles(data);
            _writeJson(request.response, HttpStatus.ok, {'profiles': profiles});
          } on ArgumentError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/settings/workflow-policy' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    if (!(role == ErpRole.administration || role == ErpRole.superAdmin)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Admin role required'});
            return;
          }
          final bundle = await _settingsService.getWorkflowPolicyBundle();
          _writeJson(request.response, HttpStatus.ok, bundle);
          return;
        }
        if (path == '/api/v1/settings/workflow-policy' && method == 'PUT') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    if (!(role == ErpRole.administration || role == ErpRole.superAdmin)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Admin role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final bundle = await _settingsService.updateWorkflowPolicyBundle(data);
            _writeJson(request.response, HttpStatus.ok, bundle);
          } on ArgumentError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/workflow/audit/export' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
                    if (!(role == ErpRole.administration || role == ErpRole.superAdmin)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Admin role required'});
            return;
          }
          final requestId = request.uri.queryParameters['requestId'] ?? '';
          final format = request.uri.queryParameters['format'] ?? 'json_rows';
          if (requestId.isEmpty) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': 'requestId is required'});
            return;
          }
          final timeline = await _workflowActionService.timeline(requestId: requestId);
          if (timeline.containsKey('error')) {
            _writeJson(request.response, HttpStatus.notFound, timeline);
            return;
          }
          final requestData = Map<String, dynamic>.from(timeline['request'] as Map);
          final actions = (timeline['actions'] as List<dynamic>).cast<Map<String, dynamic>>();
          final exportRows = actions
              .map(
                (a) => {
                  'requestId': requestData['requestId'] ?? '',
                  'requestType': requestData['requestType'] ?? '',
                  'currentStage': requestData['currentStage'] ?? '',
                  'status': requestData['status'] ?? '',
                  'actionType': a['actionType'] ?? '',
                  'actorRole': a['actorRole'] ?? '',
                  'actorUserId': a['actorUserId'] ?? '',
                  'notes': a['notes'] ?? '',
                  'createdAt': a['createdAt'] ?? '',
                },
              )
              .toList();
          final brandingCtx = await _schoolBrandingService.buildDocumentExportContext(tenant.activeSchoolId);
          _writeJson(
            request.response,
            HttpStatus.ok,
            _exportService.workflowAudit(rows: exportRows, format: format, letterhead: brandingCtx.letterhead),
          );
          return;
        }
        if (path == '/api/v1/finance/permissions' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canAccessFinance(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, _rbac.financePermissionsForRole(tenant.activeRole));
          return;
        }
        if (path == '/api/v1/finance/invoices' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
          if (!_rbac.canViewStudentFees(role)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final query = request.uri.queryParameters['q'];
          final invoices = role == ErpRole.parent
              ? await _financeService.listInvoices(parentUserId: tenant.userId, query: query)
              : await _financeService.listInvoices(schoolId: tenant.activeSchoolId, query: query);
          _writeJson(
            request.response,
            HttpStatus.ok,
            {'items': invoices.map((e) => e.toJson()).toList()},
          );
          return;
        }
        if (path == '/api/v1/finance/fee-structures' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewStudentFees(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final billing = _feeBillingService;
          if (billing == null) {
            _writeJson(request.response, HttpStatus.ok, {'items': <Map<String, dynamic>>[]});
            return;
          }
          final items = billing is FeeBillingService
              ? await billing.listFeeStructures(tenant.activeSchoolId)
              : await (billing as InMemoryFeeBillingService).listFeeStructures(tenant.activeSchoolId);
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }
        if (path == '/api/v1/finance/fee-structures' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageFeeStructuresAndWaivers(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Admin role required'});
            return;
          }
          final billing = _feeBillingService;
          if (billing == null) {
            _writeJson(request.response, HttpStatus.serviceUnavailable, {'error': 'Billing not available'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final installmentCount = ((data['installmentCount'] as num?)?.round() ?? 1).clamp(1, 12);
          final chargeType = data['chargeType'] as String? ?? 'TUITION';
          final requiresTransport = data['requiresTransport'] == true || chargeType.toUpperCase() == 'TRANSPORT';
          final installments = data['installments'] as List<dynamic>?;
          final firstDueDate = data['firstDueDate'] as String?;
          final intervalDays = (data['intervalDays'] as num?)?.round() ?? 90;
          final saved = billing is FeeBillingService
              ? await billing.saveFeeStructure(
                  schoolId: tenant.activeSchoolId,
                  name: data['name'] as String? ?? 'Term fees',
                  amountTzs: ((data['amountTzs'] as num?) ?? 0).toDouble(),
                  termLabel: data['termLabel'] as String? ?? 'Term I',
                  className: data['className'] as String?,
                  studentType: data['studentType'] as String?,
                  chargeType: chargeType,
                  installmentCount: installmentCount,
                  requiresTransport: requiresTransport,
                  installments: installments,
                  firstDueDate: firstDueDate,
                  intervalDays: intervalDays,
                )
              : await (billing as InMemoryFeeBillingService).saveFeeStructure(
                  schoolId: tenant.activeSchoolId,
                  name: data['name'] as String? ?? 'Term fees',
                  amountTzs: ((data['amountTzs'] as num?) ?? 0).toDouble(),
                  termLabel: data['termLabel'] as String? ?? 'Term I',
                  className: data['className'] as String?,
                  studentType: data['studentType'] as String?,
                  chargeType: chargeType,
                  installmentCount: installmentCount,
                  requiresTransport: requiresTransport,
                  installments: installments,
                  firstDueDate: firstDueDate,
                  intervalDays: intervalDays,
                );
          _writeJson(request.response, HttpStatus.created, saved);
          return;
        }
        if (path.startsWith('/api/v1/finance/fee-structures/') && (method == 'PATCH' || method == 'PUT')) {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageFeeStructuresAndWaivers(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Admin role required'});
            return;
          }
          final billing = _feeBillingService;
          if (billing == null) {
            _writeJson(request.response, HttpStatus.serviceUnavailable, {'error': 'Billing not available'});
            return;
          }
          final structureId = path.substring('/api/v1/finance/fee-structures/'.length).trim();
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final updated = billing is FeeBillingService
              ? await billing.updateFeeStructure(
                  schoolId: tenant.activeSchoolId,
                  id: structureId,
                  name: data['name'] as String?,
                  amountTzs: (data['amountTzs'] as num?)?.toDouble(),
                  termLabel: data['termLabel'] as String?,
                  className: data['className'] as String?,
                  studentType: data['studentType'] as String?,
                  chargeType: data['chargeType'] as String?,
                  installmentCount: (data['installmentCount'] as num?)?.round(),
                  requiresTransport: data['requiresTransport'] as bool?,
                  installments: data['installments'] as List<dynamic>?,
                  firstDueDate: data['firstDueDate'] as String?,
                  intervalDays: (data['intervalDays'] as num?)?.round() ?? 90,
                  status: data['status'] as String?,
                )
              : await (billing as InMemoryFeeBillingService).updateFeeStructure(
                  schoolId: tenant.activeSchoolId,
                  id: structureId,
                  name: data['name'] as String?,
                  amountTzs: (data['amountTzs'] as num?)?.toDouble(),
                  termLabel: data['termLabel'] as String?,
                  className: data['className'] as String?,
                  studentType: data['studentType'] as String?,
                  chargeType: data['chargeType'] as String?,
                  installmentCount: (data['installmentCount'] as num?)?.round(),
                  requiresTransport: data['requiresTransport'] as bool?,
                  installments: data['installments'] as List<dynamic>?,
                  firstDueDate: data['firstDueDate'] as String?,
                  intervalDays: (data['intervalDays'] as num?)?.round() ?? 90,
                  status: data['status'] as String?,
                );
          if (updated == null) {
            _writeJson(request.response, HttpStatus.notFound, {'error': 'Fee structure not found'});
            return;
          }
          _writeJson(request.response, HttpStatus.ok, updated);
          return;
        }
        if (path == '/api/v1/finance/billing-runs' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageFeeStructuresAndWaivers(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Admin role required'});
            return;
          }
          final billing = _feeBillingService;
          if (billing == null) {
            _writeJson(request.response, HttpStatus.serviceUnavailable, {'error': 'Billing not available'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final result = billing is FeeBillingService
              ? await billing.runBilling(
                  schoolId: tenant.activeSchoolId,
                  feeStructureId: data['feeStructureId'] as String? ?? '',
                  label: data['label'] as String? ?? 'Billing run',
                  actorUserId: tenant.userId,
                )
              : await (billing as InMemoryFeeBillingService).runBilling(
                  schoolId: tenant.activeSchoolId,
                  feeStructureId: data['feeStructureId'] as String? ?? '',
                  label: data['label'] as String? ?? 'Billing run',
                  actorUserId: tenant.userId,
                );
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }
        if (path == '/api/v1/finance/adjustments' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewStudentFees(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final studentId = request.uri.queryParameters['studentId'];
          final items = await _feeAdjustments.list(tenant.activeSchoolId, studentId: studentId);
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }
        if (path == '/api/v1/finance/adjustments' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageFeeStructuresAndWaivers(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Admin role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final saved = await _feeAdjustments.save(
            schoolId: tenant.activeSchoolId,
            studentId: data['studentId'] as String? ?? '',
            type: data['type'] as String? ?? 'SCHOLARSHIP',
            amountTzs: ((data['amountTzs'] as num?) ?? 0).toDouble(),
            reason: data['reason'] as String? ?? '',
            status: data['status'] as String? ?? 'ACTIVE',
          );
          _writeJson(request.response, HttpStatus.created, saved);
          return;
        }
        final adjDecideMatch = RegExp(r'^/api/v1/finance/adjustments/([^/]+)/decide$').firstMatch(path);
        if (adjDecideMatch != null && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canVoidOrAdjustReceipts(tenant.activeRole) &&
              !_rbac.canManageFeeStructuresAndWaivers(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant or Admin role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            await _enterpriseCompleteService.assertDateInOpenPeriod(
              tenant.activeSchoolId,
              DateTime.now().toUtc().toIso8601String().substring(0, 10),
            );
            final updated = await _feeAdjustments.decide(
              schoolId: tenant.activeSchoolId,
              adjustmentId: adjDecideMatch.group(1)!,
              approve: data['approve'] == true,
              reason: data['reason']?.toString(),
            );
            _writeJson(request.response, HttpStatus.ok, updated);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/finance/journal-entries' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewAccountingReports(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Leadership role required'});
            return;
          }
          final items = await _financeService.listJournalEntries(tenant.activeSchoolId);
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }
        if (path == '/api/v1/finance/accounts' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewAccountingReports(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Leadership role required'});
            return;
          }
          final items = await _financeService.listAccounts(tenant.activeSchoolId);
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }
        if (path == '/api/v1/finance/accounts' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageAccountingLedgerAndReconciliation(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final saved = await _financeService.upsertAccount(
              schoolId: tenant.activeSchoolId,
              code: '${data['code'] ?? ''}',
              name: '${data['name'] ?? ''}',
              type: '${data['type'] ?? 'EXPENSE'}',
              normalBalance: '${data['normalBalance'] ?? 'DEBIT'}',
              isActive: data['isActive'] != false,
            );
            _writeJson(request.response, HttpStatus.created, saved);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/finance/ar-aging' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewAccountingReports(tenant.activeRole) &&
              !_rbac.canCollectStudentFees(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Finance role required'});
            return;
          }
          final asOfDate = request.uri.queryParameters['asOfDate'];
          _writeJson(
            request.response,
            HttpStatus.ok,
            await _financeService.arAgingReport(tenant.activeSchoolId, asOfDate: asOfDate),
          );
          return;
        }
        if (path == '/api/v1/finance/ar-aging/remind' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageAccountingLedgerAndReconciliation(tenant.activeRole) &&
              !_rbac.canCollectStudentFees(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Finance role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          _writeJson(
            request.response,
            HttpStatus.ok,
            await _financeService.sendOverdueReminders(
              tenant.activeSchoolId,
              actorUserId: tenant.userId,
              asOfDate: data['asOfDate']?.toString(),
            ),
          );
          return;
        }
        if (path == '/api/v1/finance/cash-closeouts' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canCollectStudentFees(tenant.activeRole) &&
              !_rbac.canViewAccountingReports(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Finance role required'});
            return;
          }
          _writeJson(
            request.response,
            HttpStatus.ok,
            {'items': await _financeService.listCashCloseouts(tenant.activeSchoolId)},
          );
          return;
        }
        if (path == '/api/v1/finance/cash-closeouts' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canCollectStudentFees(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Cashier role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final saved = await _financeService.submitCashCloseout(
              schoolId: tenant.activeSchoolId,
              cashierId: tenant.userId,
              countedCashTzs: ((data['countedCashTzs'] as num?) ?? 0).toDouble(),
              date: data['date']?.toString(),
              notes: data['notes']?.toString(),
            );
            _writeJson(request.response, HttpStatus.created, saved);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        final closeoutDecideMatch = RegExp(r'^/api/v1/finance/cash-closeouts/([^/]+)/decide$').firstMatch(path);
        if (closeoutDecideMatch != null && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageAccountingLedgerAndReconciliation(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final updated = await _financeService.decideCashCloseout(
              schoolId: tenant.activeSchoolId,
              closeoutId: closeoutDecideMatch.group(1)!,
              actorUserId: tenant.userId,
              approve: data['approve'] == true,
              notes: data['notes']?.toString(),
            );
            _writeJson(request.response, HttpStatus.ok, updated);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/finance/credits-refunds' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canCollectStudentFees(tenant.activeRole) &&
              !_rbac.canViewAccountingReports(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Finance role required'});
            return;
          }
          _writeJson(
            request.response,
            HttpStatus.ok,
            {'items': await _financeService.listCreditRefunds(tenant.activeSchoolId)},
          );
          return;
        }
        if (path == '/api/v1/finance/credits-refunds' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canCollectStudentFees(tenant.activeRole) &&
              !_rbac.canManageAccountingLedgerAndReconciliation(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Cashier or Chief Accountant role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final saved = await _financeService.requestCreditRefund(
              schoolId: tenant.activeSchoolId,
              studentId: '${data['studentId'] ?? ''}',
              creditType: '${data['creditType'] ?? 'REFUND'}',
              amountTzs: ((data['amountTzs'] as num?) ?? 0).toDouble(),
              reason: '${data['reason'] ?? ''}',
              actorUserId: tenant.userId,
              targetStudentId: data['targetStudentId']?.toString(),
            );
            _writeJson(request.response, HttpStatus.created, saved);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        final crDecideMatch = RegExp(r'^/api/v1/finance/credits-refunds/([^/]+)/decide$').firstMatch(path);
        if (crDecideMatch != null && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageAccountingLedgerAndReconciliation(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final updated = await _financeService.decideCreditRefund(
              schoolId: tenant.activeSchoolId,
              creditRefundId: crDecideMatch.group(1)!,
              actorUserId: tenant.userId,
              approve: data['approve'] == true,
              notes: data['notes']?.toString(),
            );
            _writeJson(request.response, HttpStatus.ok, updated);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        final receiptPdfMatch = RegExp(r'^/api/v1/finance/invoices/([^/]+)/receipt-pdf$').firstMatch(path);
        if (receiptPdfMatch != null && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewStudentFees(tenant.activeRole) &&
              !_rbac.canPayOwnInvoices(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          try {
            final invId = receiptPdfMatch.group(1)!;
            if (_rbac.canPayOwnInvoices(tenant.activeRole) && !_rbac.canViewStudentFees(tenant.activeRole)) {
              final owned = await _financeService.listInvoices(parentUserId: tenant.userId);
              if (!owned.any((i) => i.id == invId)) {
                _writeJson(request.response, HttpStatus.forbidden, {'error': 'Invoice not accessible'});
                return;
              }
            }
            final doc = await _financeService.exportReceiptPdf(
              schoolId: tenant.activeSchoolId,
              invoiceId: invId,
              paymentId: request.uri.queryParameters['paymentId'],
            );
            _writeJson(request.response, HttpStatus.ok, doc);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/finance/billing-runs' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewStudentFees(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final billing = _feeBillingService;
          if (billing == null) {
            _writeJson(request.response, HttpStatus.ok, {'items': <Map<String, dynamic>>[]});
            return;
          }
          final items = billing is FeeBillingService
              ? await billing.listBillingRuns(tenant.activeSchoolId)
              : await (billing as InMemoryFeeBillingService).listBillingRuns(tenant.activeSchoolId);
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }
        final assignControlMatch = RegExp(r'^/api/v1/finance/students/([^/]+)/control-number$').firstMatch(path);
        if (assignControlMatch != null && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canManageFeeStructuresAndWaivers(tenant.activeRole)) {
            _writeJson(
              request.response,
              HttpStatus.forbidden,
              {'error': 'Chief Accountant role required to assign control numbers'},
            );
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final updated = await _studentService.assignStudentControlNumber(
              studentId: assignControlMatch.group(1)!,
              schoolId: tenant.activeSchoolId,
              bankControlNumber: (data['bankControlNumber'] ?? data['controlNumber'] ?? '').toString(),
            );
            await _recordAuditEvent(
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              action: 'FINANCE_ASSIGN_CONTROL_NUMBER',
              resourceType: 'student',
              resourceId: updated.id,
              afterData: updated.toJson(),
              metadata: {'path': path},
            );
            _writeJson(request.response, HttpStatus.ok, updated.toJson());
          } on ArgumentError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': '${e.message}'});
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/finance/payments/by-control-number' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canCollectStudentFees(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Cashier role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final applied = await _financeService.payByControlNumber(
              schoolId: tenant.activeSchoolId,
              controlNumber: (data['controlNumber'] as String?) ?? '',
              amount: ((data['amount'] as num?) ?? (data['amountTzs'] as num?) ?? 0).toDouble(),
              method: (data['method'] as String?) ?? 'BANK',
              bankReference: data['bankReference']?.toString(),
              receiverUserId: tenant.userId,
              actorUserId: tenant.userId,
            );
            await _recordAuditEvent(
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              action: 'FINANCE_PAYMENT_BY_CONTROL_NUMBER',
              resourceType: 'student',
              resourceId: '${applied['studentId'] ?? ''}',
              afterData: applied,
              metadata: {'path': path},
            );
            _writeJson(request.response, HttpStatus.ok, applied);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/finance/bank-statements/imports' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewDailyCashReport(tenant.activeRole) &&
              !_rbac.canViewAccountingReports(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Finance/Cashier role required'});
            return;
          }
          _writeJson(
            request.response,
            HttpStatus.ok,
            {'items': await _financeService.listStatementImports(tenant.activeSchoolId)},
          );
          return;
        }
        if (path == '/api/v1/finance/bank-statements/import' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canCollectStudentFees(tenant.activeRole) &&
              !_rbac.canManageAccountingLedgerAndReconciliation(tenant.activeRole)) {
            _writeJson(
              request.response,
              HttpStatus.forbidden,
              {'error': 'Cashier or Chief Accountant role required'},
            );
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final result = await _financeService.importBankStatementInstallments(
              schoolId: tenant.activeSchoolId,
              actorUserId: tenant.userId,
              fileName: data['fileName']?.toString() ?? 'statement.csv',
              fileBase64: data['fileBase64']?.toString(),
              lines: (data['lines'] as List<dynamic>?)
                  ?.whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList(),
            );
            await _recordAuditEvent(
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              action: 'FINANCE_BANK_STATEMENT_IMPORT',
              resourceType: 'bank_statement_import',
              resourceId: '${result['id'] ?? ''}',
              afterData: result,
              metadata: {'path': path},
            );
            _writeJson(request.response, HttpStatus.ok, result);
          } on ArgumentError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': '${e.message}'});
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/finance/payments' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewStudentFees(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final q = request.uri.queryParameters;
          final items = await _financeService.listPaymentsForSchool(
            tenant.activeSchoolId,
            date: q['date'],
            method: q['method'],
          );
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }
        if (path == '/api/v1/finance/daily-collection' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canViewDailyCashReport(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Cashier/Chief Accountant/Leadership role required'});
            return;
          }
          final report = await _financeService.dailyCashCollectionReport(
            tenant.activeSchoolId,
            date: request.uri.queryParameters['date'],
          );
          _writeJson(request.response, HttpStatus.ok, report);
          return;
        }
        if (path == '/api/v1/finance/payments' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
          final parentPayment = _rbac.canPayOwnInvoices(role);
          if (!_rbac.canCollectStudentFees(role) && !parentPayment) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Cashier role required to issue fee receipts'});
            return;
          }
          final actorUserId = tenant.userId;
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final payment = await _financeService.registerPayment(
              invoiceId: (data['invoiceId'] as String?) ?? '',
              amount: ((data['amount'] as num?) ?? 0).toDouble(),
              method: (data['method'] as String?) ?? 'CASH',
              receiverUserId: actorUserId,
              schoolId: tenant.activeSchoolId,
              actorUserId: actorUserId,
              restrictToParentUserId: parentPayment ? actorUserId : null,
              controlNumber: data['controlNumber']?.toString(),
              paymentDate: data['paymentDate']?.toString(),
            );
            await _recordAuditEvent(
              actorUserId: actorUserId,
              actorRole: role.name,
              action: 'FINANCE_PAYMENT_RECORD',
              resourceType: 'invoice',
              resourceId: (data['invoiceId'] as String?) ?? '',
              afterData: payment,
              metadata: {'path': path},
            );
            final schoolId = tenant.activeSchoolId;
            unawaited(AutomationEventBus.emit(
              schoolId: schoolId,
              trigger: AutomationTrigger.feePaymentReceived,
              sourceModule: 'finance',
              context: {
                'invoiceId': data['invoiceId'],
                'amount': data['amount'],
                'feeBalance': data['feeBalance'],
              },
            ));
            _writeJson(request.response, HttpStatus.ok, payment);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        final voidRequestMatch = RegExp(r'^/api/v1/finance/payments/([^/]+)/void-request$').firstMatch(path);
        if (voidRequestMatch != null && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canRequestReceiptVoid(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Cashier role required'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final updated = await _financeService.requestPaymentVoid(
              paymentId: voidRequestMatch.group(1)!,
              schoolId: tenant.activeSchoolId,
              actorUserId: tenant.userId,
              reason: (data['reason'] as String?) ?? '',
            );
            await _recordAuditEvent(
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              action: 'FINANCE_RECEIPT_VOID_REQUEST',
              resourceType: 'payment',
              resourceId: voidRequestMatch.group(1)!,
              afterData: updated,
            );
            _writeJson(request.response, HttpStatus.ok, updated);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        final voidDecideMatch = RegExp(r'^/api/v1/finance/payments/([^/]+)/void-decide$').firstMatch(path);
        if (voidDecideMatch != null && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          if (!_rbac.canVoidOrAdjustReceipts(tenant.activeRole)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required to void receipts'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          try {
            final updated = await _financeService.decidePaymentVoid(
              paymentId: voidDecideMatch.group(1)!,
              schoolId: tenant.activeSchoolId,
              actorUserId: tenant.userId,
              approve: data['approve'] == true,
              reason: data['reason']?.toString(),
            );
            await _recordAuditEvent(
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              action: data['approve'] == true ? 'FINANCE_RECEIPT_VOID_APPROVE' : 'FINANCE_RECEIPT_VOID_REJECT',
              resourceType: 'payment',
              resourceId: voidDecideMatch.group(1)!,
              afterData: updated,
            );
            _writeJson(request.response, HttpStatus.ok, updated);
          } on StateError catch (e) {
            _writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
          }
          return;
        }
        if (path == '/api/v1/finance/payments/mpesa' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
          if (!_rbac.canCollectStudentFees(role) && !_rbac.canPayOwnInvoices(role)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final gateway = _paymentGateway;
          if (gateway == null) {
            _writeJson(request.response, HttpStatus.serviceUnavailable, {'error': 'MySQL payment gateway not enabled'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final result = await gateway.initiateMpesa(
            schoolId: tenant.activeSchoolId,
            invoiceId: data['invoiceId'] as String? ?? '',
            phone: data['phone'] as String? ?? '',
            amount: ((data['amount'] as num?) ?? 0).toDouble(),
            actorUserId: tenant.userId,
          );
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }
        if (path == '/api/v1/finance/payments/mpesa/confirm' && method == 'POST') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
          if (!_rbac.canCollectStudentFees(role) && !_rbac.canPayOwnInvoices(role)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return;
          }
          final gateway = _paymentGateway;
          if (gateway == null) {
            _writeJson(request.response, HttpStatus.serviceUnavailable, {'error': 'MySQL payment gateway not enabled'});
            return;
          }
          final body = await utf8.decoder.bind(request).join();
          final data = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
          final result = await gateway.confirmMpesa(
            schoolId: tenant.activeSchoolId,
            transactionId: data['transactionId'] as String? ?? '',
            mpesaReceipt: data['mpesaReceipt'] as String? ?? 'SANDBOX-${DateTime.now().millisecondsSinceEpoch}',
            actorUserId: tenant.userId,
          );
          if (result['error'] == null) {
            unawaited(AutomationEventBus.emit(
              schoolId: tenant.activeSchoolId,
              trigger: AutomationTrigger.feePaymentReceived,
              sourceModule: 'finance',
              context: {'transactionId': data['transactionId'], 'provider': 'MPESA'},
            ));
          }
          _writeJson(request.response, HttpStatus.ok, result);
          return;
        }

        if (path == '/api/v1/audit/events' && method == 'GET') {
          final tenant = await _resolveTenant(request);
          if (tenant == null) {
            _writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
            return;
          }
          final role = tenant.activeRole;
          if (!(role == ErpRole.administration || role == ErpRole.superAdmin)) {
            _writeJson(request.response, HttpStatus.forbidden, {'error': 'Admin role required'});
            return;
          }
          final limit = int.tryParse(request.uri.queryParameters['limit'] ?? '100') ?? 100;
          final actorUserId = request.uri.queryParameters['actorUserId'];
          final action = request.uri.queryParameters['action'];
          final resourceType = request.uri.queryParameters['resourceType'];
          final schoolId = role == ErpRole.superAdmin
              ? request.uri.queryParameters['schoolId']
              : tenant.activeSchoolId;
          final items = await _auditEvents.listRecent(
            limit: limit.clamp(1, 500),
            schoolId: schoolId,
            actorUserId: actorUserId,
            action: action,
            resourceType: resourceType,
          );
          _writeJson(request.response, HttpStatus.ok, {'items': items});
          return;
        }

        if (await _classTeacherRoutes.handle(request)) {
          return;
        }
        if (await _subjectTeacherRoutes.handle(request)) {
          return;
        }
        if (await _headDriverRoutes.handle(request)) {
          return;
        }
        if (await _schoolDriverRoutes.handle(request)) {
          return;
        }
        if (await _headBoardingRoutes.handle(request)) {
          return;
        }
        if (await _boardingGuardianRoutes.handle(request)) {
          return;
        }
        if (await _disciplineOfficerRoutes.handle(request)) {
          return;
        }
        if (await _headChefRoutes.handle(request)) {
          return;
        }
        if (await _schoolDoctorRoutes.handle(request)) {
          return;
        }
        if (await _schoolNurseRoutes.handle(request)) {
          return;
        }
        if (await _headSecurityRoutes.handle(request)) {
          return;
        }
        if (await _securityGuardRoutes.handle(request)) {
          return;
        }
        if (await _schoolSecretaryRoutes.handle(request)) {
          return;
        }
        if (await _printingOfficerRoutes.handle(request)) {
          return;
        }
        if (await _whiteLabelRoutes.handle(request)) {
          return;
        }
        if (await _schoolBrandingRoutes.handle(request)) {
          return;
        }
        if (await _schoolContextRoutes.handle(request)) {
          return;
        }
        if (await _systemOwnerRoutes.handle(request)) {
          return;
        }
        if (await _schoolUserRoutes.handle(request)) {
          return;
        }
        if (await _schoolRuntimeRoutes.handle(request)) {
          return;
        }
        if (await _schoolDirectorRoutes.handle(request)) {
          return;
        }
        if (await _headmasterRoutes.handle(request)) {
          return;
        }
        if (await _parentRoutes.handle(request)) {
          return;
        }
        if (await _studentLeaveRoutes.handle(request)) {
          return;
        }
        if (await _communicationCenterRoutes.handle(request)) {
          return;
        }
        if (await _timetableRoutes.handle(request)) {
          return;
        }
        if (await _enterpriseCompleteRoutes.handle(request)) {
          return;
        }
        if (await _hrRoutes.handle(request)) {
          return;
        }
        if (await _automationRoutes.handle(request)) {
          return;
        }
        if (await _academicStructureRoutes.handle(request)) {
          return;
        }
        if (await _academicsRoutes.handle(request)) {
          return;
        }
        if (await _catalogCrudRoutes.handle(request)) {
          return;
        }
        if (await _enterpriseSuiteRoutes.handle(request)) {
          return;
        }
        if (await _moduleRoutes.handle(request)) {
          return;
        }
        if (await _smsRoutes.handle(request)) {
          return;
        }

        _writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
  }

  static AuthEndpoint _buildAuthEndpoint(
    DotEnv env, {
    required UserRepository userRepository,
    required UserSchoolMembershipRepository membershipRepository,
    required SchoolConfigRepository schoolConfigRepository,
    required AcademicUnitAssignmentRepository unitAssignmentRepository,
    required SecurityAuditRepository securityAudit,
    HrRepository? hrRepository,
    StudentRepository? studentRepository,
  }) {
    return AuthEndpoint(
      JwtService(SecurityConfig.jwtSecret(env)),
      _buildTokenRepository(env),
      userRepository,
      _buildLoginAttemptRepository(env),
      unitAssignmentRepository,
      securityAudit: securityAudit,
      mfa: buildMfaService(env),
      hrRepository: hrRepository,
      studentRepository: studentRepository,
      memberships: membershipRepository,
      schoolConfig: schoolConfigRepository,
    );
  }

  Future<void> _seedTestFixturesIfEnabled() async {
    if ((_env['TEST_FIXTURES'] ?? 'false').toLowerCase() != 'true') return;
    await TestFixtures.seed(
      users: _userRepository,
      memberships: _membershipRepository,
      students: _buildStudentRepository(_env),
      unitAssignments: _unitAssignmentRepository,
    );
  }

  void _seedInMemoryDevUsers() {
    if (!SecurityConfig.allowInMemoryDevUsers(_env)) return;
    if ((_env['TEST_FIXTURES'] ?? 'false').toLowerCase() == 'true') return;
    final repo = _userRepository;
    if (repo is InMemoryUserRepository) {
      repo.seedDevPlatformOwnerIfEmpty(
        email: _env['DEV_OWNER_EMAIL'] ?? 'owner@kimara.tz',
        password: _env['DEV_OWNER_PASSWORD'] ?? 'PlatformAdmin1!',
      );
      stdout.writeln(
        'Dev login (in-memory): ${_env['DEV_OWNER_EMAIL'] ?? 'owner@kimara.tz'} / '
        '${_env['DEV_OWNER_PASSWORD'] ?? 'PlatformAdmin1!'}',
      );
    }
  }

  static UserRepository _buildUserRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlUserRepository(MysqlDatabase.shared(env));
    }
    return InMemoryUserRepository();
  }

  static UserSchoolMembershipRepository _buildMembershipRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlUserSchoolMembershipRepository(MysqlDatabase.shared(env));
    }
    return InMemoryUserSchoolMembershipRepository();
  }

  static SecurityAuditRepository _buildSecurityAuditRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlSecurityAuditRepository(MysqlDatabase.shared(env));
    }
    return InMemorySecurityAuditRepository.shared;
  }

  WorkflowType _workflowTypeFromRaw(String? raw) {
    return switch ((raw ?? '').toLowerCase()) {
      'boarding' => WorkflowType.boarding,
      'medical' => WorkflowType.medical,
      _ => WorkflowType.dayScholar,
    };
  }

  static StudentRepository _buildStudentRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlStudentRepository(MysqlDatabase.shared(env));
    }
    return InMemoryStudentRepository();
  }

  static FinanceRepository _buildFinanceRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlFinanceRepository(MysqlDatabase.shared(env));
    }
    return InMemoryFinanceRepository();
  }

  static TokenRepository _buildTokenRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlTokenRepository(MysqlDatabase.shared(env));
    }
    return InMemoryTokenRepository();
  }

  static LoginAttemptRepository _buildLoginAttemptRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlLoginAttemptRepository(MysqlDatabase.shared(env));
    }
    return InMemoryLoginAttemptRepository();
  }

  static WorkflowStateRepository _buildWorkflowStateRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlWorkflowStateRepository(MysqlDatabase.shared(env));
    }
    return InMemoryWorkflowStateRepository();
  }

  static WorkflowActionRepository _buildWorkflowActionRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlWorkflowActionRepository(MysqlDatabase.shared(env));
    }
    return InMemoryWorkflowActionRepository();
  }

  static SettingsRepository _buildSettingsRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlSettingsRepository(MysqlDatabase.shared(env));
    }
    return InMemorySettingsRepository();
  }

  static EscalationEventRepository _buildEscalationEventRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlEscalationEventRepository(MysqlDatabase.shared(env));
    }
    return InMemoryEscalationEventRepository();
  }

  static AuditEventRepository _buildAuditEventRepository(DotEnv env) {
    if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true') {
      return MysqlAuditEventRepository(MysqlDatabase.shared(env));
    }
    return InMemoryAuditEventRepository();
  }

  Future<Map<String, dynamic>> _runTimeoutScanAndQueue({
    required ErpRole actorRole,
    required Map<String, int> stageTimeouts,
    required Map<String, String> escalationMatrix,
    required Map<String, bool> notificationChannels,
    required String reason,
  }) async {
    final scan = await _workflowActionService.scanTimeoutEscalations(
      actorRole: actorRole,
      stageTimeouts: stageTimeouts,
      escalationMatrix: escalationMatrix,
    );
    if (scan.containsKey('error')) return scan;
    final items = (scan['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    for (final item in items) {
      final event = _notificationService.workflowStageChanged(
        requestId: item['requestId']?.toString() ?? '',
        currentStage: item['currentStage']?.toString() ?? '',
        status: item['status']?.toString() ?? 'PENDING',
        notificationChannels: notificationChannels,
        escalationTargetRole: item['escalationTargetRole']?.toString(),
      );
      await _escalationEventRepository.record(
        requestId: item['requestId']?.toString() ?? '',
        fromStage: item['currentStage']?.toString() ?? '',
        toRole: item['escalationTargetRole']?.toString() ?? 'unknown',
        reason: reason,
        metadata: event,
      );
      unawaited(
        Future<void>.delayed(
          const Duration(milliseconds: 1),
          () => stdout.writeln('Timeout escalation queued: ${jsonEncode(event)}'),
        ),
      );
    }
    return scan;
  }

  /// Gracefully drains HTTP connections and closes background timers, Redis, and MySQL pool.
  Future<void> stop() async {
    _schedulerTimer?.cancel();
    _schedulerTimer = null;
    try {
      await _httpServer?.close(force: false);
    } catch (_) {}
    _httpServer = null;
    try {
      await _realtimeHub?.close();
    } catch (_) {}
    RedisService.shared?.close();
    if (SecurityConfig.useMysql(_env)) {
      try {
        await MysqlDatabase.shared(_env).close();
      } catch (_) {}
    }
  }

  void _startTimeoutScheduler() {
    final enabled = (_env['WORKFLOW_AUTOMATION_ENABLED'] ?? 'true').toLowerCase() == 'true';
    if (!enabled) return;
    final intervalMinutes = int.tryParse(_env['WORKFLOW_AUTOMATION_INTERVAL_MINUTES'] ?? '15') ?? 15;
    _schedulerTimer?.cancel();
    _schedulerTimer = Timer.periodic(Duration(minutes: intervalMinutes), (_) async {
      final redis = RedisService.shared;
      final lockTtl = (intervalMinutes * 60 - 5).clamp(30, 3600);
      final lockToken = redis != null
          ? await redis.acquireLock('lock:school_erp:scheduler', ttlSeconds: lockTtl)
          : 'in-process';
      if (lockToken == null) return;
      try {
        final policy = await _settingsService.getWorkflowPolicyBundle();
        final stageTimeouts = Map<String, int>.from(policy['stageTimeouts'] as Map? ?? const {});
        final escalationMatrix = Map<String, String>.from(policy['escalationMatrix'] as Map? ?? const {});
        final notificationChannels = Map<String, bool>.from(policy['notificationChannels'] as Map? ?? const {});
        final scan = await _runTimeoutScanAndQueue(
          actorRole: ErpRole.administration,
          stageTimeouts: stageTimeouts,
          escalationMatrix: escalationMatrix,
          notificationChannels: notificationChannels,
          reason: 'scheduled_scan',
        );
        stdout.writeln('Scheduled timeout scan result: ${jsonEncode(scan)}');
        await _runAutomationScheduledJobs();
        final recovered = await _messageDelivery?.retryFailed() ?? 0;
        if (recovered > 0) {
          stdout.writeln('Retried failed message deliveries: $recovered recovered');
        }
      } catch (e) {
        stderr.writeln('Scheduled timeout scan failed: $e');
      } finally {
        if (redis != null) {
          await redis.releaseLock('lock:school_erp:scheduler', lockToken);
        }
      }
    });
  }

  Future<void> _runAutomationScheduledJobs() async {
    try {
      final activeSchools = (await _schoolConfigRepository.listSchools(activeOnly: true))
          .map((s) => s.id)
          .where((id) => id.isNotEmpty && !Institution.isLegacy(id))
          .toList();
      final targetSchools = activeSchools.isNotEmpty
          ? activeSchools
          : const [Institution.lowerSchoolId, Institution.secondarySchoolId];
      for (final schoolId in targetSchools) {
        final daily = await _automationService.runScheduledJobs(
          schoolId: schoolId,
          scheduleType: RuleScheduleType.daily,
          context: {'scheduledAt': DateTime.now().toUtc().toIso8601String()},
        );
        if (daily.isNotEmpty) {
          stdout.writeln('Automation daily jobs ($schoolId): ${daily.length} rule(s) processed');
        }
      }
    } catch (e) {
      stderr.writeln('Automation scheduled jobs failed: $e');
    }
  }

  Future<void> _recordAuditEvent({
    required String actorUserId,
    required String actorRole,
    required String action,
    required String resourceType,
    String? resourceId,
    String? schoolId,
    Map<String, dynamic>? beforeData,
    Map<String, dynamic>? afterData,
    Map<String, dynamic>? metadata,
  }) {
    final meta = Map<String, dynamic>.from(metadata ?? const {});
    if (schoolId != null && schoolId.isNotEmpty) {
      meta.putIfAbsent('schoolId', () => schoolId);
    }
    return _auditEvents.record(
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: action,
      resourceType: resourceType,
      resourceId: resourceId,
      schoolId: schoolId,
      beforeData: beforeData,
      afterData: afterData,
      metadata: meta,
    );
  }

  void _writeJson(HttpResponse response, int statusCode, Map<String, dynamic> payload) {
    response.statusCode = statusCode;
    response.write(jsonEncode(payload));
    unawaited(response.close());
  }

  void _writeText(
    HttpResponse response,
    int statusCode,
    String body, {
    required String contentType,
  }) {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.parse(contentType);
    response.write(body);
    unawaited(response.close());
  }

  void _writeBytes(
    HttpResponse response,
    int statusCode,
    List<int> bytes, {
    required String contentType,
    String? filename,
  }) {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.parse(contentType);
    if (filename != null) {
      response.headers.set('Content-Disposition', 'attachment; filename="$filename"');
    }
    response.add(bytes);
    unawaited(response.close());
  }
}
