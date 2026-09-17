import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/supabase/supabase_client.dart';
import 'kelas_state.dart';

part 'kelas_provider.g.dart';

@riverpod
class KelasNotifier extends _$KelasNotifier {
  @override
  KelasState build() {
    Future.microtask(() => _fetchKelas());
    return const KelasState(isLoading: true);
  }

  Future<void> _fetchKelas() async {
    try {
      final client = SupabaseConfig.client;

      // Gunakan Edge Function get-guru-data (service role, bypass RLS)
      log('[Kelas] Memanggil Edge Function get-guru-data...');

      final response = await client.functions.invoke(
        'get-guru-data',
        body: {'type': 'kelas'},
      );

      if (response.status != 200) {
        throw Exception('Edge function error: ${response.status}');
      }

      final data = response.data as Map<String, dynamic>;
      final classesData = (data['kelas'] as List<dynamic>?) ?? [];
      final studentsData = (data['students'] as List<dynamic>?) ?? [];
      final sessionsData = (data['sessions'] as List<dynamic>?) ?? [];

      log('[Kelas] Kelas: ${classesData.length}, Siswa: ${studentsData.length}');

      if (classesData.isEmpty) {
        state = state.copyWith(isLoading: false, kelas: []);
        return;
      }

      final realKelas = <KelasModel>[];

      for (var c in classesData) {
        final classId = c['id'].toString();

        final studentsInClass = studentsData
            .where((s) => s['class_id'] == classId)
            .toList();
        final jumlahSiswa = studentsInClass.length;

        final studentIdsInClass = studentsInClass.map((s) => s['id']).toSet();

        final completedInClass = sessionsData.where((s) {
          return studentIdsInClass.contains(s['student_id']);
        }).toList();

        final uniqueCompleted =
            completedInClass.map((s) => s['student_id']).toSet().length;

        String statusSesi = 'Belum Dimulai';
        if (uniqueCompleted > 0) {
          if (uniqueCompleted >= jumlahSiswa && jumlahSiswa > 0) {
            statusSesi = 'Selesai';
          } else {
            statusSesi = 'Berjalan';
          }
        }

        DateTime? lastSync;
        for (var s in completedInClass) {
          if (s['synced_at'] != null) {
            final dt = DateTime.parse(s['synced_at'].toString());
            if (lastSync == null || dt.isAfter(lastSync)) {
              lastSync = dt;
            }
          }
        }

        realKelas.add(KelasModel(
          id: classId,
          nama: c['name'].toString(),
          jumlahSiswa: jumlahSiswa,
          jumlahSelesai: uniqueCompleted,
          statusSesi: statusSesi,
          terakhirSinkron: lastSync,
        ));
      }

      state = state.copyWith(isLoading: false, kelas: realKelas);
    } catch (e) {
      log('[Kelas] ERROR: $e');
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
      state = state.copyWith(syncMessage: 'Menarik data terbaru dari server...');
      await _fetchKelas();
      state = state.copyWith(isSyncing: false, syncMessage: 'Sinkronisasi berhasil.');
    } catch (e) {
      state = state.copyWith(isSyncing: false, syncMessage: 'Sinkronisasi gagal: $e');
    }
  }
}
