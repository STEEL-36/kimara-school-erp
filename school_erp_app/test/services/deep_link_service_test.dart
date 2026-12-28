import 'package:flutter_test/flutter_test.dart';
import 'package:school_erp_app/src/services/notifications/deep_link_service.dart';

void main() {
  test('parses custom scheme deep link path', () {
    expect(DeepLinkService.pathFromUri(Uri.parse('delloerp://app/login')), '/login');
  });

  test('parses https deep link path', () {
    expect(DeepLinkService.pathFromUri(Uri.parse('https://erp.dello.tz/parent')), '/parent');
  });
}
