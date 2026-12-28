import 'package:school_erp_server/src/models/school_config.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/white_label_service.dart';

/// Backfills white-label branding for schools that have no branding row yet.
/// Does not create demo schools — onboard schools via the setup API or SQL migrations.
Future<void> seedSchoolConfigsIfEmpty(SchoolConfigRepository repository) async {
  final existing = await repository.listSchools();
  if (existing.isEmpty) return;
  await _backfillWhiteLabelIfMissing(repository, existing);
}

Future<void> _backfillWhiteLabelIfMissing(
  SchoolConfigRepository repository,
  List<SchoolConfig> schools,
) async {
  final whiteLabel = WhiteLabelService(repository);
  for (final school in schools) {
    final branding = await repository.getBranding(school.id);
    if (branding != null) continue;
    await whiteLabel.setupFromOnboarding(school.id, school, {
      'schoolName': school.name,
      'appName': school.name,
      'domain': '${school.id}.schoolerp.local',
      'deploymentType': 'SHARED',
    });
  }
}

List<SchoolConfig> schoolTenantsFromConfigs(List<SchoolConfig> schools) => schools;
