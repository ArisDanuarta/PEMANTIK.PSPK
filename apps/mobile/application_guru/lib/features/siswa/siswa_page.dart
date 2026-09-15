import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/loading_spinner.dart';
import '../../shared/widgets/empty_state.dart';

import 'siswa_provider.dart';
import 'siswa_state.dart';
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
      ),
      body: Column(
        children: [
          SearchSiswaBar(
            onChanged: (query) {
              ref.read(siswaProvider.notifier).setSearchQuery(query);
            },
            onFilterTap: () {
              // TODO: Tampilkan filter bottom sheet di Tahap 4
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Filter belum diimplementasikan.')),
              );
            },
          ),
          Expanded(
            child: _buildBody(context, state, filteredSiswa, ref),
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
          onAction: () => ref.read(siswaProvider.notifier).build(), // trigger rebuild
        ),
      );
    }

    if (filteredSiswa.isEmpty) {
      return const Center(
        child: EmptyState(
          emoji: '🔍',
          title: 'Tidak Ada Hasil',
          description: 'Siswa tidak ditemukan untuk pencarian ini.',
        ),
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
            // TODO: Navigasi ke SiswaRiwayatPage (Tahap 4)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Membuka riwayat ${siswa.namaLengkap}...')),
            );
          },
        );
      },
    );
  }
}
