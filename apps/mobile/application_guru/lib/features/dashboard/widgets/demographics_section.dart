import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/section_header.dart';
import '../dashboard_state.dart';

import 'gender_chart.dart';
import 'age_chart.dart';
import 'ses_chart.dart';

class DemographicsSection extends StatelessWidget {
  final DemographicsData data;

  const DemographicsSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Demografi Anak Didik',
          accentColor: AppColors.jingga,
        ),
        const SizedBox(height: 16),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
            children: [
              _buildAccordionItem(
                context: context,
                title: 'Jenis Kelamin',
                icon: Icons.wc,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GenderChart(
                    lakiLaki: data.lakiLaki,
                    perempuan: data.perempuan,
                  ),
                ),
                isExpanded: true,
              ),
              const Divider(height: 1),
              _buildAccordionItem(
                context: context,
                title: 'Distribusi Usia',
                icon: Icons.cake_outlined,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: AgeChart(data: data.umur),
                ),
              ),
              const Divider(height: 1),
              _buildAccordionItem(
                context: context,
                title: 'Status Sosial Ekonomi (SES)',
                icon: Icons.account_balance_wallet_outlined,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SesChart(data: data.ses),
                ),
              ),
            ],
          ),
        ),
        ),
      ],
    );
  }

  Widget _buildAccordionItem({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Widget child,
    bool isExpanded = false,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
      ),
      child: ExpansionTile(
        initiallyExpanded: isExpanded,
        iconColor: AppColors.birNavy,
        collapsedIconColor: AppColors.textMuted,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textMuted),
            const SizedBox(width: 12),
            Text(title, style: AppTextStyles.labelLarge),
          ],
        ),
        children: [
          child,
        ],
      ),
    );
  }
}
