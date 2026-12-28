import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';

/// Active academic year label for shell selector and forms.
final academicYearProvider = StateProvider<String>((ref) => '2025–2026');

/// Sync selector options from API when available.
final academicYearOptionsProvider = Provider<List<String>>((ref) {
  final years = ref.watch(academicYearsProvider).valueOrNull;
  if (years != null && years.isNotEmpty) {
    return years.map((y) => y.name).toList();
  }
  return const ['2024–2025', '2025–2026', '2026–2027'];
});

/// Bootstrap active year from server on first load.
final academicYearBootstrapProvider = Provider<void>((ref) {
  ref.listen(activeAcademicYearProvider, (previous, next) {
    next.whenData((year) {
      if (year != null) {
        ref.read(academicYearProvider.notifier).state = year.name;
      }
    });
  });
});
