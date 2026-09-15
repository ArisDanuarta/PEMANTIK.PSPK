import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class SinkronisasiButton extends StatelessWidget {
  final bool isSyncing;
  final VoidCallback onPressed;

  const SinkronisasiButton({
    super.key,
    required this.isSyncing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: isSyncing ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.birNavy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.birNavy.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: isSyncing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Icon(Icons.sync),
        label: Text(
          isSyncing ? 'Menyinkronkan Data...' : 'Sinkronisasi Data Sekarang',
          style: AppTextStyles.buttonText,
        ),
      ),
    );
  }
}
