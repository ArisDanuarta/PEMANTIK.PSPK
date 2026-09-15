import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/loading_spinner.dart';

// Tahap 3 akan mengisi file ini sepenuhnya.
// Untuk saat ini, halaman ini menampilkan skeleton placeholder
// agar MainShell dapat dikompilasi tanpa error.

/// Halaman Dashboard Guru — placeholder untuk Tahap 3.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.birNavy,
            expandedHeight: 120,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
              title: Text(
                'Dashboard',
                style: AppTextStyles.heading2.copyWith(color: Colors.white),
              ),
            ),
          ),
          const SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LoadingSpinner(),
                  SizedBox(height: 16),
                  Text('Memuat dashboard...'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
