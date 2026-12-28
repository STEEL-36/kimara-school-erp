import 'package:school_erp_server/src/models/timetable_engine.dart';
import 'package:school_erp_server/src/services/timetable_clash_service.dart';
import 'package:test/test.dart';

void main() {
  group('TimetableClashService', () {
    final clash = TimetableClashService();

    TimetableEntry entry({
      required String id,
      required String teacherId,
      required String roomId,
      required String classId,
      String? combinationCode,
      int period = 1,
    }) =>
        TimetableEntry(
          id: id,
          timetableId: 'tt-1',
          classId: classId,
          classLabel: classId,
          combinationCode: combinationCode,
          subjectId: 'sub-$id',
          subjectName: 'Subject $id',
          teacherId: teacherId,
          teacherName: teacherId,
          roomId: roomId,
          roomName: roomId,
          dayOfWeek: 'Monday',
          periodId: 'p-$period',
          periodNumber: period,
        );

    test('detects teacher clash', () {
      final a = entry(id: 'a', teacherId: 't1', roomId: 'r1', classId: 'c1');
      final b = entry(id: 'b', teacherId: 't1', roomId: 'r2', classId: 'c2');
      final clashes = clash.detect(entries: [a, b]);
      expect(clashes.any((c) => c.type == 'TEACHER_CLASH'), isTrue);
    });

    test('blocks save on room clash', () {
      final a = entry(id: 'a', teacherId: 't1', roomId: 'r1', classId: 'c1');
      final b = entry(id: 'b', teacherId: 't2', roomId: 'r1', classId: 'c2');
      final result = clash.validateEntry(candidate: b, existing: [a]);
      expect(result, isNotNull);
      expect(result!.type, 'ROOM_CLASH');
    });

    test('detects combination clash', () {
      final a = entry(id: 'a', teacherId: 't1', roomId: 'r1', classId: 'c5', combinationCode: 'PCM');
      final b = entry(id: 'b', teacherId: 't2', roomId: 'r2', classId: 'c5', combinationCode: 'PCM');
      final clashes = clash.detect(entries: [a, b]);
      expect(clashes.any((c) => c.type == 'COMBINATION_CLASH'), isTrue);
    });
  });
}
