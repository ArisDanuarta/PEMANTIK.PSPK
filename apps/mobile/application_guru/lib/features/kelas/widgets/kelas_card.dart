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
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isSelected 
                ? AppColors.birNavy.withValues(alpha: 0.15) 
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isSelected ? AppColors.birNavy : AppColors.border.withValues(alpha: 0.5),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Hiasan lingakaran di pojok kanan atas
              Positioned(
                right: -20,
                top: -20,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: isSelected 
                      ? AppColors.birNavy.withValues(alpha: 0.05) 
                      : AppColors.jingga.withValues(alpha: 0.05),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (onChanged != null) ...[
                          Checkbox(
                            value: isSelected,
                            onChanged: onChanged,
                            activeColor: AppColors.birNavy,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.birNavy.withValues(alpha: 0.8), AppColors.birNavy],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.birNavy.withValues(alpha: 0.3), 
                                blurRadius: 8, 
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: const Icon(Icons.class_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                kelas.nama,
                                style: AppTextStyles.heading3.copyWith(fontSize: 18),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.people, size: 14, color: AppColors.textMuted),
                                  const SizedBox(width: 4),
                                  Text('${kelas.jumlahSiswa} Siswa', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted)),
                                  const SizedBox(width: 12),
                                  Icon(Icons.task_alt, size: 14, color: AppColors.textMuted),
                                  const SizedBox(width: 4),
                                  Text('${kelas.jumlahSelesai} Selesai', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(height: 1, color: AppColors.border.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatusBadge(kelas.statusSesi),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDownloaded 
                                ? AppColors.sukses.withValues(alpha: 0.1) 
                                : AppColors.merahMarun.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: isDownloaded 
                                    ? AppColors.sukses.withValues(alpha: 0.2) 
                                    : AppColors.merahMarun.withValues(alpha: 0.1)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isDownloaded ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                                size: 14,
                                color: isDownloaded ? AppColors.sukses : AppColors.merahMarun.withValues(alpha: 0.7),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isDownloaded ? 'Sudah Terdownload' : 'Belum Terdownload',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: isDownloaded ? AppColors.sukses : AppColors.merahMarun.withValues(alpha: 0.7),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
}
