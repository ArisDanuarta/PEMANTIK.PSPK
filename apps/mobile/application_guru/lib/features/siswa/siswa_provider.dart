import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/supabase/supabase_client.dart';
import '../auth/auth_provider.dart';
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
        state = state.copyWith(isLoading: false, semuaSiswa: []);
        return;
      }

      // 2. Fetch data siswa
      final studentsRes = await client
          .from('students')
          .select('id, nisn, full_name, class_id, gender, classes(name)')
          .inFilter('class_id', classIds)
          .order('full_name');
          
      final studentIds = studentsRes.map((s) => s['id'].toString()).toList();
      
      // 3. Fetch assessment sessions
      final List<dynamic> sessionsRes = studentIds.isEmpty ? [] : await client
          .from('assessment_sessions')
          .select('student_id, status, score, completed_at')
          .inFilter('student_id', studentIds);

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
