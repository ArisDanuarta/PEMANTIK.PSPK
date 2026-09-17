import 'dart:developer';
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

      final response = await client.functions.invoke(
        'get-guru-data',
        body: {'type': 'intervensi'},
      );

      if (response.status != 200) {
        throw Exception('Edge function error: ${response.status}');
      }

      final data = response.data as Map<String, dynamic>;
      final activeStagesData = (data['activeStages'] as List<dynamic>?) ?? [];
      final historyRes = (data['history'] as List<dynamic>?) ?? [];

      // Cek mana saja active stage yang sudah pernah kita (guru ini) submit
      final activeStagesList = <ActiveStageModel>[];
      
      // Ambil stage unik
      final uniquePhases = <String, Map<String, dynamic>>{};
      for (var st in activeStagesData) {
         uniquePhases[st['phase'].toString()] = st as Map<String, dynamic>;
      }
      
      for (var st in uniquePhases.values) {
        final phaseStr = st['phase'].toString();
        
        // Cari SEMUA stage id yang aktif untuk phase ini
        final activeStageIdsForPhase = activeStagesData
            .where((s) => s['phase'].toString() == phaseStr)
            .map((s) => s['id'].toString())
            .toList();

        // Cek apakah di historyRes ada intervention dengan stage_id yang aktif DAN submitted_by == currentUserId
        final isSubmitted = historyRes.any((h) {
          final hStageId = h['stage_id']?.toString();
          return hStageId != null && 
                 activeStageIdsForPhase.contains(hStageId) && 
                 h['submitted_by']?.toString() == currentUserId;
        });

        activeStagesList.add(ActiveStageModel(
          id: st['id'].toString(), // Gunakan salah satu ID untuk submit
          phase: phaseStr,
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
    required List<String> tags,
  }) async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      final client = SupabaseConfig.client;
      final teacherSession = await Auth.getTeacherSession();
      if (teacherSession == null) throw Exception('Sesi guru tidak ditemukan');
      
      final schoolId = teacherSession['school_id'];
      final userId = teacherSession['id'];

      // Fetch community_id for this school
      final schoolRes = await client
          .from('schools')
          .select('community_id')
          .eq('id', schoolId)
          .maybeSingle();
          
      final communityId = schoolRes != null ? schoolRes['community_id'] : null;

      final newIntervention = await client.from('interventions').insert({
        'school_id': schoolId,
        'community_id': ?communityId,
        'phase': phase,
        'stage_id': stageId,
        'kondisi_awal': kondisiAwal,
        'upaya_dilakukan': upaya,
        'perubahan_signifikan': perubahan,
        'alasan_bermakna': alasan,
        'submitted_by': userId,
      }).select('id').single();

      final interventionId = newIntervention['id'];

      // Proses Tags
      if (tags.isNotEmpty) {
        for (final tagName in tags) {
          final trimmed = tagName.trim();
          if (trimmed.isEmpty) continue;

          String? tagId;
          try {
            // Coba insert tag baru
            final tagRes = await client.from('intervention_tags').insert({
              'name': trimmed,
              'created_by': userId,
            }).select('id').single();
            tagId = tagRes['id'];
          } catch (e) {
            // Jika duplicate/error, coba fetch tag yang sudah ada
            try {
              final fetchRes = await client.from('intervention_tags')
                  .select('id')
                  .eq('name', trimmed)
                  .single();
              tagId = fetchRes['id'];
            } catch (e2) {
              log('Gagal resolve tag $trimmed: $e2');
            }
          }

          if (tagId != null) {
            try {
              await client.from('intervention_tag_links').insert({
                'intervention_id': interventionId,
                'tag_id': tagId,
              });
            } catch (e3) {
              log('Gagal insert tag_link: $e3');
            }
          }
        }
      }

      // Refresh data setelah insert berhasil
      await _fetchData();
      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e, stack) {
      log('[IntervensiProvider] ERROR submitIntervensi: $e');
      log('[IntervensiProvider] Stacktrace: $stack');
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
