import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class GenderChart extends StatelessWidget {
  final int lakiLaki;
  final int perempuan;

  const GenderChart({
    super.key,
    required this.lakiLaki,
    required this.perempuan,
  });

  @override
  Widget build(BuildContext context) {
    final total = lakiLaki + perempuan;
    if (total == 0) return const SizedBox.shrink();

    return Row(
      children: [
        SizedBox(
          height: 120,
          width: 120,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 30,
              sections: [
                PieChartSectionData(
                  color: AppColors.birTeal,
                  value: lakiLaki.toDouble(),
                  title: '${((lakiLaki / total) * 100).toStringAsFixed(0)}%',
                  radius: 30,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                PieChartSectionData(
                  color: AppColors.kuningEmas,
                  value: perempuan.toDouble(),
                  title: '${((perempuan / total) * 100).toStringAsFixed(0)}%',
                  radius: 30,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLegend(AppColors.birTeal, 'Laki-laki', lakiLaki),
            const SizedBox(height: 8),
            _buildLegend(AppColors.kuningEmas, 'Perempuan', perempuan),
          ],
        ),
      ],
    );
  }

  Widget _buildLegend(Color color, String label, int count) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text('$label ($count)', style: AppTextStyles.labelMedium),
      ],
    );
  }
}
