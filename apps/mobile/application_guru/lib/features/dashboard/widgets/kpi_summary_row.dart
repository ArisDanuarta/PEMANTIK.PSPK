import 'package:flutter/material.dart';
import '../../../../shared/widgets/kpi_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../dashboard_state.dart';

class KpiSummaryRow extends StatelessWidget {
  final DashboardStats stats;

  const KpiSummaryRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: KpiCard(
              label: 'Total Siswa',
              value: stats.totalSiswa.toString(),
              icon: Icons.people_outline,
              accentColor: AppColors.birNavy,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 140,
            child: KpiCard(
              label: 'Siswa Lulus',
              value: stats.siswaSelesaiUjian.toString(),
              icon: Icons.check_circle_outline,
              accentColor: AppColors.sukses,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 140,
            child: KpiCard(
              label: 'Rata-Rata',
              value: stats.rataRataSkor.toStringAsFixed(1),
              icon: Icons.trending_up,
              accentColor: AppColors.kuningEmas,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 140,
            child: KpiCard(
              label: 'Total Kelas',
              value: stats.totalKelas.toString(),
              icon: Icons.class_outlined,
              accentColor: AppColors.jingga,
            ),
          ),
        ],
      ),
    );
  }
}
