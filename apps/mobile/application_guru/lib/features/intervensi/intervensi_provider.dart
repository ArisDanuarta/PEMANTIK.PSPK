import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/supabase/supabase_client.dart';
import '../auth/auth_provider.dart';
import 'intervensi_state.dart';

part 'intervensi_provider.g.dart';

@riverpod
class IntervensiNotifier extends _$IntervensiNotifier {
  @override
  IntervensiState build() {
    Future.microtask(() => _fetchData());
    return const IntervensiState(isLoading: true);
  }

  Future<void> _fetchData() async {
    try {
      final client = SupabaseConfig.client;

      final teacherSession = await Auth.getTeacherSession();
      if (teacherSession == null) throw Exception('Sesi guru tidak ditemukan');
      
      final currentUserId = teacherSession['id'].toString();

      // 1. Ambil data stages yang aktif
      final stagesRes = await client
          .from('school_assessment_stages')
          .select('id, phase, current_stage');
          
      // Filter yang sedang di tahap intervensi
      final activeStagesData = stagesRes.where((s) => s['current_stage'] == 'intervensi').toList();

      // 2. Ambil riwayat laporan intervensi milik sekolah ini
      final historyRes = await client
          .from('interventions')
          .select('id, phase, kondisi_awal, upaya_dilakukan, perubahan_signifikan, alasan_bermakna, created_at, stage_id, submitted_by, intervention_tag_links(intervention_tags(name))')
          .order('created_at', ascending: false);

      // Cek mana saja active stage yang sudah pernah kita (guru ini) submit
      final activeStagesList = <ActiveStageModel>[];
      
      // Ambil stage unik (di web menggunakan Map by phase, kita ikuti)
      final uniquePhases = <String, Map<String, dynamic>>{};
      for (var st in activeStagesData) {
         uniquePhases[st['phase'].toString()] = st;
      }
      
      for (var st in uniquePhases.values) {
        final stageId = st['id'].toString();
        // Cek apakah di historyRes ada intervention dengan stage_id == st['id'] DAN submitted_by == currentUserId
        final isSubmitted = historyRes.any((h) => 
            h['stage_id']?.toString() == stageId && 
            h['submitted_by']?.toString() == currentUserId
        );

        activeStagesList.add(ActiveStageModel(
          id: stageId,
          phase: st['phase'].toString(),
          isSubmittedByMe: isSubmitted,
        ));
      }

      // 3. Mapping history
      final historyList = <IntervensiModel>[];
      for (var h in historyRes) {
        final tagsLinks = h['intervention_tag_links'] as List<dynamic>? ?? [];
        final tags = <String>[];
        for (var t in tagsLinks) {
          final tagObj = t['intervention_tags'];
          if (tagObj != null && tagObj['name'] != null) {
            tags.add(tagObj['name'].toString());
          }
        }

        historyList.add(IntervensiModel(
          id: h['id'].toString(),
          phase: h['phase'].toString(),
          kondisiAwal: h['kondisi_awal']?.toString() ?? '',
          upayaDilakukan: h['upaya_dilakukan']?.toString() ?? '',
          perubahanSignifikan: h['perubahan_signifikan']?.toString() ?? '',
          alasanBermakna: h['alasan_bermakna']?.toString() ?? '',
          createdAt: h['created_at'] != null ? DateTime.parse(h['created_at'].toString()) : DateTime.now(),
          tags: tags,
        ));
      }

      state = state.copyWith(
        isLoading: false,
        activeStages: activeStagesList,
        history: historyList,
        error: null, // clear error
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat data intervensi: $e',
      );
    }
  }

  Future<bool> submitIntervensi({
    required String stageId,
    required String phase,
    required String kondisiAwal,
    required String upaya,
    required String perubahan,
    required String alasan,
  }) async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      final client = SupabaseConfig.client;
      final teacherSession = await Auth.getTeacherSession();
      if (teacherSession == null) throw Exception('Sesi guru tidak ditemukan');
      
      final schoolId = teacherSession['school_id'];
      final userId = teacherSession['id'];

      await client.from('interventions').insert({
        'school_id': schoolId,
        'phase': phase,
        'stage_id': stageId,
        'kondisi_awal': kondisiAwal,
        'upaya_dilakukan': upaya,
        'perubahan_signifikan': perubahan,
        'alasan_bermakna': alasan,
        'submitted_by': userId,
      });

      // Refresh data setelah insert berhasil
      await _fetchData();
      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Gagal menyimpan laporan: $e',
      );
      return false;
    }
  }

  void refresh() {
    _fetchData();
  }
}
