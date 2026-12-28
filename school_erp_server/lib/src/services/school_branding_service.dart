import 'dart:convert';
import 'dart:typed_data';

import 'package:school_erp_server/src/models/school_branding.dart';
import 'package:school_erp_server/src/models/school_document_branding.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/school_branding_storage.dart';
import 'package:school_erp_server/src/services/white_label_service.dart';

class SchoolBrandingService {
  SchoolBrandingService(this._repository, {SchoolBrandingStorage? storage})
      : _storage = storage ?? SchoolBrandingStorage(),
        _whiteLabelService = WhiteLabelService(_repository);

  final SchoolConfigRepository _repository;
  final SchoolBrandingStorage _storage;
  final WhiteLabelService _whiteLabelService;

  Future<SchoolBranding?> getBranding(String schoolId) async {
    final branding = await _repository.getBranding(schoolId);
    if (branding == null) return null;
    return _resolveStoredLogo(branding);
  }

  /// Restores logos from DB backups and clears stale logo URLs after volume loss.
  Future<void> repairStoredLogos() async {
    final schools = await _repository.listSchools();
    for (final school in schools) {
      final branding = await _repository.getBranding(school.id);
      if (branding != null) {
        await _resolveStoredLogo(branding);
        final source = await _storage.readLogo(school.id);
        if (source != null) {
          await _storage.regeneratePrintLogo(school.id);
          final jpeg = _storage.toPrintJpegBytes(source);
          if (jpeg != null) {
            await _repository.saveBranding(branding.copyWith(
              logoPrintBase64: base64Encode(jpeg),
              updatedAt: DateTime.now().toUtc().toIso8601String(),
            ));
          }
        }
      }
    }
  }

  Future<SchoolBranding> _resolveStoredLogo(SchoolBranding branding) async {
    if (branding.logoUrl.trim().isEmpty) return branding;
    await _ensureLogoOnDisk(branding.schoolId, branding);
    final onDisk = await _storage.readLogo(branding.schoolId);
    if (onDisk != null) return branding;
    final cleared = branding.copyWith(
      logoUrl: '',
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _repository.saveBranding(cleared);
    return cleared;
  }

  Future<SchoolBranding> saveBranding(String schoolId, Map<String, dynamic> body) {
    return _whiteLabelService.saveBranding(schoolId, body);
  }

  Future<SchoolBranding> uploadLogo(
    String schoolId, {
    required String fileName,
    required String mimeType,
    required String fileContent,
  }) async {
    final trimmed = fileContent.trim();
    if (trimmed.isEmpty) throw ArgumentError('Logo file content is required');
    if (trimmed.length > 3 * 1024 * 1024) {
      throw StateError('Logo file too large (max 2 MB)');
    }
    final normalizedMime = _normalizeMime(mimeType, fileName);
    if (!_allowedMimeTypes.contains(normalizedMime)) {
      throw StateError('Unsupported logo format. Use PNG or JPEG.');
    }

    final bytes = base64Decode(trimmed);
    if (bytes.isEmpty) throw ArgumentError('Logo file is empty');
    if (bytes.length > 2 * 1024 * 1024) {
      throw StateError('Logo file too large (max 2 MB)');
    }

    await _storage.saveLogo(schoolId, Uint8List.fromList(bytes), normalizedMime);
    final version = DateTime.now().millisecondsSinceEpoch;
    final logoUrl = '${SchoolBrandingStorage.logoApiPath(schoolId)}?v=$version';
    final sourceLogo = await _storage.readLogo(schoolId);
    final backupB64 = sourceLogo != null
        ? base64Encode(_storage.toPrintJpegBytes(sourceLogo) ?? sourceLogo.bytes)
        : null;
    return _whiteLabelService.saveBranding(schoolId, {
      'logoUrl': logoUrl,
      if (backupB64 != null) 'logoPrintBase64': backupB64,
    });
  }

  Future<SchoolBranding> removeLogo(String schoolId) async {
    await _storage.deleteLogo(schoolId);
    return _whiteLabelService.saveBranding(schoolId, {'logoUrl': '', 'logoPrintBase64': ''});
  }

  Future<StoredSchoolLogo?> readLogoBytes(String schoolId) async {
    final branding = await _repository.getBranding(schoolId);
    await _ensureLogoOnDisk(schoolId, branding);
    return _storage.readLogo(schoolId);
  }

  Future<ExportLetterhead> buildLetterhead(String schoolId, {String fallbackName = Institution.genericSchoolFallback}) async {
    final ctx = await buildDocumentExportContext(schoolId, fallbackName: fallbackName);
    return ctx.letterhead;
  }

  Future<DocumentExportContext> buildDocumentExportContext(
    String schoolId, {
    String fallbackName = Institution.genericSchoolFallback,
  }) async {
    final school = await _repository.getSchool(schoolId);
    final branding = await _repository.getBranding(schoolId);
    final documents = branding?.documentBranding ?? SchoolDocumentBranding.defaults();
    await _ensureLogoOnDisk(schoolId, branding);
    final logo = await _storage.readLogo(schoolId);
    final jpegBytes = documents.showLogoOnDocuments ? _storage.toPrintJpegBytes(logo) : null;
    final letterhead = ExportLetterhead.fromMaps(
      school: school?.toJson(),
      branding: branding?.toJson(),
      fallbackName: fallbackName,
      logoBytes: jpegBytes,
      logoMimeType: jpegBytes != null ? 'image/jpeg' : null,
      letterheadAddressOverride:
          documents.letterheadAddress.trim().isEmpty ? null : documents.letterheadAddress.trim(),
      registrationNumberOverride:
          documents.registrationNumber.trim().isEmpty ? null : documents.registrationNumber.trim(),
    );
    return DocumentExportContext(letterhead: letterhead, documents: documents);
  }

  Future<void> _ensureLogoOnDisk(String schoolId, SchoolBranding? branding) async {
    if (branding == null || branding.logoUrl.trim().isEmpty) return;
    final onDisk = await _storage.readLogo(schoolId);
    if (onDisk != null) return;
    final backup = branding.logoPrintBase64.trim();
    if (backup.isEmpty) return;
    try {
      final jpeg = base64Decode(backup);
      if (jpeg.isEmpty) return;
      await _storage.restoreFromPrintJpeg(schoolId, Uint8List.fromList(jpeg));
    } catch (_) {
      // Ignore corrupt backup; user can re-upload.
    }
  }

  static const _allowedMimeTypes = {'image/png', 'image/jpeg', 'image/jpg'};

  static String _normalizeMime(String mimeType, String fileName) {
    final mime = mimeType.trim().toLowerCase();
    if (_allowedMimeTypes.contains(mime)) return mime == 'image/jpg' ? 'image/jpeg' : mime;
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.png')) return 'image/png';
    return mime;
  }
}

class DocumentExportContext {
  const DocumentExportContext({required this.letterhead, required this.documents});

  final ExportLetterhead letterhead;
  final SchoolDocumentBranding documents;
}
