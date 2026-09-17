import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/loading_spinner.dart';
import '../../shared/widgets/empty_state.dart';

import 'kelas_provider.dart';
import 'kelas_state.dart';
import 'widgets/kelas_list_view.dart';
import 'widgets/sinkronisasi_button.dart';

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
          SinkronisasiButton(
            isSyncing: state.isSyncing,
            onPressed: () {
              ref.read(kelasProvider.notifier).sinkronisasiData();
            },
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
    );
  }

  Widget _buildBody(BuildContext context, KelasState state, WidgetRef ref) {
    if (state.isLoading) {
      return const Center(child: LoadingSpinner());
    }

    if (state.error != null) {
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
      onKelasTap: (kelas) {
        // Pindah ke tab siswa & set filter kelas (nanti bisa dihubungkan pakai provider)
        // Sementara hanya tampilkan toast
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Menampilkan siswa ${kelas.nama}...')),
        );
      },
    );
  }
}
