@Tags(['e2e'])
import 'dart:io';

import 'package:school_erp_server/src/auth/totp_util.dart';
import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

import '../helpers/api_test_harness.dart';

void main() {
  late ApiTestHarness api;

  setUpAll(() async {
    api = await ApiTestHarness.start();
  });

  group('Authentication E2E', () {
    test('login returns tokens and user payload', () async {
      final res = await api.post('/api/v1/auth/login', body: {
        'email': TestFixtures.adminAEmail,
        'password': TestFixtures.password,
      });
      expect(res.status, HttpStatus.ok);
      expect(res.json?['accessToken'], isNotEmpty);
      expect(res.json?['refreshToken'], isNotEmpty);
      expect(res.json?['activeSchoolId'], isNotEmpty);
      expect(res.requestId, isNotEmpty);
    });

    test('logout revokes refresh token', () async {
      final login = await api.post('/api/v1/auth/login', body: {
        'email': TestFixtures.adminAEmail,
        'password': TestFixtures.password,
      });
      final refresh = login.json!['refreshToken'] as String;
      final access = login.json!['accessToken'] as String;

      final logout = await api.post('/api/v1/auth/logout', token: access, body: {
        'refreshToken': refresh,
      });
      expect(logout.status, HttpStatus.ok);

      final refreshRes = await api.post('/api/v1/auth/refresh', body: {
        'refreshToken': refresh,
      });
      expect(refreshRes.status, HttpStatus.unauthorized);
    });

    test('refresh token rotates session', () async {
      final login = await api.post('/api/v1/auth/login', body: {
        'email': TestFixtures.headmasterAEmail,
        'password': TestFixtures.password,
      });
      final refresh = login.json!['refreshToken'] as String;
      final rotated = await api.post('/api/v1/auth/refresh', body: {'refreshToken': refresh});
      expect(rotated.status, HttpStatus.ok);
      expect(rotated.json?['accessToken'], isNotEmpty);
    });

    test('password policy endpoint is available', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final policy = await api.get('/api/v1/auth/password-policy', token: token);
      expect(policy.status, HttpStatus.ok);
      expect(policy.json?['minLength'], greaterThanOrEqualTo(8));
    });

    test('lockout after repeated failures', () async {
      const email = 'lockout-test@dello.test';
      for (var i = 0; i < 6; i++) {
        await api.post('/api/v1/auth/login', body: {
          'email': email,
          'password': 'wrong-password',
        });
      }
      final locked = await api.post('/api/v1/auth/login', body: {
        'email': email,
        'password': 'wrong-password',
      });
      expect(locked.status, HttpStatus.unauthorized);
      expect(locked.json?['error'].toString().toLowerCase(), contains('locked'));
    });

    test('MFA login flow', () async {
      final token = await api.login(TestFixtures.mfaTestEmail);
      final enroll = await api.post('/api/v1/auth/mfa/enroll', token: token, body: {'method': 'totp'});
      expect(enroll.status, HttpStatus.ok);
      final secret = enroll.json!['secret'] as String;
      final verify = await api.post('/api/v1/auth/mfa/verify', token: token, body: {
        'code': generateTotpCode(secret: secret),
      });
      expect(verify.status, HttpStatus.ok);

      final mfaLogin = await api.post('/api/v1/auth/login', body: {
        'email': TestFixtures.mfaTestEmail,
        'password': TestFixtures.password,
        'mfaCode': generateTotpCode(secret: secret),
      });
      expect(mfaLogin.status, HttpStatus.ok);
      expect(mfaLogin.json?['accessToken'], isNotEmpty);
    });

    test('userId login bypass disabled', () async {
      final res = await api.post('/api/v1/auth/login', body: {'userId': 'usr-admin-a'});
      expect(res.status, HttpStatus.unauthorized);
    });
  });
}
