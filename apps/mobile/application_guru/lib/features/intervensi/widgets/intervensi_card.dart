import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../intervensi_state.dart';
import 'rekomendasi_modal.dart';

class IntervensiCard extends StatelessWidget {
  final IntervensiModel intervensi;
  final VoidCallback onToggleStatus;

  const IntervensiCard({
    super.key,
    required this.intervensi,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      color: intervensi.isSelesai ? AppColors.surfaceVariant.withValues(alpha: 0.5) : AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        intervensi.siswaNama,
                        style: AppTextStyles.heading3.copyWith(
                          decoration: intervensi.isSelesai ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'NISN: ${intervensi.nisn}',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                _buildRisikoBadge(intervensi.tingkatRisiko),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.birNavy.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.category_outlined, size: 16, color: AppColors.birNavy),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      intervensi.kategori,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.birNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      builder: (context) => RekomendasiModal(intervensi: intervensi),
                    );
                  },
                  icon: const Icon(Icons.lightbulb_outline, size: 18),
                  label: const Text('Lihat Rekomendasi AI'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.kuningEmas,
                  ),
                ),
                ElevatedButton(
                  onPressed: onToggleStatus,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: intervensi.isSelesai ? AppColors.surfaceVariant : AppColors.sukses,
                    foregroundColor: intervensi.isSelesai ? AppColors.textMuted : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(intervensi.isSelesai ? 'Batal Selesai' : 'Tandai Selesai'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRisikoBadge(String risiko) {
    Color color;
    switch (risiko) {
      case 'Tinggi':
        color = AppColors.merahMarun;
        break;
      case 'Sedang':
        color = AppColors.jingga;
        break;
      default:
        color = AppColors.sukses;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        'Risiko $risiko',
        style: AppTextStyles.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
