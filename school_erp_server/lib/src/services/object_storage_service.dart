import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dotenv/dotenv.dart';

class StoredObjectMetadata {
  const StoredObjectMetadata({
    required this.provider,
    required this.objectKey,
    required this.sha256Hex,
    required this.contentType,
    required this.byteSize,
  });

  final String provider; // S3 | LOCAL | INLINE
  final String objectKey;
  final String sha256Hex;
  final String contentType;
  final int byteSize;

  Map<String, dynamic> toJson() => {
        'provider': provider,
        'objectKey': objectKey,
        'sha256Hex': sha256Hex,
        'contentType': contentType,
        'byteSize': byteSize,
      };
}

/// Validates document payloads and persists blobs to S3-compatible object storage
/// (AWS SigV4) when configured, or local storage directory / inline DB fallback.
class ObjectStorageService {
  ObjectStorageService(DotEnv env)
      : _s3Endpoint = (env['S3_ENDPOINT'] ?? '').trim(),
        _s3Bucket = (env['S3_BUCKET'] ?? '').trim(),
        _s3Region = (env['S3_REGION'] ?? 'us-east-1').trim(),
        _s3AccessKey = (env['S3_ACCESS_KEY'] ?? '').trim(),
        _s3SecretKey = (env['S3_SECRET_KEY'] ?? '').trim(),
        _localDir = (env['UPLOAD_STORAGE_DIR'] ?? '').trim();

  final String _s3Endpoint;
  final String _s3Bucket;
  final String _s3Region;
  final String _s3AccessKey;
  final String _s3SecretKey;
  final String _localDir;

  static const int maxBytes = 5 * 1024 * 1024;

  bool get isS3Configured =>
      _s3Endpoint.isNotEmpty &&
      _s3Bucket.isNotEmpty &&
      _s3AccessKey.isNotEmpty &&
      _s3SecretKey.isNotEmpty;

  /// Decodes base64 upload content, rejects unsafe payloads (executables, scripts, SVG XSS),
  /// and verifies byte limits.
  Uint8List decodeAndValidate({
    required String base64OrDataUri,
    required String fileName,
  }) {
    final raw = base64OrDataUri.contains(',')
        ? base64OrDataUri.substring(base64OrDataUri.indexOf(',') + 1)
        : base64OrDataUri;
    final bytes = base64Decode(raw.trim());
    if (bytes.isEmpty) throw ArgumentError('Uploaded document cannot be empty');
    if (bytes.length > maxBytes) {
      throw StateError('File too large (max 5 MB)');
    }
    _assertSafeMagicBytes(bytes, fileName);
    return bytes;
  }

  Future<StoredObjectMetadata> storeDocument({
    required String schoolId,
    required String objectKey,
    required String base64Content,
    required String fileName,
    String? mimeType,
  }) async {
    final bytes = decodeAndValidate(base64OrDataUri: base64Content, fileName: fileName);
    final digest = sha256.convert(bytes).toString();
    final contentType = (mimeType ?? '').trim().isNotEmpty
        ? mimeType!.trim()
        : _inferMimeType(fileName);
    final safeKey = _sanitizeObjectKey('$schoolId/$objectKey');

    if (isS3Configured) {
      await _putS3Object(key: safeKey, bytes: bytes, contentType: contentType, payloadHash: digest);
      return StoredObjectMetadata(
        provider: 'S3',
        objectKey: safeKey,
        sha256Hex: digest,
        contentType: contentType,
        byteSize: bytes.length,
      );
    }

    if (_localDir.isNotEmpty) {
      final file = File('$_localDir${Platform.pathSeparator}$safeKey');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      return StoredObjectMetadata(
        provider: 'LOCAL',
        objectKey: safeKey,
        sha256Hex: digest,
        contentType: contentType,
        byteSize: bytes.length,
      );
    }

    return StoredObjectMetadata(
      provider: 'INLINE',
      objectKey: safeKey,
      sha256Hex: digest,
      contentType: contentType,
      byteSize: bytes.length,
    );
  }

