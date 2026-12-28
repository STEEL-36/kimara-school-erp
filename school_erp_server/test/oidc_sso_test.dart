import 'dart:convert';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/auth/oidc_sso_service.dart';
import 'package:test/test.dart';

void main() {
  group('OidcSsoService', () {
    test('builds authorize URL when configured and exchanges code via ID token', () async {
      final header = base64Url.encode(utf8.encode('{"alg":"RS256"}')).replaceAll('=', '');
      final payload = base64Url.encode(utf8.encode('{"email":"headmaster@kimara.tz","name":"Headmaster"}')).replaceAll('=', '');
      final fakeIdToken = '$header.$payload.sig';

      final env = DotEnv(includePlatformEnvironment: false)
        ..addAll({
          'OIDC_ENABLED': 'true',
          'OIDC_PROVIDER_NAME': 'Microsoft Entra ID',
          'OIDC_CLIENT_ID': 'erp-client-1',
          'OIDC_CLIENT_SECRET': 'erp-secret',
          'OIDC_AUTHORIZE_URL': 'https://idp.example.com/oauth2/authorize',
          'OIDC_TOKEN_URL': 'https://idp.example.com/oauth2/token',
          'OIDC_REDIRECT_URI': 'https://erp.example.com/sso/callback',
        });

      final sso = OidcSsoService(
        env,
        sender: ({required method, required uri, required headers, body}) async {
          expect(method, 'POST');
          expect(uri.toString(), 'https://idp.example.com/oauth2/token');
          expect(body, contains('code=auth-code-123'));
          return (statusCode: 200, body: jsonEncode({'id_token': fakeIdToken}));
        },
      );

      final cfg = sso.publicConfig(state: 'st-1');
      expect(cfg['enabled'], isTrue);
      expect(cfg['authorizeUrl'], contains('client_id=erp-client-1'));
      expect(cfg['authorizeUrl'], contains('state=st-1'));

      final result = await sso.exchangeCode(code: 'auth-code-123');
      expect(result.error, isNull);
      expect(result.email, 'headmaster@kimara.tz');
      expect(result.name, 'Headmaster');
    });
  });
}
