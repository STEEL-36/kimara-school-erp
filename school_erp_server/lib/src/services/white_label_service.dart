import 'package:school_erp_server/src/models/deployment_type.dart';
import 'package:school_erp_server/src/models/school_branding.dart';
import 'package:school_erp_server/src/models/school_document_branding.dart';
import 'package:school_erp_server/src/models/school_config.dart';
import 'package:school_erp_server/src/models/school_deployment.dart';
import 'package:school_erp_server/src/models/school_domain.dart';
import 'package:school_erp_server/src/models/school_theme.dart';
import 'package:school_erp_server/src/models/white_label_configuration.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';

class TenantResolutionService {
  TenantResolutionService(this._repository);

  final SchoolConfigRepository _repository;

  /// Resolves tenant from Host header or explicit hostname (erp.stmary.ac.tz → school).
  Future<Map<String, dynamic>?> resolveByHostname(String hostname) async {
    final normalized = _normalizeHost(hostname);
    if (normalized.isEmpty) return null;

    if (_isLocalOrLanHost(normalized)) {
      return _defaultSchoolResolution(normalized);
    }

    final domain = await _repository.findDomainByHostname(normalized);
    if (domain != null) {
      return _buildResolution(domain.schoolId, matchedHost: normalized);
    }

    // Fallback: match branding.domain field
    final schools = await _repository.listSchools(activeOnly: true);
    for (final school in schools) {
      final branding = await _repository.getBranding(school.id);
      final brandHost = _normalizeHost(branding?.domain ?? '');
      if (brandHost.isNotEmpty && brandHost == normalized) {
        return _buildResolution(school.id, matchedHost: normalized);
      }
    }
    return null;
  }

  /// Localhost / LAN is the platform portal (KIMARA), not a school tenant.
  /// School branding applies only via custom domain or an authenticated school session.
  Future<Map<String, dynamic>?> _defaultSchoolResolution(String matchedHost) async {
    return null;
  }

  static bool _isLocalOrLanHost(String host) {
    if (host == 'localhost' || host == '127.0.0.1' || host == '[::1]') return true;
    final parts = host.split('.');
    if (parts.length != 4) return false;
    final octets = parts.map(int.tryParse).toList();
    if (octets.any((o) => o == null || o < 0 || o > 255)) return false;
    final a = octets[0]!;
    final b = octets[1]!;
    if (a == 10) return true;
    if (a == 172 && b >= 16 && b <= 31) return true;
    if (a == 192 && b == 168) return true;
    return false;
  }

  Future<Map<String, dynamic>> _buildResolution(String schoolId, {required String matchedHost}) async {
    final whiteLabel = WhiteLabelService(_repository);
    final config = await whiteLabel.getConfiguration(schoolId);
    final school = await _repository.getSchool(schoolId);
    return {
      'schoolId': schoolId,
      'hostname': matchedHost,
      'schoolName': school?.name ?? config.branding?.schoolName ?? '',
      'whiteLabel': config.toJson(),
    };
  }

  static String _normalizeHost(String raw) {
    var host = raw.trim().toLowerCase();
    if (host.contains('://')) {
      host = Uri.tryParse(host)?.host ?? host;
    }
    final colon = host.indexOf(':');
    if (colon > 0) host = host.substring(0, colon);
    if (host.startsWith('www.')) host = host.substring(4);
    return host;
  }
}

class WhiteLabelService {
  WhiteLabelService(this._repository);

  final SchoolConfigRepository _repository;

  Future<WhiteLabelConfiguration> getConfiguration(String schoolId) async {
    return WhiteLabelConfiguration(
      schoolId: schoolId,
      branding: await _repository.getBranding(schoolId),
      theme: await _repository.getTheme(schoolId),
      deployment: await _repository.getDeployment(schoolId),
      domains: await _repository.listDomains(schoolId),
    );
  }

