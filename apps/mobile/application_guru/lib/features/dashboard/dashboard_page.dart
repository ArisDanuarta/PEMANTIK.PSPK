import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/loading_spinner.dart';
import '../../shared/widgets/empty_state.dart';
import 'dashboard_provider.dart';

import 'widgets/kpi_summary_row.dart';
import 'widgets/demographics_section.dart';
import 'widgets/recent_sessions_list.dart';
import 'widgets/assessment_timeline.dart';
import '../profile/profile_page.dart';

/// Halaman utama Dashboard Guru.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ────────────────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: AppColors.birNavy,
            expandedHeight: 120,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
              title: Text(
                'Beranda',
                style: AppTextStyles.heading2.copyWith(color: Colors.white),
              ),
            ),
            actions: [
              // Tombol Refresh Data
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                tooltip: 'Refresh Data',
                onPressed: () {
                  ref.read(dashboardProvider.notifier).refresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Memuat ulang data...'),
                      duration: Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                tooltip: 'Pengaturan Profil',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
              ),
            ],
          ),

          // ── Content ────────────────────────────────────────────────────────
          if (state.isLoading)
            const SliverFillRemaining(
              child: Center(
                child: LoadingSpinner(),
              ),
            )
          else if (state.error != null)
            SliverFillRemaining(
              child: Center(
                child: EmptyState(
                  emoji: '⚠️',
                  title: 'Gagal Memuat',
                  description: state.error!,
                  actionLabel: 'Coba Lagi',
                  onAction: () => ref.read(dashboardProvider.notifier).refresh(),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),

                // 1. KPI
                if (state.stats != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: KpiSummaryRow(stats: state.stats!),
                  ),
                const SizedBox(height: 24),

                // 2. Timeline Asesmen Sekolah
                if (state.timelineStages.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AssessmentTimeline(stages: state.timelineStages),
                  ),
                  const SizedBox(height: 24),
                ],

                // 3. Demografi (Accordion)
                if (state.demographics != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DemographicsSection(data: state.demographics!),
                  ),
                  const SizedBox(height: 24),
                ],

                // 4. Riwayat Ujian Terbaru
                if (state.recentSessions.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: RecentSessionsList(sessions: state.recentSessions),
                  ),
                ],

                const SizedBox(height: 32),
              ]),
            ),
        ],
      ),
    );
  }
}