  Future<void> _putS3Object({
    required String key,
    required Uint8List bytes,
    required String contentType,
    required String payloadHash,
  }) async {
    final base = _s3Endpoint.endsWith('/') ? _s3Endpoint.substring(0, _s3Endpoint.length - 1) : _s3Endpoint;
    final uri = Uri.parse('$base/$_s3Bucket/$key');
    final now = DateTime.now().toUtc();
    final amzDate = _formatAmzDate(now);
    final dateStamp = amzDate.substring(0, 8);
    final hostHeader = uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;

    final canonicalHeaders = 'content-type:$contentType\nhost:$hostHeader\nx-amz-content-sha256:$payloadHash\nx-amz-date:$amzDate\n';
    const signedHeaders = 'content-type;host;x-amz-content-sha256;x-amz-date';
    final canonicalRequest = 'PUT\n${uri.path}\n\n$canonicalHeaders\n$signedHeaders\n$payloadHash';
    final credentialScope = '$dateStamp/$_s3Region/s3/aws4_request';
    final stringToSign = 'AWS4-HMAC-SHA256\n$amzDate\n$credentialScope\n${sha256.convert(utf8.encode(canonicalRequest))}';

    final signingKey = _deriveSigningKey(_s3SecretKey, dateStamp, _s3Region, 's3');
    final signature = Hmac(sha256, signingKey).convert(utf8.encode(stringToSign)).toString();
    final authHeader = 'AWS4-HMAC-SHA256 Credential=$_s3AccessKey/$credentialScope, SignedHeaders=$signedHeaders, Signature=$signature';

    final client = HttpClient();
    try {
      final req = await client.putUrl(uri);
      req.headers.set('content-type', contentType);
      req.headers.set('host', hostHeader);
      req.headers.set('x-amz-content-sha256', payloadHash);
      req.headers.set('x-amz-date', amzDate);
      req.headers.set('authorization', authHeader);
      req.add(bytes);
      final resp = await req.close();
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        final body = await resp.transform(utf8.decoder).join();
        throw HttpException('S3 upload failed (${resp.statusCode}): $body', uri: uri);
      }
    } finally {
      client.close(force: true);
    }
  }

  static void _assertSafeMagicBytes(Uint8List bytes, String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.exe') ||
        lower.endsWith('.bat') ||
        lower.endsWith('.sh') ||
        lower.endsWith('.js') ||
        lower.endsWith('.html') ||
        lower.endsWith('.svg')) {
      throw ArgumentError('Unsupported or unsafe file extension: $fileName');
    }
    if (bytes.length >= 2 && bytes[0] == 0x4D && bytes[1] == 0x5A) {
      throw ArgumentError('Executable binaries are not permitted');
    }
    if (bytes.length >= 4 && bytes[0] == 0x7F && bytes[1] == 0x45 && bytes[2] == 0x4C && bytes[3] == 0x46) {
      throw ArgumentError('Executable ELF binaries are not permitted');
    }
    final headText = utf8.decode(bytes.sublist(0, bytes.length > 128 ? 128 : bytes.length), allowMalformed: true).toLowerCase();
    if (headText.contains('<script') || headText.trimLeft().startsWith('<svg') || headText.trimLeft().startsWith('#!/')) {
      throw ArgumentError('Script or active markup content is not allowed in uploads');
    }
  }

  static String _sanitizeObjectKey(String raw) =>
      raw.replaceAll(RegExp(r'\.\.+'), '').replaceAll(RegExp(r'[^a-zA-Z0-9/_\-.]'), '_');

  static String _inferMimeType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'application/octet-stream';
  }

  static String _formatAmzDate(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}${two(dt.month)}${two(dt.day)}T${two(dt.hour)}${two(dt.minute)}${two(dt.second)}Z';
  }

  static List<int> _deriveSigningKey(String key, String dateStamp, String region, String service) {
    final kDate = Hmac(sha256, utf8.encode('AWS4$key')).convert(utf8.encode(dateStamp)).bytes;
    final kRegion = Hmac(sha256, kDate).convert(utf8.encode(region)).bytes;
    final kService = Hmac(sha256, kRegion).convert(utf8.encode(service)).bytes;
    return Hmac(sha256, kService).convert(utf8.encode('aws4_request')).bytes;
  }
}
