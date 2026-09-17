import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/loading_spinner.dart';
import '../../shared/widgets/empty_state.dart';

import '../dashboard/dashboard_provider.dart';
import 'intervensi_provider.dart';
import 'intervensi_state.dart';
import 'widgets/form_intervensi_modal.dart';

class IntervensiPage extends ConsumerWidget {
  const IntervensiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(intervensiProvider);
    final dashboardState = ref.watch(dashboardProvider);

    final isIntervensiActive = dashboardState.timelineStages.isNotEmpty &&
        dashboardState.timelineStages.first.currentStage == 'intervensi';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Intervensi'),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: isIntervensiActive 
          ? _buildBody(state, ref, context)
          : _buildLockedState(),
    );
  }

  Widget _buildLockedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 64, color: AppColors.textMuted),
            const SizedBox(height: 24),
            const Text(
              'Belum Masuk Tahap Intervensi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Halaman ini akan terbuka setelah pelaksanaan asesmen selesai dan ditutup (Tahap 4). Silakan selesaikan tahap asesmen di fase saat ini terlebih dahulu.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textMuted,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(IntervensiState state, WidgetRef ref, BuildContext context) {
    if (state.isLoading) {
      return const Center(child: LoadingSpinner());
    }

    if (state.error != null) {
      return Center(
        child: EmptyState(
          emoji: '⚠️',
          title: 'Gagal Memuat Data',
          description: state.error!,
          actionLabel: 'Coba Lagi',
          onAction: () => ref.read(intervensiProvider.notifier).refresh(),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.read(intervensiProvider.notifier).refresh();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildActiveStages(state.activeStages, context),
          const SizedBox(height: 24),
          _buildHistory(state.history),
        ],
      ),
    );
  }

  Widget _buildActiveStages(List<ActiveStageModel> activeStages, BuildContext context) {
    if (activeStages.isEmpty) {
      return const SizedBox.shrink(); // Tidak ada tahap aktif
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), // Amber 50
        border: Border.all(color: const Color(0xFFFDE68A)), // Amber 200
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFF92400E)), // Amber 800
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tahap Intervensi Sedang Berlangsung (${activeStages.length} Fase)',
                  style: const TextStyle(
                    color: Color(0xFF92400E),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Isi laporan intervensi untuk setiap fase yang selesai asesmen.',
            style: TextStyle(color: Color(0xFFB45309), fontSize: 13),
          ),
          const SizedBox(height: 16),
          ...activeStages.map((st) => _buildStageCard(st, context)),
        ],
      ),
    );
  }

  Widget _buildStageCard(ActiveStageModel stage, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFFCD34D)), // Amber 300
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Fase: ${stage.phase}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          if (stage.isSubmittedByMe)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Disubmit ✓',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.bold),
              ),
            )
          else
            ElevatedButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => FormIntervensiModal(
                    stageId: stage.id,
                    phase: stage.phase,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF92400E), // Amber 800
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('+ Catat Intervensi', style: TextStyle(fontSize: 12)),
            )
        ],
      ),
    );
  }

  Widget _buildHistory(List<IntervensiModel> history) {
    if (history.isEmpty) {
      return const EmptyState(
        emoji: '🌱',
        title: 'Belum Ada Riwayat',
        description: 'Laporan akan muncul di sini setelah Anda mencatat intervensi.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daftar Laporan Pembinaan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...history.map((h) => _buildHistoryCard(h)),
      ],
    );
  }

  Widget _buildHistoryCard(IntervensiModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000), // black with 3% opacity
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fase: ${item.phase}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.birNavy, fontSize: 15),
              ),
              Text(
                '${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
          if (item.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: item.tags.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('#$t', style: const TextStyle(fontSize: 11, color: Color(0xFF6B21A8), fontWeight: FontWeight.bold)),
              )).toList(),
            ),
          ],
          const Divider(height: 24),
          _buildTextRow('Diagnosa Awal', item.kondisiAwal),
          const SizedBox(height: 8),
          _buildTextRow('Upaya Pembinaan', item.upayaDilakukan),
          const SizedBox(height: 8),
          _buildTextRow('Perubahan Signifikan', item.perubahanSignifikan, isPositive: true),
        ],
      ),
    );
  }

  Widget _buildTextRow(String label, String value, {bool isPositive = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          value.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ''), // Strip HTML for mobile MVP
          style: TextStyle(
            fontSize: 13,
            color: isPositive ? const Color(0xFF166534) : AppColors.textPrimary,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
