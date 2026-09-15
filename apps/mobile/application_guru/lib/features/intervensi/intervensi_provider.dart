import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'intervensi_state.dart';

part 'intervensi_provider.g.dart';

@riverpod
class IntervensiNotifier extends _$IntervensiNotifier {
  @override
  IntervensiState build() {
    _fetchIntervensi();
    return const IntervensiState(isLoading: true);
  }

  Future<void> _fetchIntervensi() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Dummy data MVP
      await Future.delayed(const Duration(seconds: 1));

      final dummyIntervensi = [
        IntervensiModel(
          id: 'i1',
          siswaNama: 'Budi Santoso',
          nisn: '0012345678',
          kategori: 'Membaca Suku Kata',
          tingkatRisiko: 'Tinggi',
          rekomendasi: 'Berikan latihan membaca suku kata terbuka (ba, bi, bu) selama 15 menit setiap hari.',
        ),
        IntervensiModel(
          id: 'i2',
          siswaNama: 'Siti Aminah',
          nisn: '0012345679',
          kategori: 'Penjumlahan Dasar',
          tingkatRisiko: 'Sedang',
          rekomendasi: 'Gunakan alat peraga fisik (kelereng/stik) untuk operasi penjumlahan 1-10.',
        ),
        IntervensiModel(
          id: 'i3',
          siswaNama: 'Andi Setiawan',
          nisn: '0012345680',
          kategori: 'Pengenalan Huruf',
          tingkatRisiko: 'Tinggi',
          rekomendasi: 'Gunakan flashcard huruf vokal dan konsonan. Fokus pada huruf b, d, p, q yang sering tertukar.',
        ),
      ];

      state = state.copyWith(isLoading: false, listIntervensi: dummyIntervensi);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat data intervensi: $e',
      );
    }
  }

  void setFilterKategori(String kategori) {
    state = state.copyWith(filterKategori: kategori);
  }

  void toggleStatus(String id) {
    final updatedList = state.listIntervensi.map((item) {
      if (item.id == id) {
        return item.copyWith(isSelesai: !item.isSelesai);
      }
      return item;
    }).toList();
    
    state = state.copyWith(listIntervensi: updatedList);
  }
}
