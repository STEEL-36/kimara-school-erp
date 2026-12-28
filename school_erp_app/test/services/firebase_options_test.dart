import 'package:flutter_test/flutter_test.dart';
import 'package:school_erp_app/firebase_options.dart';

void main() {
  test('firebase options placeholder is detectable', () {
    expect(DefaultFirebaseOptions.isConfigured, isFalse);
  });
}
