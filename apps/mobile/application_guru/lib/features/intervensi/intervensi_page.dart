import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/loading_spinner.dart';
import '../../shared/widgets/empty_state.dart';

import 'intervensi_provider.dart';
import 'intervensi_state.dart';
import 'widgets/intervensi_card.dart';
import 'widgets/filter_modal.dart';

class IntervensiPage extends ConsumerWidget {
  const IntervensiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(intervensiProvider);
    final filteredList = state.filteredList;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Rekomendasi Intervensi'),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const FilterIntervensiModal(),
                );
              },
            ),
        ],
      ),
      body: _buildBody(state, filteredList, ref),
    );
  }

  Widget _buildBody(IntervensiState state, List<IntervensiModel> filteredList, WidgetRef ref) {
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
          onAction: () => ref.invalidate(intervensiProvider),
        ),
      );
    }

    if (filteredList.isEmpty) {
      return const Center(
        child: EmptyState(
          emoji: '✨',
          title: 'Tidak Ada Intervensi',
          description: 'Belum ada rekomendasi intervensi untuk anak didik Anda.',
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final intervensi = filteredList[index];
        return IntervensiCard(
          intervensi: intervensi,
          onToggleStatus: () {
            ref.read(intervensiProvider.notifier).toggleStatus(intervensi.id);
          },
        );
      },
    );
  }
}
