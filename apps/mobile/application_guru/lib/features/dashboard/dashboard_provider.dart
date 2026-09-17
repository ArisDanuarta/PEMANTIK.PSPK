import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/supabase/supabase_client.dart';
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

      // Gunakan Edge Function get-guru-data (service role, bypass RLS)
      // Ini PERSIS sama dengan pendekatan web yang sudah terbukti bekerja
      log('[Dashboard] Memanggil Edge Function get-guru-data...');
      
      final response = await client.functions.invoke(
        'get-guru-data',
        body: {'type': 'dashboard'},
      );

      if (response.status != 200) {
        throw Exception('Edge function error: ${response.status} - ${response.data}');
      }

      final data = response.data as Map<String, dynamic>;
      log('[Dashboard] Response: classIds=${data['classIds']}, totalKelas=${data['totalKelas']}');

      final classIds = (data['classIds'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [];

      if (classIds.isEmpty) {
        log('[Dashboard] Guru belum memiliki kelas.');
        state = state.copyWith(
          isLoading: false,
          stats: DashboardStats(totalSiswa: 0, totalKelas: 0, siswaSelesaiUjian: 0, rataRataSkor: 0.0),
          demographics: DemographicsData(lakiLaki: 0, perempuan: 0, umur: {}, ses: {}),
          recentSessions: [],
          timelineStages: [],
        );
        return;
      }

      final totalKelas = (data['totalKelas'] as num?)?.toInt() ?? classIds.length;
      final studentsRes = (data['students'] as List<dynamic>?) ?? [];
      final sessionsRes = (data['sessions'] as List<dynamic>?) ?? [];
      final stagesRes = (data['stages'] as List<dynamic>?) ?? [];

      log('[Dashboard] Siswa: ${studentsRes.length}, Sesi: ${sessionsRes.length}');

      // Proses statistik siswa
      final totalSiswa = studentsRes.length;
      int lakiLaki = 0;
      int perempuan = 0;
      final umurMap = <String, int>{};
      final sesMap = {'Bawah': 0, 'Menengah': 0, 'Atas': 0};

      final now = DateTime.now();
      for (var s in studentsRes) {
        if (s['gender'] == 'L' || s['gender'] == 'l') {
          lakiLaki++;
        } else if (s['gender'] == 'P' || s['gender'] == 'p') {
          perempuan++;
        }

        if (s['birth_date'] != null) {
          try {
            final bd = DateTime.parse(s['birth_date'].toString());
            final age = now.year - bd.year;
            final key = '$age Thn';
            umurMap[key] = (umurMap[key] ?? 0) + 1;
          } catch (_) {}
        }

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
          sesMap['Menengah'] = sesMap['Menengah']! + 1;
        }
      }

      // Proses sesi asesmen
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

      // Recent sessions (5 terakhir)
      final recentList = <RecentSession>[];
      for (var s in sessionsRes.take(5)) {
        final st = s['students'] as Map<String, dynamic>?;
        final cl = st?['classes'] as Map<String, dynamic>?;
        recentList.add(RecentSession(
          id: s['id'].toString(),
          kelasNama: cl?['name']?.toString() ?? 'Tanpa Kelas',
          paketNama: s['phase']?.toString() ?? 'Asesmen',
          diakhiriPada: s['completed_at'] != null
              ? DateTime.parse(s['completed_at'].toString())
              : DateTime.now(),
          jumlahHadir: 1,
          totalSiswa: 1,
        ));
      }

      // Timeline stages
      final timelineList = <TimelineStage>[];
      for (var st in stagesRes) {
        timelineList.add(TimelineStage(
          id: st['id'].toString(),
          namaFase: st['phase']?.toString() ?? 'Fase 1',
          currentStage: st['current_stage']?.toString() ?? 'persiapan_akun',
          mulai: st['created_at'] != null
              ? DateTime.parse(st['created_at'].toString())
              : DateTime.now(),
          selesai: st['stage_updated_at'] != null
              ? DateTime.parse(st['stage_updated_at'].toString())
              : DateTime.now(),
          isAktif: st['current_stage'] != 'selesai',
        ));
      }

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
        error: 'Gagal memuat data dashboard: $e',
      );
    }
  }

  void refresh() {
    state = state.copyWith(isLoading: true, error: null);
    Future.microtask(() => _fetchData());
  }
}
