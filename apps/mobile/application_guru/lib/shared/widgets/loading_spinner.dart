import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Loading overlay yang bisa dipasang di atas konten apapun.
/// Gunakan [LoadingSpinner.overlay] untuk melapisi widget parent.
class LoadingSpinner extends StatelessWidget {
  final Color? color;
  final double size;

  const LoadingSpinner({super.key, this.color, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          color: color ?? AppColors.birNavy,
        ),
      ),
    );
  }

  /// Overlay loader di atas konten — pakai sebagai Stack child.
  static Widget overlay({Color? color}) {
    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: color ?? AppColors.birNavy,
          ),
        ),
      ),
    );
  }
}
