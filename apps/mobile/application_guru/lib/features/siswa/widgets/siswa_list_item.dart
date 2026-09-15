import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../siswa_state.dart';

class SiswaListItem extends StatelessWidget {
  final SiswaModel siswa;
  final VoidCallback onTap;

  const SiswaListItem({
    super.key,
    required this.siswa,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar dengan inisial
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: siswa.jenisKelamin == 'L' 
                      ? AppColors.birTeal.withValues(alpha: 0.1)
                      : AppColors.kuningEmas.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _getInitials(siswa.namaLengkap),
                    style: AppTextStyles.heading3.copyWith(
                      color: siswa.jenisKelamin == 'L' ? AppColors.birTeal : AppColors.kuningEmas,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Info Siswa
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      siswa.namaLengkap,
                      style: AppTextStyles.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NISN: ${siswa.nisn} • ${siswa.kelasNama}',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Status & Skor
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildStatusBadge(siswa.statusUjian),
                  if (siswa.skorTerakhir != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Skor: ${siswa.skorTerakhir}',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.birNavy,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length > 1 ? 2 : 1).toUpperCase();
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'Selesai':
        color = AppColors.sukses;
        break;
      case 'Sedang Ujian':
        color = AppColors.jingga;
        break;
      default:
        color = AppColors.textMuted;
    }
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          status,
          style: AppTextStyles.labelSmall.copyWith(color: color),
        ),
      ],
    );
  }
}
