import 'package:school_erp_server/src/utils/tanzanian_driving_license.dart';
import 'package:test/test.dart';

void main() {
  group('TanzanianDrivingLicense', () {
    test('accepts prefixed format', () {
      expect(TanzanianDrivingLicense.isValid('DL/TZ/12345678'), isTrue);
      expect(TanzanianDrivingLicense.isValid('DL/TZ/123456789'), isTrue);
    });

    test('normalizes plain digits to prefixed format', () {
      expect(TanzanianDrivingLicense.normalize('12345678'), 'DL/TZ/12345678');
      expect(TanzanianDrivingLicense.normalize('123456789'), 'DL/TZ/123456789');
    });

    test('rejects invalid lengths', () {
      expect(TanzanianDrivingLicense.isValid('DL/TZ/1234567'), isFalse);
      expect(TanzanianDrivingLicense.isValid('DL/TZ/1234567890'), isFalse);
    });

    test('throws for required invalid field', () {
      expect(
        () => TanzanianDrivingLicense.assertValidField('licenseNumber', '1234567', required: true),
        throwsArgumentError,
      );
    });
  });
}
