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

      // 1. Ambil data siswa dan join dengan kelas
      final studentsRes = await client
          .from('students')
          .select('id, nisn, full_name, gender, class_id, classes(name)')
          .order('full_name');

      // 2. Ambil data assessment_sessions untuk mendapatkan riwayat ujian terbaru
      final sessionsRes = await client
          .from('assessment_sessions')
          .select('student_id, status, score, completed_at');

      final realSiswa = <SiswaModel>[];

      for (var s in studentsRes) {
        final studentId = s['id'].toString();
        final cl = s['classes'] as Map<String, dynamic>?;
        
        // Cari sesi milik siswa ini
        final studentSessions = sessionsRes.where((ss) => ss['student_id'] == studentId).toList();
        
        String statusUjian = 'Belum Ujian';
        DateTime? terakhirUjian;
        double? skorTerakhir;

        if (studentSessions.isNotEmpty) {
          // Sort by completed_at descending (atau anggap saja kita ambil yang completed)
          final completed = studentSessions.where((ss) => ss['status'] == 'completed').toList();
          
          if (completed.isNotEmpty) {
             statusUjian = 'Selesai';
             // Cari yang paling baru
             completed.sort((a, b) {
               final da = a['completed_at'] != null ? DateTime.parse(a['completed_at'].toString()) : DateTime.fromMillisecondsSinceEpoch(0);
               final db = b['completed_at'] != null ? DateTime.parse(b['completed_at'].toString()) : DateTime.fromMillisecondsSinceEpoch(0);
               return db.compareTo(da); // descending
             });
             
             final latest = completed.first;
             if (latest['completed_at'] != null) {
               terakhirUjian = DateTime.parse(latest['completed_at'].toString());
             }
             if (latest['score'] != null) {
               skorTerakhir = (latest['score'] as num).toDouble();
             }
          } else {
             statusUjian = 'Sedang Ujian'; // Ada sesi tapi belum selesai
          }
        }

        realSiswa.add(SiswaModel(
          id: studentId,
          nisn: s['nisn']?.toString() ?? '-',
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
