import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:school_erp_server/src/services/school_branding_storage.dart';
import 'package:test/test.dart';

void main() {
  test('toPrintJpegBytes flattens transparent PNG onto white', () {
    final transparent = img.Image(width: 4, height: 4, numChannels: 4);
    img.fill(transparent, color: img.ColorRgba8(0, 0, 0, 0));
    img.fillRect(
      transparent,
      x1: 1,
      y1: 1,
      x2: 2,
      y2: 2,
      color: img.ColorRgba8(255, 0, 0, 255),
    );
    final png = Uint8List.fromList(img.encodePng(transparent));
    final storage = SchoolBrandingStorage(rootDirectory: Directory.systemTemp.path);

    final jpeg = storage.toPrintJpegBytes(StoredSchoolLogo(bytes: png, mimeType: 'image/png'));
    expect(jpeg, isNotNull);

    final decoded = img.decodeJpg(jpeg!);
    expect(decoded, isNotNull);
    final corner = decoded!.getPixel(0, 0);
    expect(corner.r, greaterThan(240));
    expect(corner.g, greaterThan(240));
    expect(corner.b, greaterThan(240));
    final red = decoded.getPixel(1, 1);
    expect(red.r, greaterThan(200));
    expect(red.g, lessThan(50));
    expect(red.b, lessThan(50));
  });
}
