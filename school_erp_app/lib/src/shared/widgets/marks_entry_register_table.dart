import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/widgets/roll_call_register_table.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// One row in the marks entry spreadsheet.
class MarksEntryTableRow {
  const MarksEntryTableRow({
    required this.student,
    required this.scoreController,
    required this.status,
    required this.maxMarks,
  });

  final RollCallStudent student;
  final TextEditingController scoreController;
  final String status;
  final int maxMarks;

  bool get readOnly => status == 'SUBMITTED';
}

/// SHULEAPP-style marks register: search + table with score inputs.
class MarksEntryRegisterTable extends StatefulWidget {
  const MarksEntryRegisterTable({
    super.key,
    required this.rows,
    this.toolbar,
    this.showGenderColumn = true,
    this.onScoreChanged,
  });

  final List<MarksEntryTableRow> rows;
  final Widget? toolbar;
  final bool showGenderColumn;
  final VoidCallback? onScoreChanged;

  @override
  State<MarksEntryRegisterTable> createState() => _MarksEntryRegisterTableState();
}

class _MarksEntryRegisterTableState extends State<MarksEntryRegisterTable> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<MarksEntryTableRow> get _filtered {
    if (_query.isEmpty) return widget.rows;
    final q = _query.toLowerCase();
    return widget.rows
        .where(
          (r) =>
              r.student.fullName.toLowerCase().contains(q) ||
              r.student.admissionNo.toLowerCase().contains(q),
        )
        .toList();
  }

  double? _parseScore(MarksEntryTableRow row) {
    final raw = row.scoreController.text.trim();
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  double _percent(MarksEntryTableRow row) {
    final score = _parseScore(row);
    if (score == null || row.maxMarks <= 0) return 0;
    return (score / row.maxMarks) * 100;
  }

  String _grade(MarksEntryTableRow row) {
    final pct = _percent(row);
    if (_parseScore(row) == null) return '—';
    if (pct >= 75) return 'A';
    if (pct >= 65) return 'B';
    if (pct >= 50) return 'C';
    if (pct >= 40) return 'D';
    return 'F';
  }

  String _resultLabel(BuildContext context, MarksEntryTableRow row) {
    if (row.status == 'SUBMITTED') return context.l10n.marksEntrySubmitted;
    final score = _parseScore(row);
    if (score == null) return context.l10n.marksEntryMissing;
    return _percent(row) >= 40 ? context.l10n.marksEntryPass : context.l10n.marksEntryFail;
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filtered;
    final headerStyle = TextStyle(fontWeight: FontWeight.w700, color: context.sisTableHeaderText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.toolbar != null) ...[
          widget.toolbar!,
          const SizedBox(height: AppSpacing.md),
        ],
        TextField(
          controller: _search,
          decoration: InputDecoration(
            hintText: context.l10n.rollCallSearchNames,
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  color: context.sisTableHeaderBg,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      SizedBox(width: 36, child: Text('#', style: headerStyle)),
                      Expanded(flex: 4, child: Text(context.l10n.attendanceStudentName, style: headerStyle)),
                      if (widget.showGenderColumn)
                        SizedBox(width: 40, child: Text(context.l10n.rollCallSexLabel, style: headerStyle)),
                      Expanded(flex: 2, child: Text(context.l10n.studentsColumnAdmissionNo, style: headerStyle)),
                      SizedBox(
                        width: 72,
                        child: Text(context.l10n.subjectTeacherScoreLabel, style: headerStyle, textAlign: TextAlign.center),
                      ),
                      SizedBox(
                        width: 56,
                        child: Text(context.l10n.marksEntryAvgLabel, style: headerStyle, textAlign: TextAlign.center),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(context.l10n.marksEntryGradeLabel, style: headerStyle, textAlign: TextAlign.center),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(context.l10n.studentsColumnStatus, style: headerStyle, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: visible.isEmpty
                      ? Center(child: Text(context.l10n.tryDifferentSearchTerm))
                      : ListView.separated(
                          itemCount: visible.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.35),
                          ),
                          itemBuilder: (context, index) {
                            final row = visible[index];
                            final striped = index.isOdd;
                            final rowStyle = Theme.of(context).textTheme.bodyMedium;
                            final nameStyle = rowStyle?.copyWith(fontWeight: FontWeight.w500);
                            final pct = _percent(row);
                            return ColoredBox(
                              color: striped
                                  ? Theme.of(context).colorScheme.surfaceContainerLowest.withValues(alpha: 0.55)
                                  : Colors.transparent,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: Row(
                                  children: [
                                    SizedBox(width: 36, child: Text('${index + 1}', style: rowStyle)),
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        row.student.fullName.toUpperCase(),
                                        style: nameStyle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (widget.showGenderColumn)
                                      SizedBox(
                                        width: 40,
                                        child: Text(row.student.genderInitial(context), style: rowStyle),
                                      ),
                                    Expanded(flex: 2, child: Text(row.student.admissionNo, style: rowStyle)),
                                    SizedBox(
                                      width: 72,
                                      child: TextField(
                                        controller: row.scoreController,
                                        enabled: !row.readOnly,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        textAlign: TextAlign.center,
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                          border: OutlineInputBorder(),
                                        ),
                                        onChanged: (_) {
                                          setState(() {});
                                          widget.onScoreChanged?.call();
                                        },
                                      ),
                                    ),
                                    SizedBox(
                                      width: 56,
                                      child: Text(
                                        _parseScore(row) == null ? '—' : pct.toStringAsFixed(0),
                                        style: rowStyle,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 48,
                                      child: Text(_grade(row), style: rowStyle, textAlign: TextAlign.center),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        _resultLabel(context, row),
                                        style: rowStyle,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
