import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'siswa_state.dart';

part 'siswa_provider.g.dart';

@riverpod
class SiswaNotifier extends _$SiswaNotifier {
  @override
  SiswaState build() {
    _fetchSiswa();
    return const SiswaState(isLoading: true);
  }

  Future<void> _fetchSiswa() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Dummy data MVP
      await Future.delayed(const Duration(seconds: 1));

      final dummySiswa = [
        SiswaModel(
          id: 's1',
          nisn: '0012345678',
          namaLengkap: 'Budi Santoso',
          kelasId: 'k1',
          kelasNama: 'Kelas 1A',
          statusUjian: 'Selesai',
          jenisKelamin: 'L',
          terakhirUjian: DateTime.now().subtract(const Duration(days: 1)),
          skorTerakhir: 85.0,
        ),
        SiswaModel(
          id: 's2',
          nisn: '0012345679',
          namaLengkap: 'Siti Aminah',
          kelasId: 'k1',
          kelasNama: 'Kelas 1A',
          statusUjian: 'Selesai',
          jenisKelamin: 'P',
          terakhirUjian: DateTime.now().subtract(const Duration(days: 1)),
          skorTerakhir: 92.5,
        ),
        SiswaModel(
          id: 's3',
          nisn: '0012345680',
          namaLengkap: 'Andi Setiawan',
          kelasId: 'k2',
          kelasNama: 'Kelas 2B',
          statusUjian: 'Belum Ujian',
          jenisKelamin: 'L',
        ),
      ];

      state = state.copyWith(isLoading: false, semuaSiswa: dummySiswa);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat data siswa: $e',
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterKelas(String? kelasId) {
    state = state.copyWith(filterKelasId: kelasId);
  }
}
