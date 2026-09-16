import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/supabase/supabase_client.dart';
import '../auth/auth_provider.dart';
import 'dashboard_state.dart';

part 'dashboard_provider.g.dart';

@riverpod
class DashboardNotifier extends _$DashboardNotifier {
  @override
  DashboardState build() {
    Future.microtask(() => _fetchData());
    return const DashboardState(isLoading: true);
  }

  Future<void> _fetchData() async {
    try {
      final client = SupabaseConfig.client;

      // Ambil teacher session untuk jaga-jaga kalau butuh ID
      final teacherSession = await Auth.getTeacherSession();
      if (teacherSession == null) {
        throw Exception('Sesi guru tidak ditemukan');
      }

      final teacherId = teacherSession['id']?.toString();
      if (teacherId == null) throw Exception('ID Guru tidak valid');

      // 1. Ambil daftar kelas yang diajar oleh guru ini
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
        // Jika guru belum punya kelas, tampilkan data kosong
        state = state.copyWith(
          isLoading: false,
          stats: DashboardStats(totalSiswa: 0, totalKelas: 0, siswaSelesaiUjian: 0, rataRataSkor: 0.0),
          demographics: DemographicsData(lakiLaki: 0, perempuan: 0, umur: {}, ses: {}),
          recentSessions: [],
          timelineStages: [],
        );
        return;
      }

      // 2. Hitung Total Kelas (dari classIds)
      final countKelas = await client
          .from('classes')
          .count()
          .inFilter('id', classIds);
      final totalKelas = countKelas;

      // 3. Data Siswa (hanya siswa di kelas guru ini)
      final studentsRes = await client
          .from('students')
          .select('id, gender, birth_date, ses_score, ses_class')
          .inFilter('class_id', classIds);
          
      final totalSiswa = studentsRes.length;
      final studentIds = studentsRes.map((s) => s['id'].toString()).toList();
      
      int lakiLaki = 0;
      int perempuan = 0;
      final umurMap = <String, int>{};
      final sesMap = {'Bawah': 0, 'Menengah': 0, 'Atas': 0};

      final now = DateTime.now();
      for (var s in studentsRes) {
        // Gender
        if (s['gender'] == 'L' || s['gender'] == 'l') {
          lakiLaki++;
        } else if (s['gender'] == 'P' || s['gender'] == 'p') {
          perempuan++;
        }

        // Umur
        if (s['birth_date'] != null) {
          try {
            final bd = DateTime.parse(s['birth_date'].toString());
            final age = now.year - bd.year;
            final key = '$age Thn';
            umurMap[key] = (umurMap[key] ?? 0) + 1;
          } catch (_) {}
        }
        
        // SES
        if (s['ses_class'] != null) {
          final c = s['ses_class'].toString().toLowerCase();
          if (c.contains('atas')) {
            sesMap['Atas'] = sesMap['Atas']! + 1;
          } else if (c.contains('menengah')) {
            sesMap['Menengah'] = sesMap['Menengah']! + 1;
          } else {
            sesMap['Bawah'] = sesMap['Bawah']! + 1;
          }
        } else if (s['ses_score'] != null) {
           final score = (s['ses_score'] as num).toInt();
           if (score > 70) {
             sesMap['Atas'] = sesMap['Atas']! + 1;
           } else if (score >= 40) {
             sesMap['Menengah'] = sesMap['Menengah']! + 1;
           } else {
             sesMap['Bawah'] = sesMap['Bawah']! + 1;
           }
        } else {
           sesMap['Menengah'] = sesMap['Menengah']! + 1; // default fallback
        }
      }

      // 4. Assessment Sessions (Siswa Selesai Ujian, Rata-rata Skor, Recent Sessions)
      final List<dynamic> sessionsRes = studentIds.isEmpty ? [] : await client
          .from('assessment_sessions')
          .select('id, student_id, status, score, completed_at, phase, students!inner(class_id, classes(name))')
          .inFilter('student_id', studentIds)
          .order('completed_at', ascending: false);

      final completedSessions = sessionsRes.where((s) => s['status'] == 'completed').toList();
      
      final uniqueStudents = completedSessions.map((e) => e['student_id']).toSet();
      final siswaSelesaiUjian = uniqueStudents.length;

      double rataRataSkor = 0.0;
      if (completedSessions.isNotEmpty) {
        final sum = completedSessions.fold<double>(0.0, (prev, curr) {
           final s = curr['score'];
           return prev + (s is num ? s.toDouble() : 0.0);
        });
        rataRataSkor = sum / completedSessions.length;
      }

      // Ambil maksimal 5 recent sessions
      final recentList = <RecentSession>[];
      for (var s in sessionsRes.take(5)) {
        final st = s['students'] as Map<String, dynamic>?;
        final cl = st?['classes'] as Map<String, dynamic>?;
        recentList.add(RecentSession(
          id: s['id'].toString(),
          kelasNama: cl?['name']?.toString() ?? 'Tanpa Kelas',
          paketNama: s['phase']?.toString() ?? 'Asesmen',
          diakhiriPada: s['completed_at'] != null ? DateTime.parse(s['completed_at'].toString()) : DateTime.now(),
          jumlahHadir: 1, // Untuk individual session, hadir=1. Kalau kelas, harus grup. 
          totalSiswa: 1,
        ));
      }

      // 5. Timeline Stage
      final stagesRes = await client
          .from('school_assessment_stages')
          .select()
          .order('created_at', ascending: false)
          .limit(3); // Ambil 3 stage terbaru
          
      final timelineList = <TimelineStage>[];
      for (var st in stagesRes) {
        timelineList.add(TimelineStage(
          id: st['id'].toString(),
          namaFase: st['phase'].toString(),
          mulai: st['created_at'] != null ? DateTime.parse(st['created_at'].toString()) : DateTime.now(),
          selesai: st['stage_updated_at'] != null ? DateTime.parse(st['stage_updated_at'].toString()) : DateTime.now(),
          isAktif: st['current_stage'] != 'selesai',
        ));
      }

      // Update State
      state = state.copyWith(
        isLoading: false,
        stats: DashboardStats(
          totalSiswa: totalSiswa,
          totalKelas: totalKelas,
          siswaSelesaiUjian: siswaSelesaiUjian,
          rataRataSkor: rataRataSkor,
        ),
        demographics: DemographicsData(
          lakiLaki: lakiLaki,
          perempuan: perempuan,
          umur: umurMap,
          ses: sesMap,
        ),
        recentSessions: recentList,
        timelineStages: timelineList,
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
