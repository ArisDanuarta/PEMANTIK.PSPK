import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AgeChart extends StatelessWidget {
  final Map<String, int> data;

  const AgeChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final maxVal = data.values.isEmpty ? 0 : data.values.reduce((a, b) => a > b ? a : b);
    final keys = data.keys.toList();

    return SizedBox(
      height: 260, // Increased height to prevent clipping
      child: Padding(
        padding: const EdgeInsets.only(top: 16.0), // Extra top padding for tooltips
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxVal == 0 ? 1.0 : (maxVal <= 5 ? maxVal.toDouble() + 3.0 : maxVal.toDouble() * 1.4), // Increased top margin
            barTouchData: BarTouchData(
              enabled: false,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => AppColors.birNavy,
                tooltipMargin: 8, // Added margin for tooltip
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    '${rod.toY.toInt()}',
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36, // Explicit reserved size for bottom titles
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index >= 0 && index < keys.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          keys[index],
                          style: AppTextStyles.labelSmall,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36, // Increased left reserved size
                  getTitlesWidget: (value, meta) {
                    if (value % 10 == 0) {
                      return Text(
                        value.toInt().toString(),
                        style: AppTextStyles.labelSmall,
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxVal > 20 ? 10 : 5,
            getDrawingHorizontalLine: (value) {
              return const FlLine(
                color: AppColors.border,
                strokeWidth: 1,
                dashArray: [4, 4],
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(keys.length, (index) {
            final key = keys[index];
            final val = data[key] ?? 0;
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: val.toDouble(),
                  color: AppColors.jingga,
                  width: 24,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
              showingTooltipIndicators: [0],
            );
          }),
        ),
      ),
      ),
    );
  }
}
