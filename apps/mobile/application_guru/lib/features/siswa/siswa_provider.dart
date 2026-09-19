import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/supabase/supabase_client.dart';
import 'siswa_state.dart';

part 'siswa_provider.g.dart';

@riverpod
class SiswaNotifier extends _$SiswaNotifier {
  @override
  SiswaState build() {
    Future.microtask(() => _fetchSiswa());
    return const SiswaState(isLoading: true);
  }

  Future<void> _fetchSiswa() async {
    try {
      final client = SupabaseConfig.client;

      // Gunakan Edge Function get-guru-data (service role, bypass RLS)
      log('[Siswa] Memanggil Edge Function get-guru-data...');

      final response = await client.functions.invoke(
        'get-guru-data',
        body: {'type': 'siswa'},
      );

      if (response.status != 200) {
        throw Exception('Edge function error: ${response.status}');
      }

      final data = response.data as Map<String, dynamic>;
      final studentsData = (data['siswa'] as List<dynamic>?) ?? [];
      final sessionsData = (data['sessions'] as List<dynamic>?) ?? [];

      log('[Siswa] Siswa: ${studentsData.length}, Sesi: ${sessionsData.length}');

      if (studentsData.isEmpty) {
        state = state.copyWith(isLoading: false, semuaSiswa: []);
        return;
      }

      final realSiswa = <SiswaModel>[];

      for (var s in studentsData) {
        final studentId = s['id'].toString();
        final cl = s['classes'] as Map<String, dynamic>?;

        final studentSessions = sessionsData
            .where((ss) => ss['student_id'] == studentId)
            .toList();

        String statusUjian = 'Belum Ujian';
        DateTime? terakhirUjian;
        double? skorTerakhir;

        if (studentSessions.isNotEmpty) {
          final completed = studentSessions
              .where((ss) => ss['status'] == 'completed')
              .toList();

          if (completed.isNotEmpty) {
            statusUjian = 'Selesai';
            completed.sort((a, b) {
              final da = a['completed_at'] != null
                  ? DateTime.parse(a['completed_at'].toString())
                  : DateTime.fromMillisecondsSinceEpoch(0);
              final db = b['completed_at'] != null
                  ? DateTime.parse(b['completed_at'].toString())
                  : DateTime.fromMillisecondsSinceEpoch(0);
              return db.compareTo(da);
            });

            final latest = completed.first;
            if (latest['completed_at'] != null) {
              terakhirUjian = DateTime.parse(latest['completed_at'].toString());
            }
            if (latest['score'] != null) {
              skorTerakhir = (latest['score'] as num).toDouble();
            }
          } else {
            statusUjian = 'Sedang Ujian';
          }
        }

        realSiswa.add(SiswaModel(
          id: studentId,
          nisn: s['nisn']?.toString() ?? '-',
          username: s['username']?.toString(),
          namaLengkap: s['full_name']?.toString() ?? 'Tanpa Nama',
          kelasId: s['class_id']?.toString() ?? '',
          kelasNama: cl?['name']?.toString() ?? 'Belum ada kelas',
          statusUjian: statusUjian,
          jenisKelamin: s['gender']?.toString() ?? '-',
          terakhirUjian: terakhirUjian,
          skorTerakhir: skorTerakhir,
        ));
      }

      state = state.copyWith(isLoading: false, semuaSiswa: realSiswa);
    } catch (e) {
      log('[Siswa] ERROR: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat data siswa: $e',
      );
    }
  }

  void refresh() {
    state = const SiswaState(isLoading: true);
    Future.microtask(() => _fetchSiswa());
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterKelas(String? kelasId) {
    state = state.copyWith(filterKelasId: kelasId);
  }
}
