import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// One student row in a roll-call / attendance register.
class RollCallStudent {
  const RollCallStudent({
    required this.id,
    required this.fullName,
    required this.admissionNo,
    this.gender,
  });

  final String id;
  final String fullName;
  final String admissionNo;
  final String? gender;

  String genderInitial(BuildContext context) {
    final g = (gender ?? '').toUpperCase();
    if (g.startsWith('M')) return context.l10n.rollCallSexMale;
    if (g.startsWith('F')) return context.l10n.rollCallSexFemale;
    return '—';
  }
}

/// Selectable attendance / roll-call status for a row.
class RollCallStatusOption {
  const RollCallStatusOption({required this.code, required this.label});

  final String code;
  final String label;
}

/// Spreadsheet-style roll call register (SHULEAPP / Fedena pattern).
class RollCallRegisterTable extends StatefulWidget {
  const RollCallRegisterTable({
    super.key,
    required this.students,
    required this.marks,
    required this.statusOptions,
    required this.onMarkChanged,
    this.showGenderColumn = true,
    this.toolbar,
    this.summaryBuilder,
  });

  final List<RollCallStudent> students;
  final Map<String, String> marks;
  final List<RollCallStatusOption> statusOptions;
  final void Function(String studentId, String statusCode) onMarkChanged;
  final bool showGenderColumn;
  final Widget? toolbar;
  final List<Widget> Function(BuildContext context, List<RollCallStudent> visible)? summaryBuilder;

  @override
  State<RollCallRegisterTable> createState() => _RollCallRegisterTableState();
}

class _RollCallRegisterTableState extends State<RollCallRegisterTable> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<RollCallStudent> get _filtered {
    if (_query.isEmpty) return widget.students;
    final q = _query.toLowerCase();
    return widget.students
        .where(
          (s) =>
              s.fullName.toLowerCase().contains(q) ||
              s.admissionNo.toLowerCase().contains(q),
        )
        .toList();
  }

  String _defaultStatus() => widget.statusOptions.first.code;

  @override
  Widget build(BuildContext context) {
    final visible = _filtered;
    final headerStyle = TextStyle(fontWeight: FontWeight.w700, color: context.sisTableHeaderText);
    final defaultCode = _defaultStatus();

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
        if (widget.summaryBuilder != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(spacing: 8, runSpacing: 8, children: widget.summaryBuilder!(context, visible)),
        ],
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
                        SizedBox(width: 44, child: Text(context.l10n.rollCallSexLabel, style: headerStyle)),
                      Expanded(flex: 2, child: Text(context.l10n.studentsColumnAdmissionNo, style: headerStyle)),
                      SizedBox(
                        width: 148,
                        child: Text(
                          context.l10n.brdStatus,
                          style: headerStyle,
                          textAlign: TextAlign.center,
                        ),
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
                            final student = visible[index];
                            final status = widget.marks[student.id] ?? defaultCode;
                            final striped = index.isOdd;
                            final rowStyle = Theme.of(context).textTheme.bodyMedium;
                            final nameStyle = rowStyle?.copyWith(fontWeight: FontWeight.w500);
                            return ColoredBox(
                              color: striped
                                  ? Theme.of(context).colorScheme.surfaceContainerLowest.withValues(alpha: 0.55)
                                  : Colors.transparent,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  children: [
                                    SizedBox(width: 36, child: Text('${index + 1}', style: rowStyle)),
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        student.fullName.toUpperCase(),
                                        style: nameStyle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (widget.showGenderColumn)
                                      SizedBox(
                                        width: 44,
                                        child: Text(student.genderInitial(context), style: rowStyle),
                                      ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(student.admissionNo, style: rowStyle),
                                    ),
                                    SizedBox(
                                      width: 148,
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          isExpanded: true,
                                          value: widget.statusOptions.any((o) => o.code == status)
                                              ? status
                                              : defaultCode,
                                          items: [
                                            for (final o in widget.statusOptions)
                                              DropdownMenuItem(value: o.code, child: Text(o.label)),
                                          ],
                                          onChanged: (v) {
                                            if (v != null) widget.onMarkChanged(student.id, v);
                                          },
                                        ),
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

/// Compact count chip for roll-call summary row.
class RollCallSummaryChip extends StatelessWidget {
  const RollCallSummaryChip({super.key, required this.label, required this.count, required this.color});

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: color,
        radius: 10,
        child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 11)),
      ),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