  Future<SchoolBranding> saveBranding(String schoolId, Map<String, dynamic> body) async {
    final existing = await _repository.getBranding(schoolId);
    final now = DateTime.now().toUtc().toIso8601String();
    final school = await _repository.getSchool(schoolId);

    String? primaryColor = body['primaryColor'] as String?;
    String? secondaryColor = body['secondaryColor'] as String?;
    if (primaryColor != null) {
      primaryColor = _normalizeBrandHex(primaryColor);
      if (!_isValidBrandHex(primaryColor)) {
        throw ArgumentError('primaryColor must be a valid hex color (e.g. #2563EB)');
      }
    }
    if (secondaryColor != null) {
      secondaryColor = _normalizeBrandHex(secondaryColor);
      if (!_isValidBrandHex(secondaryColor)) {
        throw ArgumentError('secondaryColor must be a valid hex color (e.g. #1E40AF)');
      }
    }

    SchoolDocumentBranding? documentBranding;
    if (body['documentBranding'] is Map) {
      documentBranding = SchoolDocumentBranding.fromJson(
        Map<String, dynamic>.from(body['documentBranding'] as Map),
      );
    }

    final branding = (existing ?? SchoolBranding(
          id: 'brand-$schoolId',
          schoolId: schoolId,
          schoolName: school?.name ?? '',
          createdAt: now,
        ))
        .copyWith(
          schoolName: body['schoolName'] as String? ?? existing?.schoolName ?? school?.name,
          shortName: body['shortName'] as String?,
          logoUrl: body['logo'] as String? ?? body['logoUrl'] as String?,
          logoPrintBase64: body.containsKey('logoPrintBase64')
              ? body['logoPrintBase64'] as String? ?? ''
              : existing?.logoPrintBase64,
          faviconUrl: body['favicon'] as String? ?? body['faviconUrl'] as String?,
          primaryColor: primaryColor ?? body['primaryColor'] as String?,
          secondaryColor: secondaryColor ?? body['secondaryColor'] as String?,
          appName: body['appName'] as String?,
          appShortName: body['appShortName'] as String?,
          domain: body['domain'] as String?,
          emailFromName: body['emailFromName'] as String?,
          emailAddress: body['emailAddress'] as String?,
          smsSenderId: body['smsSenderId'] as String?,
          supportPhone: body['supportPhone'] as String?,
          supportEmail: body['supportEmail'] as String?,
          privacyPolicyUrl: body['privacyPolicyUrl'] as String?,
          termsUrl: body['termsUrl'] as String?,
          documentBranding: documentBranding,
          updatedAt: now,
        );
    await _repository.saveBranding(branding);

    final domainHost = branding.domain.trim();
    if (domainHost.isNotEmpty) {
      await _upsertPrimaryDomain(schoolId, domainHost, now);
    }
    return branding;
  }

  Future<SchoolTheme> saveTheme(String schoolId, Map<String, dynamic> body) async {
    final existing = await _repository.getTheme(schoolId);
    final now = DateTime.now().toUtc().toIso8601String();
    final theme = (existing ?? SchoolTheme(id: 'theme-$schoolId', schoolId: schoolId, createdAt: now)).copyWith(
      splashImageUrl: body['splashImageUrl'] as String? ?? body['splashScreen'] as String?,
      androidAppName: body['androidAppName'] as String?,
      iosAppName: body['iosAppName'] as String?,
      androidPackageId: body['androidPackageId'] as String? ?? body['packageIdentifier'] as String?,
      iosBundleId: body['iosBundleId'] as String?,
      updatedAt: now,
    );
    return _repository.saveTheme(theme);
  }

