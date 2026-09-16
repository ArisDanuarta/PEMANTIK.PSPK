import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/supabase/supabase_client.dart';
import '../auth/auth_provider.dart';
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

      // Ambil teacher session (optional, RLS otomatis filter berdasarkan jwt)
      final teacherSession = await Auth.getTeacherSession();
      if (teacherSession == null) {
        throw Exception('Sesi guru tidak ditemukan');
      }

      final teacherId = teacherSession['id']?.toString();
      if (teacherId == null) {
        throw Exception('ID Guru tidak valid');
      }

      // 1. Ambil daftar kelas yang diajar
      final classTeachersRes = await client
          .from('class_teachers')
          .select('class_id')
          .eq('teacher_id', teacherId);
      
      final List<String> classIds = [];
      for (var row in classTeachersRes) {
        if (row['class_id'] != null) {
          classIds.add(row['class_id'].toString());
        }
      }

      if (classIds.isEmpty) {
        state = state.copyWith(isLoading: false, kelas: []);
        return;
      }

      // 2. Fetch kelas
      final classesRes = await client
          .from('classes')
          .select('id, name, grade')
          .inFilter('id', classIds)
          .order('name');
      
      // 3. Fetch students untuk hitung jumlah
      final studentsRes = await client
          .from('students')
          .select('id, class_id')
          .inFilter('class_id', classIds);
          
      final studentIds = studentsRes.map((s) => s['id'].toString()).toList();
      
      // 4. Fetch assessment sessions untuk hitung yang selesai
      final List<dynamic> sessionsRes = studentIds.isEmpty ? [] : await client
          .from('assessment_sessions')
          .select('student_id, status, synced_at')
          .inFilter('student_id', studentIds)
          .eq('status', 'completed');

      final realKelas = <KelasModel>[];

      for (var c in classesRes) {
        final classId = c['id'].toString();
        
        // Cari siswa di kelas ini
        final studentsInClass = studentsRes.where((s) => s['class_id'] == classId).toList();
        final jumlahSiswa = studentsInClass.length;

        // Cari sesi selesai untuk siswa-siswa di kelas ini
        final studentIdsInClass = studentsInClass.map((s) => s['id']).toSet();
        
        final completedInClass = sessionsRes.where((s) {
           return studentIdsInClass.contains(s['student_id']);
        }).toList();

        // Hitung unik student yang selesai
        final uniqueCompleted = completedInClass.map((s) => s['student_id']).toSet().length;

        String statusSesi = 'Belum Dimulai';
        if (uniqueCompleted > 0) {
           if (uniqueCompleted >= jumlahSiswa && jumlahSiswa > 0) {
             statusSesi = 'Selesai';
           } else {
             statusSesi = 'Berjalan';
           }
        }

        // Cari synced_at terakhir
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
      await _fetchKelas(); // Refresh data dari Supabase
      
      state = state.copyWith(isSyncing: false, syncMessage: 'Sinkronisasi berhasil.');
    } catch (e) {
      state = state.copyWith(isSyncing: false, syncMessage: 'Sinkronisasi gagal: $e');
    }
  }
}
