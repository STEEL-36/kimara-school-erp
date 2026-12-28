import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Shimmer placeholder block used across loading states.
class ErpSkeletonBox extends StatefulWidget {
  const ErpSkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 8,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<ErpSkeletonBox> createState() => _ErpSkeletonBoxState();
}

class _ErpSkeletonBoxState extends State<ErpSkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    final highlight = scheme.surfaceContainerHigh;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + 2 * _controller.value, 0),
              end: Alignment(0.0 + 2 * _controller.value, 0),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

class ErpStatCardSkeleton extends StatelessWidget {
  const ErpStatCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Row(
          children: [
            ErpSkeletonBox(width: 44, height: 44, borderRadius: 12),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ErpSkeletonBox(width: 100, height: 12),
                  SizedBox(height: 8),
                  ErpSkeletonBox(width: 140, height: 22),
                  SizedBox(height: 6),
                  ErpSkeletonBox(width: 80, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ErpListSkeleton extends StatelessWidget {
  const ErpListSkeleton({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(itemCount, (i) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const ErpSkeletonBox(width: 40, height: 40, borderRadius: 20),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ErpSkeletonBox(width: 160 + (i % 3) * 20.0, height: 14),
                        const SizedBox(height: 8),
                        const ErpSkeletonBox(width: 220, height: 12),
                      ],
                    ),
                  ),
                  const ErpSkeletonBox(width: 72, height: 24, borderRadius: 8),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class ErpTableSkeleton extends StatelessWidget {
  const ErpTableSkeleton({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          children: [
            const Row(
              children: [
                Expanded(child: ErpSkeletonBox(height: 14)),
                SizedBox(width: 16),
                Expanded(child: ErpSkeletonBox(height: 14)),
                SizedBox(width: 16),
                Expanded(child: ErpSkeletonBox(height: 14)),
              ],
            ),
            const SizedBox(height: 20),
            ...List.generate(
              rows,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: ErpSkeletonBox(height: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ErpDashboardSkeleton extends StatelessWidget {
  const ErpDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(width: 260, child: ErpStatCardSkeleton()),
            SizedBox(width: 260, child: ErpStatCardSkeleton()),
            SizedBox(width: 260, child: ErpStatCardSkeleton()),
            SizedBox(width: 260, child: ErpStatCardSkeleton()),
          ],
        ),
        SizedBox(height: AppSpacing.xl),
        Card(
          child: Padding(
            padding: AppSpacing.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ErpSkeletonBox(width: 160, height: 18),
                SizedBox(height: 8),
                ErpSkeletonBox(width: 220, height: 12),
                SizedBox(height: 20),
                ErpSkeletonBox(height: 200, borderRadius: 12),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        ErpListSkeleton(itemCount: 3),
      ],
    );
  }
}

class ErpChartSkeleton extends StatelessWidget {
  const ErpChartSkeleton({super.key, this.height = 220});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ErpSkeletonBox(width: 140, height: 16),
            const SizedBox(height: 8),
            const ErpSkeletonBox(width: 200, height: 12),
            const SizedBox(height: 20),
            ErpSkeletonBox(height: height, borderRadius: 12),
          ],
        ),
      ),
    );
  }
}
