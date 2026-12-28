import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/timetable/data/timetable_engine_repository.dart';

final timetableDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(timetableEngineRepositoryProvider).dashboard();
});

final timetablesListProvider = FutureProvider.family<List<Map<String, dynamic>>, String?>(
  (ref, status) => ref.watch(timetableEngineRepositoryProvider).listTimetables(status: status),
);

final timetableDetailProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, id) => ref.watch(timetableEngineRepositoryProvider).getTimetable(id),
);

final teacherScheduleProvider = FutureProvider.family<Map<String, dynamic>, String?>(
  (ref, teacherId) => ref.watch(timetableEngineRepositoryProvider).teacherSchedule(teacherId: teacherId),
);

final classScheduleProvider = FutureProvider.family<Map<String, dynamic>, ({String classId, String? streamId, String? combination})>(
  (ref, p) => ref.watch(timetableEngineRepositoryProvider).classSchedule(
        classId: p.classId,
        streamId: p.streamId,
        combinationCode: p.combination,
      ),
);
