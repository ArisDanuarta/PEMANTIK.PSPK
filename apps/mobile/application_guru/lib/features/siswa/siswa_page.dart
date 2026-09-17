import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/loading_spinner.dart';
import '../../shared/widgets/empty_state.dart';

import 'siswa_provider.dart';
import 'siswa_state.dart';
import 'siswa_riwayat_page.dart';
import 'widgets/siswa_list_item.dart';
import 'widgets/search_siswa_bar.dart';

class SiswaPage extends ConsumerWidget {
  const SiswaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(siswaProvider);
    final filteredSiswa = state.filteredSiswa;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daftar Siswa'),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Tombol Refresh Data
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Data',
            onPressed: () {
              ref.read(siswaProvider.notifier).refresh();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Memuat ulang data siswa...'),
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
          SearchSiswaBar(
            onChanged: (query) {
              ref.read(siswaProvider.notifier).setSearchQuery(query);
            },
            onFilterTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Filter belum diimplementasikan.')),
              );
            },
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.birNavy,
              onRefresh: () async {
                ref.read(siswaProvider.notifier).refresh();
                // Tunggu sebentar agar UI refresh indicator terlihat
                await Future.delayed(const Duration(milliseconds: 800));
              },
              child: _buildBody(context, state, filteredSiswa, ref),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SiswaState state,
    List<SiswaModel> filteredSiswa,
    WidgetRef ref
  ) {
    if (state.isLoading) {
      return const Center(child: LoadingSpinner());
    }

    if (state.error != null) {
      return Center(
        child: EmptyState(
          emoji: '⚠️',
          title: 'Gagal Memuat Siswa',
          description: state.error!,
          actionLabel: 'Coba Lagi',
          onAction: () => ref.read(siswaProvider.notifier).refresh(),
        ),
      );
    }

    if (filteredSiswa.isEmpty) {
      return ListView(
        // ListView agar RefreshIndicator tetap bisa di-swipe walau kosong
        children: const [
          SizedBox(height: 80),
          Center(
            child: EmptyState(
              emoji: '🔍',
              title: 'Tidak Ada Data Siswa',
              description: 'Belum ada siswa terdaftar di kelas Anda.\nTarik ke bawah untuk memuat ulang.',
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: filteredSiswa.length,
      itemBuilder: (context, index) {
        final siswa = filteredSiswa[index];
        return SiswaListItem(
          siswa: siswa,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SiswaRiwayatPage(siswa: siswa),
              ),
            );
          },
        );
      },
    );
  }
}
