import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../kelas_state.dart';

class KelasCard extends StatelessWidget {
  final KelasModel kelas;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isDownloaded;
  final ValueChanged<bool?>? onChanged;

  const KelasCard({
    super.key,
    required this.kelas,
    required this.onTap,
    this.isSelected = false,
    this.isDownloaded = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? AppColors.birNavy : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      color: isSelected ? AppColors.birNavy.withValues(alpha: 0.03) : AppColors.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        if (onChanged != null)
                          Checkbox(
                            value: isSelected,
                            onChanged: onChanged,
                            activeColor: AppColors.birNavy,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.birNavy.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.class_,
                            color: AppColors.birNavy,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            kelas.nama,
                            style: AppTextStyles.heading3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildStatusBadge(kelas.statusSesi),
                      const SizedBox(height: 8),
                      if (isDownloaded)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.sukses.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.download_done, size: 12, color: AppColors.sukses),
                              const SizedBox(width: 4),
                              Text(
                                'Siap Offline',
                                style: AppTextStyles.labelSmall.copyWith(color: AppColors.sukses, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStat(
                    icon: Icons.people_outline,
                    label: '${kelas.jumlahSiswa} Siswa',
                  ),
                  const SizedBox(width: 24),
                  _buildStat(
                    icon: Icons.check_circle_outline,
                    label: '${kelas.jumlahSelesai} Selesai',
                    color: AppColors.sukses,
                  ),
                ],
              ),
              if (kelas.terakhirSinkron != null) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.sync,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Terakhir sinkron: ${_formatDateTime(kelas.terakhirSinkron!)}',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat({
    required IconData icon,
    required String label,
    Color color = AppColors.textPrimary,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'Selesai':
        bgColor = AppColors.sukses.withValues(alpha: 0.1);
        textColor = AppColors.sukses;
        break;
      case 'Berjalan':
        bgColor = AppColors.jingga.withValues(alpha: 0.1);
        textColor = AppColors.jingga;
        break;
      default:
        bgColor = AppColors.surfaceVariant;
        textColor = AppColors.textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: AppTextStyles.labelSmall.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
