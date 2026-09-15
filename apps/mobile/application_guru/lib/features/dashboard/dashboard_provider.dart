import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/supabase/supabase_client.dart';
import '../../core/storage/secure_storage.dart';
import 'dashboard_state.dart';

part 'dashboard_provider.g.dart';

@riverpod
class DashboardNotifier extends _$DashboardNotifier {
  @override
  DashboardState build() {
    _fetchData();
    return const DashboardState();
  }

  Future<void> _fetchData() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final teacherId = await secureStorage.read(key: StorageKeys.teacherId);
      final schoolId = await secureStorage.read(key: StorageKeys.schoolId);

      if (teacherId == null || schoolId == null) {
        throw Exception('Data sesi guru tidak lengkap. Silakan relogin.');
      }

      // Fetch 1: Stats & Demographics - Panggil Edge Function/RPC atau kueri manual
      // Untuk MVP kita ambil dari RPC `get_teacher_dashboard_stats`
      // atau kueri manual jika RPC belum ada.
      
      // Karena ini mockup / MVP awal, kita isi dengan data dummy 
      // sampai backend Supabase selesai di setup
      
      await Future.delayed(const Duration(seconds: 1)); // Simulasi network

      final dummyStats = DashboardStats(
        totalSiswa: 120,
        totalKelas: 4,
        siswaSelesaiUjian: 98,
        rataRataSkor: 78.5,
      );

      final dummyDemographics = DemographicsData(
        lakiLaki: 65,
        perempuan: 55,
        umur: {
          '5 Thn': 20,
          '6 Thn': 50,
          '7 Thn': 40,
          '8 Thn': 10,
        },
        ses: {
          'Bawah': 30,
          'Menengah': 60,
          'Atas': 30,
        },
      );

      final dummyRecentSessions = [
        RecentSession(
          id: '1',
          kelasNama: 'Kelas 1A',
          paketNama: 'Literasi Awal',
          diakhiriPada: DateTime.now().subtract(const Duration(days: 1)),
          jumlahHadir: 28,
          totalSiswa: 30,
        ),
        RecentSession(
          id: '2',
          kelasNama: 'Kelas 2B',
          paketNama: 'Numerasi Dasar',
          diakhiriPada: DateTime.now().subtract(const Duration(days: 3)),
          jumlahHadir: 29,
          totalSiswa: 30,
        ),
      ];

      final dummyTimeline = [
        TimelineStage(
          id: 's1',
          namaFase: 'Asesmen Awal',
          mulai: DateTime.now().subtract(const Duration(days: 30)),
          selesai: DateTime.now().subtract(const Duration(days: 15)),
          isAktif: false,
        ),
        TimelineStage(
          id: 's2',
          namaFase: 'Intervensi Pembelajaran',
          mulai: DateTime.now().subtract(const Duration(days: 14)),
          selesai: DateTime.now().add(const Duration(days: 30)),
          isAktif: true,
        ),
        TimelineStage(
          id: 's3',
          namaFase: 'Asesmen Akhir',
          mulai: DateTime.now().add(const Duration(days: 31)),
          selesai: DateTime.now().add(const Duration(days: 45)),
          isAktif: false,
        ),
      ];

      state = state.copyWith(
        isLoading: false,
        stats: dummyStats,
        demographics: dummyDemographics,
        recentSessions: dummyRecentSessions,
        timelineStages: dummyTimeline,
      );
    } catch (e) {
      log('[Dashboard] ERROR fetch data: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat data dashboard. Pastikan internet stabil.',
      );
    }
  }

  void refresh() {
    _fetchData();
  }
}