  Future<SchoolDeployment> saveDeployment(String schoolId, Map<String, dynamic> body) async {
    final type = DeploymentType.fromCode(body['deploymentType'] as String?) ?? DeploymentType.shared;
    final existing = await _repository.getDeployment(schoolId);
    final now = DateTime.now().toUtc().toIso8601String();
    final deployment = (existing ?? SchoolDeployment(
          id: 'deploy-$schoolId',
          schoolId: schoolId,
          deploymentType: type,
          createdAt: now,
        ))
        .copyWith(
          deploymentType: type,
          serverName: body['serverName'] as String?,
          serverIp: body['serverIp'] as String?,
          databaseName: body['databaseName'] as String?,
          databaseHost: body['databaseHost'] as String?,
          storageProvider: body['storageProvider'] as String?,
          active: body['active'] as bool?,
          updatedAt: now,
        );
    return _repository.saveDeployment(deployment);
  }

  /// Migrate deployment tier without touching school academic data.
  Future<SchoolDeployment> upgradeDeploymentTier(String schoolId) async {
    final current = await _repository.getDeployment(schoolId);
    if (current == null) throw StateError('Deployment not configured');
    final next = current.deploymentType.upgradeTarget;
    if (next == null) throw StateError('Already at highest deployment tier');
    final now = DateTime.now().toUtc().toIso8601String();
    final upgraded = _provisionForTier(current.copyWith(deploymentType: next, updatedAt: now), next);
    return _repository.saveDeployment(upgraded);
  }

  SchoolDeployment _provisionForTier(SchoolDeployment base, DeploymentType type) {
    final slug = base.schoolId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    return switch (type) {
      DeploymentType.shared => base.copyWith(
          databaseName: 'school_erp_shared',
          databaseHost: 'shared-db.internal',
          storageProvider: 'shared',
          serverName: 'platform-shared',
        ),
      DeploymentType.dedicatedDatabase => base.copyWith(
          databaseName: 'school_${slug}_db',
          databaseHost: 'db-cluster.internal',
          storageProvider: 'shared',
          serverName: 'platform-shared',
        ),
      DeploymentType.dedicatedServer => base.copyWith(
          databaseName: 'school_${slug}_db',
          databaseHost: 'db-$slug.internal',
          storageProvider: 'dedicated-$slug',
          serverName: 'app-$slug',
          serverIp: '10.0.${slug.hashCode.abs() % 200}.10',
        ),
      DeploymentType.fullyDedicated => base.copyWith(
          databaseName: 'school_${slug}_db',
          databaseHost: 'localhost',
          storageProvider: 'dedicated-$slug',
          serverName: 'vps-$slug',
          serverIp: '10.0.${slug.hashCode.abs() % 200}.20',
        ),
    };
  }

  Future<void> setupFromOnboarding(String schoolId, SchoolConfig school, Map<String, dynamic> body) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final branding = SchoolBranding(
      id: 'brand-$schoolId',
      schoolId: schoolId,
      schoolName: body['schoolName'] as String? ?? school.name,
      shortName: body['shortName'] as String? ?? _shortName(school.name),
      logoUrl: body['logo'] as String? ?? body['logoUrl'] as String? ?? '',
      faviconUrl: body['favicon'] as String? ?? body['faviconUrl'] as String? ?? '',
      primaryColor: body['primaryColor'] as String? ?? '#2563EB',
      secondaryColor: body['secondaryColor'] as String? ?? '#1E40AF',
      appName: body['appName'] as String? ?? school.name,
      appShortName: body['appShortName'] as String? ?? _shortName(school.name),
      domain: body['domain'] as String? ?? '',
      emailFromName: body['emailFromName'] as String? ?? school.name,
      emailAddress: body['emailAddress'] as String? ?? school.email,
      smsSenderId: body['smsSenderId'] as String? ?? '',
      supportPhone: body['supportPhone'] as String? ?? school.phone,
      supportEmail: body['supportEmail'] as String? ?? school.email,
      createdAt: now,
    );
    await _repository.saveBranding(branding);

