import 'package:school_erp_server/src/repositories/settings_repository.dart';
import 'package:school_erp_server/src/services/settings_service.dart';
import 'package:test/test.dart';

void main() {
  group('SettingsService', () {
    test('returns defaults when storage is empty', () async {
      final service = SettingsService(InMemorySettingsRepository());
      final profiles = await service.getWorkflowSlaProfiles();
      expect(profiles['BOARDING'], 72);
      expect(profiles['MEDICAL'], 24);
      expect(profiles['DAY_SCHOLAR'], 48);
    });

    test('updates and reads SLA profiles', () async {
      final service = SettingsService(InMemorySettingsRepository());
      final updated = await service.updateWorkflowSlaProfiles({
        'BOARDING': 80,
        'MEDICAL': 20,
        'DAY_SCHOLAR': 40,
      });
      expect(updated['BOARDING'], 80);

      final read = await service.getWorkflowSlaProfiles();
      expect(read['BOARDING'], 80);
      expect(read['MEDICAL'], 20);
      expect(read['DAY_SCHOLAR'], 40);
    });
  });
}
