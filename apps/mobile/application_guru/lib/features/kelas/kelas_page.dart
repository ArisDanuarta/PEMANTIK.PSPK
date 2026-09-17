import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/loading_spinner.dart';
import '../../shared/widgets/empty_state.dart';

import 'kelas_provider.dart';
import 'kelas_state.dart';
import 'widgets/kelas_list_view.dart';

class KelasPage extends ConsumerWidget {
  const KelasPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(kelasProvider);

    // Listen to sync messages to show SnackBar
    ref.listen<KelasState>(kelasProvider, (previous, next) {
      if (next.syncMessage != null && next.syncMessage != previous?.syncMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.syncMessage!),
              backgroundColor: next.syncMessage!.contains('gagal') 
                  ? AppColors.merahMarun 
                  : AppColors.birNavy,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daftar Kelas'),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Tombol Refresh Data
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Data',
            onPressed: () {
              ref.invalidate(kelasProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Memuat ulang data kelas...'),
                  duration: Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.kelas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: state.selectedClassIds.length == state.kelas.length && state.kelas.isNotEmpty,
                        onChanged: (val) {
                          ref.read(kelasProvider.notifier).toggleSelectAll();
                        },
                        activeColor: AppColors.birNavy,
                      ),
                      const Text(
                        'Pilih Semua',
                        style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  Text(
                    '${state.selectedClassIds.length} Terpilih',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.birNavy,
              onRefresh: () async {
                ref.invalidate(kelasProvider);
                await Future.delayed(const Duration(milliseconds: 800));
              },
              child: _buildBody(context, state, ref),
            ),
          ),
        ],
      ),
      floatingActionButton: state.selectedClassIds.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: state.isDownloading
                  ? null
                  : () {
                      ref.read(kelasProvider.notifier).downloadOfflineData();
                    },
              backgroundColor: state.isDownloading ? Colors.grey : AppColors.birNavy,
              icon: state.isDownloading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.download, color: Colors.white),
              label: Text(
                state.isDownloading
                    ? 'Mengunduh Data...'
                    : 'Download ${state.selectedClassIds.length} Kelas',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildBody(BuildContext context, KelasState state, WidgetRef ref) {
    if (state.isLoading && state.kelas.isEmpty) {
      return const Center(child: LoadingSpinner());
    }

    if (state.error != null && state.kelas.isEmpty) {
      return Center(
        child: EmptyState(
          emoji: '⚠️',
          title: 'Gagal Memuat Kelas',
          description: state.error!,
          actionLabel: 'Coba Lagi',
          onAction: () => ref.invalidate(kelasProvider),
        ),
      );
    }

    return KelasListView(
      kelasList: state.kelas,
      selectedClassIds: state.selectedClassIds,
      downloadedClassIds: state.downloadedClassIds,
      onToggleClass: (classId) {
        ref.read(kelasProvider.notifier).toggleClassSelection(classId);
      },
      onKelasTap: (kelas) {
        // Toggle selection instead of viewing details when clicking the card body?
        // Or keep viewing details. For now let's just toggle selection
        ref.read(kelasProvider.notifier).toggleClassSelection(kelas.id);
      },
    );
  }
}