    final theme = SchoolTheme(
      id: 'theme-$schoolId',
      schoolId: schoolId,
      splashImageUrl: body['splashImageUrl'] as String? ?? body['splashScreen'] as String? ?? branding.logoUrl,
      androidAppName: body['androidAppName'] as String? ?? branding.appName,
      iosAppName: body['iosAppName'] as String? ?? branding.appName,
      androidPackageId: body['androidPackageId'] as String? ?? body['packageIdentifier'] as String? ?? '',
      iosBundleId: body['iosBundleId'] as String? ?? '',
      createdAt: now,
    );
    await _repository.saveTheme(theme);

    final deploymentType =
        DeploymentType.fromCode(body['deploymentType'] as String?) ?? DeploymentType.shared;
    var deployment = SchoolDeployment(
      id: 'deploy-$schoolId',
      schoolId: schoolId,
      deploymentType: deploymentType,
      createdAt: now,
    );
    deployment = _provisionForTier(deployment, deploymentType);
    await _repository.saveDeployment(deployment);

    if (branding.domain.isNotEmpty) {
      await _upsertPrimaryDomain(schoolId, branding.domain, now);
    }
  }

  Future<void> _upsertPrimaryDomain(String schoolId, String hostname, String now) async {
    final normalized = TenantResolutionService._normalizeHost(hostname);
    final existing = await _repository.listDomains(schoolId);
    final domains = existing.map((d) => d.copyWith(isPrimary: false)).toList();
    final matchIdx = domains.indexWhere((d) => d.hostname.toLowerCase() == normalized);
    if (matchIdx >= 0) {
      domains[matchIdx] = SchoolDomain(
        id: domains[matchIdx].id,
        schoolId: schoolId,
        hostname: normalized,
        isPrimary: true,
        verified: true,
        sslEnabled: true,
        createdAt: domains[matchIdx].createdAt,
        updatedAt: now,
      );
    } else {
      domains.add(SchoolDomain(
        id: 'dom-${schoolId}-${domains.length + 1}',
        schoolId: schoolId,
        hostname: normalized,
        isPrimary: true,
        verified: true,
        sslEnabled: true,
        createdAt: now,
        updatedAt: now,
      ));
    }
    await _repository.replaceDomains(schoolId, domains);
  }

  Future<List<Map<String, dynamic>>> listPlatformSchools() async {
    final schools = await _repository.listSchools();
    final items = <Map<String, dynamic>>[];
    for (final school in schools) {
      final config = await getConfiguration(school.id);
      final structure = await _repository.getSchoolStructure(school.id);
      items.add({
        'id': school.id,
        'name': school.name,
        'structureType': school.structureType.code,
        'structureTypeLabel': school.structureType.label,
        'location': school.locationLabel,
        'structureLevels': [
          if (structure?.prePrimaryEnabled == true) 'prePrimary',
          if (structure?.primaryEnabled == true) 'primary',
          if (structure?.secondaryEnabled == true) 'secondary',
          if (structure?.aLevelEnabled == true) 'aLevel',
        ].length,
        'isActive': school.isActive,
        'deploymentType': config.deployment?.deploymentType.code,
        'deploymentTypeLabel': config.deployment?.deploymentType.label,
        'domain': config.primaryDomain,
        'brandingStatus': config.brandingStatus(),
        'deploymentStatus': config.deployment?.active == true ? 'active' : 'inactive',
      });
    }
    return items;
  }

  static String _shortName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length <= 2) return name;
    return '${parts.first} ${parts.last}';
  }

  static bool _isValidBrandHex(String input) {
    var value = input.replaceAll('#', '').trim();
    return RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(value);
  }

  static String _normalizeBrandHex(String input) {
    var value = input.trim().toUpperCase();
    if (!value.startsWith('#')) value = '#$value';
    return value;
  }
}

extension on SchoolDomain {
  SchoolDomain copyWith({bool? isPrimary, bool? verified, bool? sslEnabled, String? updatedAt}) {
    return SchoolDomain(
      id: id,
      schoolId: schoolId,
      hostname: hostname,
      isPrimary: isPrimary ?? this.isPrimary,
      verified: verified ?? this.verified,
      sslEnabled: sslEnabled ?? this.sslEnabled,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
