import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Reusable bar/line trend chart for operational dashboards.
class AnalyticsTrendChart extends StatelessWidget {
  const AnalyticsTrendChart({
    super.key,
    required this.title,
    required this.points,
    this.lineChart = false,
    this.height = 200,
    this.accentColor,
    this.onDrillDown,
  });

  final String title;
  final List<({String label, num value})> points;
  final bool lineChart;
  final double height;
  final Color? accentColor;
  final VoidCallback? onDrillDown;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = accentColor ?? scheme.primary;
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(child: Text('No trend data', style: TextStyle(color: scheme.onSurfaceVariant))),
      );
    }

    final maxY = points.map((p) => p.value.toDouble()).reduce((a, b) => a > b ? a : b) * 1.15;
    final safeMax = maxY < 1 ? 1.0 : maxY;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
            if (onDrillDown != null)
              TextButton(onPressed: onDrillDown, child: const Text('Drill down')),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: height,
          child: lineChart ? _buildLine(color, safeMax, scheme) : _buildBar(color, safeMax, scheme),
        ),
      ],
    );
  }

  Widget _buildBar(Color color, double maxY, ColorScheme scheme) {
    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: maxY / 4),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= points.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(points[i].label, style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant)),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < points.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: points[i].value.toDouble(),
                  color: color.withValues(alpha: i == points.length - 1 ? 1 : 0.65),
                  width: 18,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLine(Color color, double maxY, ColorScheme scheme) {
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= points.length) return const SizedBox.shrink();
                return Text(points[i].label, style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant));
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (var i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].value.toDouble())],
            isCurved: true,
            color: color,
            barWidth: 3,
            dotData: FlDotData(show: true, getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(radius: 4, color: color)),
            belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.12)),
          ),
        ],
      ),
    );
  }

  static List<({String label, num value})> fromJsonList(List<dynamic>? raw) {
    if (raw == null) return [];
    return raw.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return (label: m['label']?.toString() ?? '', value: m['value'] as num? ?? 0);
    }).toList();
  }
}
