import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:school_erp_server/src/storage/object_storage.dart';

/// Persists school logo files via [ObjectStorage] (local disk or S3-compatible bucket).
class SchoolBrandingStorage {
  SchoolBrandingStorage({String? rootDirectory, ObjectStorage? objectStorage})
      : _root = rootDirectory ?? _defaultRoot(),
        _objectStorage = objectStorage ?? LocalFileObjectStorage(rootDirectory ?? _defaultRoot());

  final String _root;
  final ObjectStorage _objectStorage;

  static String _defaultRoot() {
    final fromEnv = Platform.environment['BRANDING_STORAGE_DIR']?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return '${Directory.current.path}${Platform.pathSeparator}data${Platform.pathSeparator}branding';
  }

  static String logoApiPath(String schoolId) => '/api/v1/schools/$schoolId/branding/logo';

  Directory _schoolDir(String schoolId) => Directory('$_root${Platform.pathSeparator}$schoolId');

  Future<void> saveLogo(String schoolId, Uint8List bytes, String mimeType) async {
    final dir = _schoolDir(schoolId);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    for (final existing in dir.listSync(followLinks: false)) {
      if (existing is File && existing.path.contains('logo.')) {
        existing.deleteSync();
      }
    }
    final ext = _extensionForMime(mimeType);
    final file = File('${dir.path}${Platform.pathSeparator}logo.$ext');
    await file.writeAsBytes(bytes, flush: true);
    await _objectStorage.putObject('$schoolId/logo.$ext', bytes, contentType: mimeType);
    await _writePrintJpeg(dir, schoolId, bytes);
  }

  Future<void> _writePrintJpeg(Directory dir, String schoolId, Uint8List bytes) async {
    try {
      final jpeg = _encodePrintJpeg(bytes);
      if (jpeg == null) return;
      final printFile = File('${dir.path}${Platform.pathSeparator}logo_print.jpg');
      await printFile.writeAsBytes(jpeg, flush: true);
      await _objectStorage.putObject('$schoolId/logo_print.jpg', jpeg, contentType: 'image/jpeg');
    } catch (_) {
      // Keep original logo even if print conversion fails.
    }
  }

  Future<StoredSchoolLogo?> readLogo(String schoolId) async {
    final dir = _schoolDir(schoolId);
    if (dir.existsSync()) {
      for (final entry in dir.listSync(followLinks: false)) {
        if (entry is! File) continue;
        final name = entry.uri.pathSegments.last;
        if (!name.startsWith('logo.') || name == 'logo_print.jpg') continue;
        final bytes = await entry.readAsBytes();
        if (bytes.isNotEmpty) {
          return StoredSchoolLogo(bytes: bytes, mimeType: _mimeForExtension(name.split('.').last));
        }
      }
    }
    if (_objectStorage is! LocalFileObjectStorage) {
      for (final ext in const ['png', 'jpg', 'webp']) {
        final bytes = await _objectStorage.getObject('$schoolId/logo.$ext');
        if (bytes != null && bytes.isNotEmpty) {
          return StoredSchoolLogo(bytes: bytes, mimeType: _mimeForExtension(ext));
        }
      }
    }
    return null;
  }

  Future<StoredSchoolLogo?> readPrintLogo(String schoolId) async {
    final file = File('${_schoolDir(schoolId).path}${Platform.pathSeparator}logo_print.jpg');
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      if (bytes.isNotEmpty) return StoredSchoolLogo(bytes: bytes, mimeType: 'image/jpeg');
    }
    if (_objectStorage is! LocalFileObjectStorage) {
      final remote = await _objectStorage.getObject('$schoolId/logo_print.jpg');
      if (remote != null && remote.isNotEmpty) {
        return StoredSchoolLogo(bytes: remote, mimeType: 'image/jpeg');
      }
    }
    return readLogo(schoolId);
  }

  Future<void> deleteLogo(String schoolId) async {
    final dir = _schoolDir(schoolId);
    if (dir.existsSync()) {
      for (final entry in dir.listSync(followLinks: false)) {
        if (entry is File && entry.uri.pathSegments.last.startsWith('logo')) {
          entry.deleteSync();
        }
      }
    }
    for (final key in [
      '$schoolId/logo.png',
      '$schoolId/logo.jpg',
      '$schoolId/logo.webp',
      '$schoolId/logo_print.jpg',
    ]) {
      await _objectStorage.deleteObject(key);
    }
  }

  /// Restores logo files from a DB backup after volume loss.
  Future<void> restoreFromPrintJpeg(String schoolId, Uint8List jpeg) async {
    final dir = _schoolDir(schoolId);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final printFile = File('${dir.path}${Platform.pathSeparator}logo_print.jpg');
    final displayFile = File('${dir.path}${Platform.pathSeparator}logo.jpg');
    await printFile.writeAsBytes(jpeg, flush: true);
    await displayFile.writeAsBytes(jpeg, flush: true);
    await _objectStorage.putObject('$schoolId/logo_print.jpg', jpeg, contentType: 'image/jpeg');
    await _objectStorage.putObject('$schoolId/logo.jpg', jpeg, contentType: 'image/jpeg');
  }

  /// Rebuilds the cached print JPEG from the original logo (e.g. after conversion fixes).
  Future<void> regeneratePrintLogo(String schoolId) async {
    final logo = await readLogo(schoolId);
    if (logo == null) return;
    await _writePrintJpeg(_schoolDir(schoolId), schoolId, logo.bytes);
  }

  /// JPEG bytes suitable for PDF embedding (converts PNG/WebP when needed).
  Uint8List? toPrintJpegBytes(StoredSchoolLogo? logo) {
    if (logo == null || logo.bytes.isEmpty) return null;
    if (logo.isJpeg && !_jpegHasAlpha(logo.bytes)) return logo.bytes;
    return _encodePrintJpeg(logo.bytes);
  }

  static bool _jpegHasAlpha(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    return decoded != null && decoded.hasAlpha;
  }

  static Uint8List? _encodePrintJpeg(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final flattened = _flattenOnWhite(decoded);
    return Uint8List.fromList(img.encodeJpg(flattened, quality: 90));
  }

  /// Transparent PNG/WebP logos are composited onto white for print/PDF output.
  static img.Image _flattenOnWhite(img.Image source) {
    final canvas = img.Image(width: source.width, height: source.height);
    img.fill(canvas, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(canvas, source);
    return canvas;
  }

  static String _extensionForMime(String mimeType) {
    return switch (mimeType.toLowerCase()) {
      'image/jpeg' || 'image/jpg' => 'jpg',
      'image/webp' => 'webp',
      _ => 'png',
    };
  }

  static String _mimeForExtension(String ext) {
    return switch (ext.toLowerCase()) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'webp' => 'image/webp',
      _ => 'image/png',
    };
  }
}

class StoredSchoolLogo {
  const StoredSchoolLogo({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;

  bool get isJpeg => mimeType == 'image/jpeg' || mimeType == 'image/jpg';
  bool get isPng => mimeType == 'image/png';
}
