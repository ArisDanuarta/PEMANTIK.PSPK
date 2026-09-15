import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Section header dengan garis aksen warna kiri dan optional action widget.
class SectionHeader extends StatelessWidget {
  final String title;
  final Color? accentColor;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.accentColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: accentColor ?? AppColors.kuningEmas,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: AppTextStyles.heading3),
        ),
        ?trailing,
      ],
    );
  }
}
