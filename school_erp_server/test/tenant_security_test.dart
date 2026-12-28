import 'dart:io';

import 'package:school_erp_server/src/auth/jwt_claims.dart';
import 'package:school_erp_server/src/auth/jwt_service.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/security_audit_repository.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/tenant/tenant_resolver.dart';
import 'package:test/test.dart';

void main() {
  late JwtService jwt;
  late InMemoryUserRepository users;
  late InMemoryAcademicUnitAssignmentRepository unitAssignments;
  late TenantResolver resolver;

  setUp(() {
    jwt = JwtService('test-secret-tenant-security');
    users = InMemoryUserRepository();
    unitAssignments = InMemoryAcademicUnitAssignmentRepository.shared;
    const userId = 'test-headmaster';
    users.register(
      const AuthUser(
        id: userId,
        email: 'hm@test.local',
        fullName: 'Test Headmaster',
        roleCodes: ['headmasterLower'],
      ),
    );
    unitAssignments.assign(userId: userId, academicUnit: 'LOWER');
    resolver = TenantResolver(
      jwt: jwt,
      users: users,
      unitAssignments: unitAssignments,
      securityAudit: InMemorySecurityAuditRepository.shared,
    );
  });

  test('resolves institution from JWT', () async {
    const userId = 'test-headmaster';
    final claims = JwtClaims(
      userId: userId,
      roles: ['headmasterLower'],
      institutionId: Institution.id,
      activeAcademicUnit: 'LOWER',
      activeRole: 'headmasterLower',
      expiresAtEpoch: DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
    );
    final request = _fakeRequest(token: jwt.signClaims(claims));
    final ctx = await resolver.resolve(request);
    expect(ctx, isNotNull);
    expect(ctx!.institutionId, Institution.id);
    expect(ctx.activeAcademicUnit, 'LOWER');
  });

  test('ignores x-role and uses JWT activeRole', () async {
    const userId = 'test-headmaster';
    final claims = JwtClaims(
      userId: userId,
      roles: ['headmasterLower'],
      institutionId: Institution.id,
      activeAcademicUnit: 'LOWER',
      activeRole: 'headmasterLower',
      expiresAtEpoch: DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
    );
    final request = _fakeRequest(token: jwt.signClaims(claims), roleHeader: 'superAdmin');
    final ctx = await resolver.resolve(request);
    expect(ctx, isNotNull);
    expect(ctx!.activeRole.name, 'headmasterLower');
  });
}

HttpRequest _fakeRequest({required String token, String? roleHeader, String? schoolHeader}) {
  final headers = <String, List<String>>{
    HttpHeaders.authorizationHeader: ['Bearer $token'],
    if (roleHeader != null) 'x-role': [roleHeader],
    if (schoolHeader != null) 'x-school-id': [schoolHeader],
  };
  return _FakeHttpRequest(headers);
}

class _FakeHttpRequest implements HttpRequest {
  _FakeHttpRequest(this._headers);
  final Map<String, List<String>> _headers;

  @override
  HttpHeaders get headers => _FakeHttpHeaders(_headers);

  @override
  Uri get uri => Uri.parse('http://localhost/api/v1/test');

  @override
  HttpConnectionInfo? get connectionInfo => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpHeaders implements HttpHeaders {
  _FakeHttpHeaders(this._map);
  final Map<String, List<String>> _map;

  @override
  String? value(String name) => _map[name]?.first;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
