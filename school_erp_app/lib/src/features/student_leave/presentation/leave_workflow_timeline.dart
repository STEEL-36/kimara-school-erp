import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';

/// Visual workflow progress for leave requests.
class LeaveWorkflowTimeline extends StatelessWidget {
  const LeaveWorkflowTimeline({super.key, required this.steps, this.currentStage});

  final List<Map<String, dynamic>> steps;
  final String? currentStage;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return Text(context.l10n.leaveWorkflowStepsAppearAfterSubmission);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          _StepRow(
            label: steps[i]['label'] as String? ?? steps[i]['stage'] as String? ?? '',
            done: steps[i]['done'] == true,
            pending: steps[i]['pending'] == true || steps[i]['stage'] == currentStage,
            isLast: i == steps.length - 1,
          ),
        ],
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.done,
    required this.pending,
    required this.isLast,
  });

  final String label;
  final bool done;
  final bool pending;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = done
        ? Colors.green
        : pending
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline;
    final icon = done
        ? Icons.check_circle
        : pending
            ? Icons.hourglass_top
            : Icons.radio_button_unchecked;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(icon, color: color, size: 22),
            if (!isLast)
              Container(width: 2, height: 28, color: color.withValues(alpha: 0.35)),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: pending ? FontWeight.w700 : FontWeight.w500,
                    color: pending ? Theme.of(context).colorScheme.primary : null,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}
