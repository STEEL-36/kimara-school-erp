import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dotenv/dotenv.dart';

/// Abstraction for storing binary assets locally or on S3-compatible object storage.
abstract class ObjectStorage {
  Future<void> putObject(String key, Uint8List bytes, {String contentType = 'application/octet-stream'});
  Future<Uint8List?> getObject(String key);
  Future<void> deleteObject(String key);
  Future<bool> exists(String key);
  String? signedGetUrl(String key, {Duration expiresIn = const Duration(minutes: 15)});

  static ObjectStorage fromEnv(DotEnv env, {String? localRoot}) {
    final provider = (env['OBJECT_STORAGE_PROVIDER'] ?? '').trim().toLowerCase();
    final endpoint = (env['S3_ENDPOINT'] ?? '').trim();
    final bucket = (env['S3_BUCKET'] ?? '').trim();
    final accessKey = (env['S3_ACCESS_KEY'] ?? '').trim();
    final secretKey = (env['S3_SECRET_KEY'] ?? '').trim();
    if (provider == 's3' || (bucket.isNotEmpty && accessKey.isNotEmpty && secretKey.isNotEmpty)) {
      return S3ObjectStorage(
        endpoint: endpoint.isEmpty ? 'https://s3.amazonaws.com' : endpoint,
        bucket: bucket,
        region: (env['S3_REGION'] ?? 'us-east-1').trim(),
        accessKey: accessKey,
        secretKey: secretKey,
        usePathStyle: (env['S3_USE_PATH_STYLE'] ?? 'true').toLowerCase() == 'true',
      );
    }
    return LocalFileObjectStorage(localRoot ?? _defaultLocalRoot(env));
  }

  static String _defaultLocalRoot(DotEnv env) {
    final fromEnv = env['BRANDING_STORAGE_DIR']?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return '${Directory.current.path}${Platform.pathSeparator}data${Platform.pathSeparator}branding';
  }
}

/// Local filesystem implementation of [ObjectStorage].
class LocalFileObjectStorage implements ObjectStorage {
  LocalFileObjectStorage(this.rootDirectory);

  final String rootDirectory;

  File _fileFor(String key) {
    final safe = key.replaceAll('..', '').replaceAll('\\', '/');
    final parts = safe.split('/').where((p) => p.isNotEmpty).join(Platform.pathSeparator);
    return File('$rootDirectory${Platform.pathSeparator}$parts');
  }

  @override
  Future<void> putObject(String key, Uint8List bytes, {String contentType = 'application/octet-stream'}) async {
    final file = _fileFor(key);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }

  @override
  Future<Uint8List?> getObject(String key) async {
    final file = _fileFor(key);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    return bytes.isEmpty ? null : bytes;
  }

  @override
  Future<void> deleteObject(String key) async {
    final file = _fileFor(key);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<bool> exists(String key) => _fileFor(key).exists();

  @override
  String? signedGetUrl(String key, {Duration expiresIn = const Duration(minutes: 15)}) => null;
}

typedef ObjectStorageHttpSender = Future<({int statusCode, Uint8List body})> Function({
  required String method,
  required Uri uri,
  required Map<String, String> headers,
  Uint8List? body,
});

/// S3 / MinIO / Cloudflare R2 object storage adapter using AWS Signature V4.
class S3ObjectStorage implements ObjectStorage {
  S3ObjectStorage({
    required this.endpoint,
    required this.bucket,
    required this.region,
    required this.accessKey,
    required this.secretKey,
    this.usePathStyle = true,
    ObjectStorageHttpSender? sender,
  }) : _sender = sender ?? _defaultSender;

  final String endpoint;
  final String bucket;
  final String region;
  final String accessKey;
  final String secretKey;
  final bool usePathStyle;
  final ObjectStorageHttpSender _sender;

  static Future<({int statusCode, Uint8List body})> _defaultSender({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    Uint8List? body,
  }) async {
    final client = HttpClient();
    try {
      final req = await client.openUrl(method, uri);
      headers.forEach(req.headers.set);
      if (body != null && body.isNotEmpty) {
        req.add(body);
      }
      final res = await req.close();
      final builder = BytesBuilder(copy: false);
      await for (final chunk in res) {
        builder.add(chunk);
      }
      return (statusCode: res.statusCode, body: builder.takeBytes());
    } finally {
      client.close(force: true);
    }
  }

  Uri _objectUri(String key, {Map<String, String>? queryParameters}) {
    final base = Uri.parse(endpoint.endsWith('/') ? endpoint.substring(0, endpoint.length - 1) : endpoint);
    final cleanKey = key.startsWith('/') ? key.substring(1) : key;
    if (usePathStyle) {
      return base.replace(
        path: '${base.path}/$bucket/$cleanKey'.replaceAll('//', '/'),
        queryParameters: queryParameters,
      );
    }
    return base.replace(
      host: '$bucket.${base.host}',
      path: '${base.path}/$cleanKey'.replaceAll('//', '/'),
      queryParameters: queryParameters,
    );
  }

  @override
  Future<void> putObject(String key, Uint8List bytes, {String contentType = 'application/octet-stream'}) async {
    final uri = _objectUri(key);
    final headers = _signHeaders(
      method: 'PUT',
      uri: uri,
      payload: bytes,
      extraHeaders: {'content-type': contentType},
    );
    final res = await _sender(method: 'PUT', uri: uri, headers: headers, body: bytes);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StateError('S3 PUT $key failed with status ${res.statusCode}');
    }
  }

