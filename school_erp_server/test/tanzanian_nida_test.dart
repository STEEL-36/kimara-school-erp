import 'package:school_erp_server/src/utils/tanzanian_nida.dart';
import 'package:test/test.dart';

void main() {
  group('TanzanianNida', () {
    test('accepts dashed 20-digit NIN', () {
      expect(TanzanianNida.isValid('19850315-00001-00001-12'), isTrue);
      expect(TanzanianNida.format('19850315-00001-00001-12'), '19850315-00001-00001-12');
    });

    test('accepts continuous 20-digit NIN', () {
      expect(TanzanianNida.isValid('19760517372270000217'), isTrue);
      expect(TanzanianNida.format('19760517372270000217'), '19760517-37227-00002-17');
    });

    test('rejects wrong length', () {
      expect(TanzanianNida.isValid('19850315-00001-00001-1'), isFalse);
      expect(() => TanzanianNida.assertValidField('nidaNumber', '123'), throwsArgumentError);
    });

    test('allows empty optional values', () {
      expect(TanzanianNida.isValid(null), isTrue);
      expect(TanzanianNida.isValid(''), isTrue);
      expect(() => TanzanianNida.assertValidField('nidaNumber', ''), returnsNormally);
    });
  });
}
