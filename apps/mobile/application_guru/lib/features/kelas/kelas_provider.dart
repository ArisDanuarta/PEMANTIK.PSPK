import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'kelas_state.dart';

part 'kelas_provider.g.dart';

@riverpod
class KelasNotifier extends _$KelasNotifier {
  @override
  KelasState build() {
    _fetchKelas();
    return const KelasState(isLoading: true);
  }

  Future<void> _fetchKelas() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Dummy data for MVP until database sync is ready
      await Future.delayed(const Duration(seconds: 1));

      final dummyKelas = [
        KelasModel(
          id: 'k1',
          nama: 'Kelas 1A',
          jumlahSiswa: 30,
          jumlahSelesai: 28,
          statusSesi: 'Selesai',
          terakhirSinkron: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        KelasModel(
          id: 'k2',
          nama: 'Kelas 2B',
          jumlahSiswa: 28,
          jumlahSelesai: 0,
          statusSesi: 'Belum Dimulai',
          terakhirSinkron: DateTime.now().subtract(const Duration(days: 1)),
        ),
        KelasModel(
          id: 'k3',
          nama: 'Kelas 3C',
          jumlahSiswa: 32,
          jumlahSelesai: 15,
          statusSesi: 'Berjalan',
          terakhirSinkron: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
      ];

      state = state.copyWith(isLoading: false, kelas: dummyKelas);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat data kelas: $e',
      );
    }
  }

  Future<void> sinkronisasiData() async {
    if (state.isSyncing) return;
    state = state.copyWith(isSyncing: true, syncMessage: 'Memulai sinkronisasi...');

    try {
      // Simulate sync process
      await Future.delayed(const Duration(seconds: 1));
      state = state.copyWith(syncMessage: 'Menarik data terbaru dari server...');
      await Future.delayed(const Duration(seconds: 1));
      state = state.copyWith(syncMessage: 'Memperbarui database lokal...');
      await Future.delayed(const Duration(seconds: 1));
      
      _fetchKelas(); // Refresh data setelah sinkronisasi
      
      state = state.copyWith(isSyncing: false, syncMessage: 'Sinkronisasi berhasil.');
    } catch (e) {
      state = state.copyWith(isSyncing: false, syncMessage: 'Sinkronisasi gagal: $e');
    }
  }
}
