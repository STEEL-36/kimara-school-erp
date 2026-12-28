import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/school_context_service.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';
import 'package:test/test.dart';

void main() {
  group('SchoolContextService', () {
    late InMemorySchoolConfigRepository repository;
    late SchoolContextService service;

    setUp(() async {
      repository = InMemorySchoolConfigRepository.test();
      service = SchoolContextService(repository);
      await SchoolSetupService(repository).onboardSchool({
        'id': 'sch-ctx',
        'name': 'Context Test School',
        'structureType': SchoolStructureType.primary.code,
        'region': 'Dar',
        'district': 'Kinondoni',
        'ward': 'Test',
      });
    });

    test('getContext returns school branding and structure', () async {
      final ctx = await service.getContext('sch-ctx');
      expect(ctx.school.id, 'sch-ctx');
      expect(ctx.structure?.primaryEnabled, isTrue);
      expect(ctx.branding, isNotNull);
    });

    test('getEnabledLevels returns generated class names', () async {
      final levels = await service.getEnabledLevels('sch-ctx');
      expect(levels.isNotEmpty, isTrue);
      expect(levels.first['className'], 'Standard I');
    });

    test('getEnabledModules includes fees and primary academics', () async {
      final modules = await service.getEnabledModules('sch-ctx');
      expect(modules, contains('fees'));
      expect(modules, contains('exams'));
    });
  });
}
