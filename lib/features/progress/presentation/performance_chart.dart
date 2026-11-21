import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../history/data/training_archive.dart';
import '../data/exercise_analytics.dart';

class PerformanceChart extends StatelessWidget {
  const PerformanceChart({
    super.key,
    required this.points,
    required this.metric,
    required this.onSelected,
  });
  final List<ProgressPoint> points;
  final ProgressMetric metric;
  final ValueChanged<ProgressPoint> onSelected;
  @override
  Widget build(BuildContext context) {
    final data = points.where((p) => p.value(metric) != null).toList();
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('No completed values for this metric.'),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final maximum = data.map((p) => p.value(metric)!).reduce(math.max);
    final maxY = maximum <= 0 ? 1.0 : maximum * 1.2;
    return Column(
      children: [
        Semantics(
          label:
              '${metric.label} progression with ${data.length} recorded training days. Tap a point to inspect its workouts.',
          child: SizedBox(
            height: 240,
            child: LineChart(
              LineChartData(
                minX: data.first.x - (data.length == 1 ? .5 : 0),
                maxX: data.last.x + (data.length == 1 ? .5 : 0),
                minY: 0,
                maxY: maxY,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: colors.outlineVariant.withValues(alpha: .4),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 52,
                      interval: maxY / 4,
                      getTitlesWidget: (value, meta) => Text(
                        metricNumber(value),
                        style: TextStyle(
                          fontSize: 10,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (final point in data)
                        FlSpot(point.x, point.value(metric)!),
                    ],
                    isCurved: false,
                    barWidth: 3,
                    color: colors.primary,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: colors.primary.withValues(alpha: .07),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchSpotThreshold: 30,
                  touchCallback: (event, response) {
                    final spots = response?.lineBarSpots;
                    if (event.isInterestedForInteractions &&
                        spots != null &&
                        spots.isNotEmpty) {
                      onSelected(data[spots.first.spotIndex]);
                    }
                  },
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipColor: (_) => colors.surfaceContainerHighest,
                    getTooltipItems: (spots) => [
                      for (final spot in spots)
                        LineTooltipItem(
                          '${trainingDateLabel(data[spot.spotIndex].day)}\n${metricNumber(spot.y)} ${metric.unit}',
                          TextStyle(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              duration: Duration.zero,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              trainingDateLabel(data.first.day),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (data.length > 1)
              Text(
                trainingDateLabel(data.last.day),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        if (data.length == 1)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'One training day recorded. Complete another session to build a trend.',
            ),
          ),
      ],
    );
  }
}
