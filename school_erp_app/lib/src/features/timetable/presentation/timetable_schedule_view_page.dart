import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/parent/providers/parent_provider.dart';
import 'package:school_erp_app/src/features/timetable/providers/timetable_engine_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';

class ParentChildTimetablePage extends ConsumerWidget {
  const ParentChildTimetablePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentId = ref.watch(selectedParentStudentIdProvider) ?? ref.watch(parentChildrenProvider).valueOrNull?.firstOrNull?['id'] as String?;
    if (studentId == null) {
      return TimetableScheduleViewPage(
        title: context.l10n.tsvChildTimetableTitle,
        scheduleAsync: const AsyncValue.loading(),
      );
    }
    final timetableMeta = ref.watch(parentChildTimetableProvider(studentId));
    return timetableMeta.when(
      loading: () => TimetableScheduleViewPage(title: context.l10n.tsvChildTimetableTitle, scheduleAsync: const AsyncValue.loading()),
      error: (e, _) => TimetableScheduleViewPage(title: context.l10n.tsvChildTimetableTitle, scheduleAsync: AsyncValue.error(e, StackTrace.current)),
      data: (meta) {
        final classId = meta['classId'] as String? ?? '';
        final streamId = meta['streamId'] as String? ?? '';
        return TimetableScheduleViewPage(
          title: context.l10n.tsvChildTimetableTitle,
          scheduleAsync: ref.watch(classScheduleProvider((classId: classId, streamId: streamId, combination: null))),
        );
      },
    );
  }
}

class TeacherPersonalTimetablePage extends ConsumerWidget {
  const TeacherPersonalTimetablePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TimetableScheduleViewPage(
      title: context.l10n.tsvMyTimetableTitle,
      scheduleAsync: ref.watch(teacherScheduleProvider(null)),
    );
  }
}

class TimetableScheduleViewPage extends StatelessWidget {
  const TimetableScheduleViewPage({super.key, required this.title, required this.scheduleAsync});

  final String title;
  final AsyncValue<Map<String, dynamic>> scheduleAsync;

  @override
  Widget build(BuildContext context) {
    return ErpPageScaffold(
      scrollBody: false,
      title: title,
      showBack: true,
      child: scheduleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(context.l10n.failedWithError('$e')),
        data: (data) {
          final days = Map<String, dynamic>.from(data['days'] as Map? ?? {});
          if (days.isEmpty) return Text(context.l10n.tsvNoPublishedTimetableYet);
          return ListView(
            children: days.entries.map((e) {
              final slots = (e.value as List).cast<Map<String, dynamic>>();
              return ErpSectionCard(
                title: e.key,
                child: Column(
                  children: slots
                      .map(
                        (s) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Text(context.l10n.tsvPeriodShort('${s['periodNumber']}')),
                          title: Text('${s['subjectName'] ?? s['subject'] ?? '—'}'),
                          subtitle: Text('${s['teacherName'] ?? ''} · ${s['roomName'] ?? s['room'] ?? ''}'),
                        ),
                      )
                      .toList(),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
