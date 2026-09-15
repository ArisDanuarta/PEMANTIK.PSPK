import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Tipe status untuk badge ujian.
enum StatBadgeType { selesai, berlangsung, belumMulai }

/// Badge status ujian: Selesai (hijau), Berlangsung (kuning), Belum Mulai (abu).
class StatBadge extends StatelessWidget {
  final StatBadgeType type;
  final String? customLabel;

  const StatBadge({super.key, required this.type, this.customLabel});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (type) {
      StatBadgeType.selesai => ('Selesai', AppColors.suksesContainer, AppColors.sukses),
      StatBadgeType.berlangsung => ('Berlangsung', AppColors.peringatanContainer, AppColors.peringatan),
      StatBadgeType.belumMulai => ('Belum Mulai', AppColors.surfaceContainer, AppColors.textMuted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        customLabel ?? label,
        style: AppTextStyles.labelSmall.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
