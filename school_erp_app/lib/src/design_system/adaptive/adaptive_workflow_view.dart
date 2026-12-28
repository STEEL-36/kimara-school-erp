import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';
import 'package:school_erp_app/src/design_system/workflow_pipeline.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Workflow timeline + actions — split panels on desktop, stacked cards on mobile.
class AdaptiveWorkflowView extends StatelessWidget {
  const AdaptiveWorkflowView({
    super.key,
    required this.timeline,
    this.actions,
    this.audit,
    this.compactPipeline = false,
  });

  final Widget timeline;
  final Widget? actions;
  final Widget? audit;
  final bool compactPipeline;

  @override
  Widget build(BuildContext context) {
    final isMobile = ErpBreakpoints.isMobile(context);

    if (isMobile) {
      return ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          timeline,
          if (actions != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Semantics(label: 'Workflow actions', child: actions!),
          ],
          if (audit != null) ...[
            const SizedBox(height: AppSpacing.lg),
            audit!,
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: timeline),
        if (actions != null || audit != null) ...[
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (actions != null) actions!,
                if (audit != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  audit!,
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Workflow pipeline with automatic compact mode on mobile.
class AdaptiveWorkflowPipeline extends StatelessWidget {
  const AdaptiveWorkflowPipeline({
    super.key,
    required this.currentStage,
    required this.status,
  });

  final String currentStage;
  final String status;

  @override
  Widget build(BuildContext context) {
    return WorkflowPipeline(
      currentStage: currentStage,
      status: status,
      compact: ErpBreakpoints.isMobile(context),
    );
  }
}
