import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
enum _StageState { completed, current, pending, rejected }

/// Visual approval pipeline for workflow requests.
class WorkflowPipeline extends StatelessWidget {
  const WorkflowPipeline({
    super.key,
    required this.currentStage,
    required this.status,
    this.compact = false,
  });

  final String currentStage;
  final String status;
  final bool compact;

  static const _stages = <({String key, String label})>[
    (key: 'parentRequest', label: 'Parent'),
    (key: 'teacherReview', label: 'Teacher'),
    (key: 'classTeacherReview', label: 'Class'),
    (key: 'boardingGuardianReview', label: 'Boarding'),
    (key: 'healthReview', label: 'Health'),
    (key: 'administrationApproval', label: 'Admin'),
    (key: 'securityClearance', label: 'Security'),
    (key: 'completed', label: 'Complete'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isRejected = status.toUpperCase() == 'REJECTED';
    final currentIndex = _stages.indexWhere((s) => s.key == currentStage);
    final activeIndex = currentIndex < 0 ? 0 : currentIndex;

    if (compact) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < _stages.length; i++) ...[
              _StepDot(
                label: _stages[i].label,
                state: _stateFor(i, activeIndex, isRejected),
              ),
              if (i < _stages.length - 1)
                Container(
                  width: 24,
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 18),
                  color: i < activeIndex
                      ? AppColors.success.withValues(alpha: 0.6)
                      : scheme.outlineVariant.withValues(alpha: 0.5),
                ),
            ],
          ],
        ),
      );
    }

    return PremiumPipelineColumn(
      stages: _stages,
      activeIndex: activeIndex,
      isRejected: isRejected,
    );
  }

  _StageState _stateFor(int index, int activeIndex, bool isRejected) {
    if (isRejected && index == activeIndex) return _StageState.rejected;
    if (index < activeIndex) return _StageState.completed;
    if (index == activeIndex) return _StageState.current;
    return _StageState.pending;
  }
}

class PremiumPipelineColumn extends StatelessWidget {
  const PremiumPipelineColumn({
    super.key,
    required this.stages,
    required this.activeIndex,
    required this.isRejected,
  });

  final List<({String key, String label})> stages;
  final int activeIndex;
  final bool isRejected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < stages.length; i++)
          _PipelineRow(
            label: stages[i].label,
            state: _stateFor(i),
            showConnector: i < stages.length - 1,
          ),
      ],
    );
  }

  _StageState _stateFor(int index) {
    if (isRejected && index == activeIndex) return _StageState.rejected;
    if (index < activeIndex) return _StageState.completed;
    if (index == activeIndex) return _StageState.current;
    return _StageState.pending;
  }
}

class _PipelineRow extends StatelessWidget {
  const _PipelineRow({
    required this.label,
    required this.state,
    required this.showConnector,
  });

  final String label;
  final _StageState state;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, icon) = switch (state) {
      _StageState.completed => (AppColors.success, Icons.check_rounded),
      _StageState.current => (scheme.primary, Icons.radio_button_checked),
      _StageState.rejected => (AppColors.danger, Icons.close_rounded),
      _ => (scheme.outlineVariant, Icons.circle_outlined),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: state == _StageState.pending ? 0.08 : 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: state == _StageState.current ? 2 : 1),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              if (showConnector)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: state == _StageState.completed
                        ? AppColors.success.withValues(alpha: 0.5)
                        : scheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 20),
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: state == _StageState.pending ? scheme.onSurfaceVariant : scheme.onSurface,
                      fontWeight: state == _StageState.current ? FontWeight.w700 : FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.label, required this.state});

  final String label;
  final _StageState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      _StageState.completed => AppColors.success,
      _StageState.current => scheme.primary,
      _StageState.rejected => AppColors.danger,
      _ => scheme.outlineVariant,
    };

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Column(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(height: 6),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
