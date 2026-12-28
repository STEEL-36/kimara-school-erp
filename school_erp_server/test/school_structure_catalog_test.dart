import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';
import 'package:test/test.dart';

void main() {
  group('SchoolStructureCatalog.generateAcademicLevelsFromStructure', () {
    test('generates pre-primary classes when flag enabled', () {
      final structure = SchoolStructure.fromType(
        id: 's1',
        schoolId: 'sch-test',
        type: SchoolStructureType.prePrimary,
        createdAt: '2026-01-01T00:00:00Z',
      );
      final levels = SchoolStructureCatalog.generateAcademicLevelsFromStructure(
        schoolId: 'sch-test',
        structure: structure,
      );
      expect(levels.map((l) => l.className).toList(), [
        'Baby Class',
        'Middle Class',
        'Pre-Unit',
      ]);
    });

    test('generates primary through A-level when all flags enabled', () {
      final structure = SchoolStructure(
        id: 's1',
        schoolId: 'sch-test',
        structureType: SchoolStructureType.prePrimaryToALevel,
        prePrimaryEnabled: true,
        primaryEnabled: true,
        secondaryEnabled: true,
        aLevelEnabled: true,
        createdAt: '2026-01-01T00:00:00Z',
      );
      final levels = SchoolStructureCatalog.generateAcademicLevelsFromStructure(
        schoolId: 'sch-test',
        structure: structure,
      );
      expect(levels.first.className, 'Baby Class');
      expect(levels.last.className, 'Form VI');
      expect(levels.length, 3 + 7 + 4 + 2);
    });

    test('hides boarding roles when boarding disabled', () {
      final structure = SchoolStructure.fromType(
        id: 's1',
        schoolId: 'sch-test',
        type: SchoolStructureType.primary,
        createdAt: '2026-01-01T00:00:00Z',
      );
      final roles = SchoolStructureCatalog.roleVisibilityFor(
        type: structure.structureType,
        structure: structure,
        enabledModules: SchoolStructureCatalog.modulesForStructure(structure).toSet(),
      );
      expect(roles['headBoarding'], isFalse);
      expect(roles['boardingGuardian'], isFalse);
    });
  });
}