  @override
  Future<Uint8List?> getObject(String key) async {
    final uri = _objectUri(key);
    final headers = _signHeaders(method: 'GET', uri: uri, payload: Uint8List(0));
    final res = await _sender(method: 'GET', uri: uri, headers: headers);
    if (res.statusCode == 404) return null;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StateError('S3 GET $key failed with status ${res.statusCode}');
    }
    return res.body.isEmpty ? null : res.body;
  }

  @override
  Future<void> deleteObject(String key) async {
    final uri = _objectUri(key);
    final headers = _signHeaders(method: 'DELETE', uri: uri, payload: Uint8List(0));
    final res = await _sender(method: 'DELETE', uri: uri, headers: headers);
    if (res.statusCode != 404 && (res.statusCode < 200 || res.statusCode >= 300)) {
      throw StateError('S3 DELETE $key failed with status ${res.statusCode}');
    }
  }

  @override
  Future<bool> exists(String key) async {
    final uri = _objectUri(key);
    final headers = _signHeaders(method: 'HEAD', uri: uri, payload: Uint8List(0));
    final res = await _sender(method: 'HEAD', uri: uri, headers: headers);
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  @override
  String? signedGetUrl(String key, {Duration expiresIn = const Duration(minutes: 15)}) {
    final now = DateTime.now().toUtc();
    final dateStamp = _dateStamp(now);
    final amzDate = _amzDate(now);
    final scope = '$dateStamp/$region/s3/aws4_request';
    final baseUri = _objectUri(key);
    final hostHeader = baseUri.hasPort ? '${baseUri.host}:${baseUri.port}' : baseUri.host;

    final query = <String, String>{
      'X-Amz-Algorithm': 'AWS4-HMAC-SHA256',
      'X-Amz-Credential': '$accessKey/$scope',
      'X-Amz-Date': amzDate,
      'X-Amz-Expires': '${expiresIn.inSeconds.clamp(1, 604800)}',
      'X-Amz-SignedHeaders': 'host',
    };
    final sortedKeys = query.keys.toList()..sort();
    final canonicalQuery = sortedKeys
        .map((k) => '${Uri.encodeQueryComponent(k)}=${Uri.encodeQueryComponent(query[k]!)}')
        .join('&');
    final canonicalRequest = [
      'GET',
      baseUri.path,
      canonicalQuery,
      'host:$hostHeader\n',
      'host',
      'UNSIGNED-PAYLOAD',
    ].join('\n');
    final stringToSign = [
      'AWS4-HMAC-SHA256',
      amzDate,
      scope,
      sha256.convert(utf8.encode(canonicalRequest)).toString(),
    ].join('\n');
    final signature = _hmacHex(_signingKey(dateStamp), stringToSign);
    return '${baseUri.origin}${baseUri.path}?$canonicalQuery&X-Amz-Signature=$signature';
  }

  Map<String, String> _signHeaders({
    required String method,
    required Uri uri,
    required Uint8List payload,
    Map<String, String> extraHeaders = const {},
  }) {
    final now = DateTime.now().toUtc();
    final dateStamp = _dateStamp(now);
    final amzDate = _amzDate(now);
    final payloadHash = sha256.convert(payload).toString();
    final hostHeader = uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;

    final allHeaders = <String, String>{
      'host': hostHeader,
      'x-amz-content-sha256': payloadHash,
      'x-amz-date': amzDate,
      for (final e in extraHeaders.entries) e.key.toLowerCase(): e.value,
    };
    final sortedHeaderNames = allHeaders.keys.toList()..sort();
    final canonicalHeaders = sortedHeaderNames.map((k) => '$k:${allHeaders[k]!.trim()}\n').join();
    final signedHeaders = sortedHeaderNames.join(';');

    final canonicalRequest = [
      method.toUpperCase(),
      uri.path,
      uri.query,
      canonicalHeaders,
      signedHeaders,
      payloadHash,
    ].join('\n');

    final scope = '$dateStamp/$region/s3/aws4_request';
    final stringToSign = [
      'AWS4-HMAC-SHA256',
      amzDate,
      scope,
      sha256.convert(utf8.encode(canonicalRequest)).toString(),
    ].join('\n');
    final signature = _hmacHex(_signingKey(dateStamp), stringToSign);

    return {
      ...allHeaders,
      'authorization': 'AWS4-HMAC-SHA256 Credential=$accessKey/$scope, SignedHeaders=$signedHeaders, Signature=$signature',
    };
  }

  List<int> _signingKey(String dateStamp) {
    final kDate = Hmac(sha256, utf8.encode('AWS4$secretKey')).convert(utf8.encode(dateStamp)).bytes;
    final kRegion = Hmac(sha256, kDate).convert(utf8.encode(region)).bytes;
    final kService = Hmac(sha256, kRegion).convert(utf8.encode('s3')).bytes;
    return Hmac(sha256, kService).convert(utf8.encode('aws4_request')).bytes;
  }

  String _hmacHex(List<int> key, String data) => Hmac(sha256, key).convert(utf8.encode(data)).toString();

  String _dateStamp(DateTime utc) =>
      '${utc.year.toString().padLeft(4, '0')}${utc.month.toString().padLeft(2, '0')}${utc.day.toString().padLeft(2, '0')}';

  String _amzDate(DateTime utc) =>
      '${_dateStamp(utc)}T${utc.hour.toString().padLeft(2, '0')}${utc.minute.toString().padLeft(2, '0')}${utc.second.toString().padLeft(2, '0')}Z';
}
