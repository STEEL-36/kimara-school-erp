import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Fedena timetable / school calendar hub (month view scaffold).
class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final firstWeekday = DateTime(now.year, now.month, 1).weekday;

    return ErpPageScaffold(
      title: l10n.calendar,
      subtitle: l10n.calendarPageSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: '${_monthName(now.month, l10n)} ${now.year}',
            subtitle: l10n.calendarTapDaySubtitle,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Center(child: Text(l10n.mon))),
                    Expanded(child: Center(child: Text(l10n.tue))),
                    Expanded(child: Center(child: Text(l10n.wed))),
                    Expanded(child: Center(child: Text(l10n.thu))),
                    Expanded(child: Center(child: Text(l10n.fri))),
                    Expanded(child: Center(child: Text(l10n.sat))),
                    Expanded(child: Center(child: Text(l10n.sun))),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: firstWeekday - 1 + daysInMonth,
                  itemBuilder: (context, index) {
                    if (index < firstWeekday - 1) return const SizedBox.shrink();
                    final day = index - (firstWeekday - 1) + 1;
                    final isToday = day == now.day;
                    return Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isToday
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ErpSectionCard(
            title: l10n.upcoming,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(l10n.calendarSampleMidtermExams),
                  subtitle: Text(l10n.calendarSampleMidtermExamsSubtitle),
                ),
                ListTile(
                  leading: const Icon(Icons.groups),
                  title: Text(l10n.calendarSampleParentTeacherMeetings),
                  subtitle: Text(l10n.calendarSampleParentTeacherMeetingsSubtitle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int month, dynamic l10n) => switch (month) {
        1 => l10n.january,
        2 => l10n.february,
        3 => l10n.march,
        4 => l10n.april,
        5 => l10n.may,
        6 => l10n.june,
        7 => l10n.july,
        8 => l10n.august,
        9 => l10n.september,
        10 => l10n.october,
        11 => l10n.november,
        _ => l10n.december,
      };
}
