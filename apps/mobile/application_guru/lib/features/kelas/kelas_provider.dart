import 'dart:developer';
import 'dart:math' as math;
import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/supabase/supabase_client.dart';
import '../sesi/aktif_sesi_provider.dart';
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

      // Ambil data downloadedClassIds dari SQLite
      final db = ref.read(databaseProvider);
      final offlineStudents = await db.select(db.siswaOfflineTable).get();
      final downloadedClasses = offlineStudents.map((s) => s.kelasId).toSet();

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

      state = state.copyWith(isLoading: false, kelas: realKelas, downloadedClassIds: downloadedClasses);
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

  void toggleClassSelection(String classId) {
    final currentSelection = Set<String>.from(state.selectedClassIds);
    if (currentSelection.contains(classId)) {
      currentSelection.remove(classId);
    } else {
      currentSelection.add(classId);
    }
    state = state.copyWith(selectedClassIds: currentSelection);
  }

  void toggleSelectAll() {
    if (state.selectedClassIds.length == state.kelas.length) {
      state = state.copyWith(selectedClassIds: {});
    } else {
      state = state.copyWith(selectedClassIds: state.kelas.map((k) => k.id).toSet());
    }
  }

  Future<void> downloadOfflineData() async {
    if (state.selectedClassIds.isEmpty) {
      state = state.copyWith(syncMessage: 'Gagal: Pilih minimal satu kelas untuk didownload.');
      return;
    }

    if (state.isDownloading) return;
    state = state.copyWith(isDownloading: true, syncMessage: 'Memulai unduhan data offline...');

    try {
      final client = SupabaseConfig.client;
      final selectedList = state.selectedClassIds.toList();

      log('[Kelas] Download offline untuk kelas: $selectedList');
      final response = await client.functions.invoke(
        'get-guru-data',
        body: {
          'type': 'download-offline',
          'selectedClassIds': selectedList,
        },
      );

      if (response.status != 200) {
        throw Exception('Edge function error: ${response.status}');
      }

      final data = response.data as Map<String, dynamic>;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Gagal mengambil data offline.');
      }

      final questions = (data['questions'] as List<dynamic>?) ?? [];
      final students = (data['students'] as List<dynamic>?) ?? [];

      // Metadata fase aktif dari edge function
      final String faseNama = data['phase']?.toString() ?? 'Fase Tidak Diketahui';
      final String? accessId = data['accessId']?.toString();
      final String? phaseRequestId = data['phaseRequestId']?.toString();
      final DateTime? validUntil = data['validUntil'] != null
          ? DateTime.tryParse(data['validUntil'].toString())
          : null;

      log('[Kelas] Berhasil unduh ${questions.length} soal dan ${students.length} siswa.');
      log('[Kelas] Fase: $faseNama, accessId: $accessId, validUntil: $validUntil');

      final db = ref.read(databaseProvider);
      
      // ⚠️ PENTING: Generate UUID unik untuk sesi ini — BUKAN nama fase!
      // Ini memastikan setiap download menghasilkan sesi yang benar-benar terpisah.
      final String newSesiId = const Uuid().v4();

      // Archive sesi lama sebelum membuat sesi baru (isolasi data antar sesi)
      await db.archiveSesiLama();

      final packagesData = (data['packages'] as List<dynamic>?) ?? [];
      final String displayPaketNama = packagesData.isNotEmpty
          ? packagesData.map((p) => p['name']?.toString() ?? '').where((n) => n.isNotEmpty).join(' • ')
          : faseNama;

      // Simpan metadata sesi baru ke database, terikat ke fase aktif Supabase
      await db.into(db.sesiTable).insertOnConflictUpdate(
        SesiTableCompanion.insert(
          id: newSesiId,
          kelasId: selectedList.first, // Kelas pertama sebagai referensi (multi-kelas)
          kelasNama: '${selectedList.length} Kelas',
          paketId: phaseRequestId ?? accessId ?? 'unknown',
          paketNama: displayPaketNama,
          faseUjian: faseNama,
          dimulaiPada: DateTime.now(),
          accessId: drift.Value(accessId),
          phaseRequestId: drift.Value(phaseRequestId),
          validUntil: drift.Value(validUntil),
        ),
      );

      // Gunakan batch untuk insert paket, soal, dan siswa dengan sesiId yang benar
      await db.batch((batch) {
        // 1. Simpan Metadata Seluruh Paket Asesmen Aktif
        for (var p in packagesData) {
          final pMap = p as Map<String, dynamic>;
          final lvls = pMap['levels'] ?? [];
          batch.insert(
            db.paketOfflineTable,
            PaketOfflineTableCompanion.insert(
              id: pMap['id'].toString(),
              sesiId: newSesiId,
              nama: pMap['name']?.toString() ?? 'Paket Asesmen',
              subjectArea: pMap['subject_area']?.toString() ?? 'literasi',
              totalLevel: (pMap['total_levels'] as num?)?.toInt() ?? 0,
              totalSoal: (pMap['total_questions'] as num?)?.toInt() ?? 0,
              levelsJson: jsonEncode(lvls),
            ),
            mode: drift.InsertMode.insertOrReplace,
          );
        }

        // 2. Simpan Soal — sertakan levelId dan kategoriId
        for (var q in questions) {
          String opsiA = '';
          String opsiB = '';
          String opsiC = '';
          String opsiD = '';
          
          if (q['options'] != null && q['options'] is List) {
            final opts = q['options'] as List;
            if (opts.isNotEmpty) opsiA = opts[0].toString();
            if (opts.length > 1) opsiB = opts[1].toString();
            if (opts.length > 2) opsiC = opts[2].toString();
            if (opts.length > 3) opsiD = opts[3].toString();
          }

          String jawabanBenar = '';
          if (q['correct_answer'] != null) {
            if (q['correct_answer'] is Map || q['correct_answer'] is List) {
              jawabanBenar = jsonEncode(q['correct_answer']);
            } else {
              jawabanBenar = q['correct_answer'].toString();
            }
          }

          batch.insert(
            db.soalOfflineTable,
            SoalOfflineTableCompanion.insert(
              id: q['id'].toString(),
              sesiId: newSesiId, // ✅ UUID yang benar
              pertanyaan: q['question_text']?.toString() ?? '',
              opsiA: opsiA,
              opsiB: opsiB,
              opsiC: opsiC,
              opsiD: drift.Value(opsiD),
              jawabanBenar: jawabanBenar,
              nomorUrut: (q['order_index'] as num?)?.toInt() ?? 0,
              levelId: drift.Value(q['level_id']?.toString()),
              kategoriId: drift.Value(q['category_id']?.toString()),
            ),
            mode: drift.InsertMode.insertOrReplace,
          );
        }

        // Simpan Siswa — gunakan newSesiId (UUID) + nisn sebagai username
        final rng = math.Random();
        for (var s in students) {
          final pin = (rng.nextInt(900000) + 100000).toString();

          batch.insert(
            db.siswaOfflineTable,
            SiswaOfflineTableCompanion.insert(
              id: s['id'].toString(),
              sesiId: newSesiId, // ✅ UUID yang benar
              namaLengkap: s['full_name']?.toString() ?? 'Tanpa Nama',
              username: s['nisn']?.toString() ?? 'siswa_${s['id'].toString().substring(0, 8)}',
              pin: pin,
              kelasId: s['class_id'].toString(),
            ),
            mode: drift.InsertMode.insertOrReplace,
          );
        }
      });

      // Update downloadedClassIds di state
      final newDownloaded = Set<String>.from(state.downloadedClassIds);
      newDownloaded.addAll(selectedList);

      state = state.copyWith(
        isDownloading: false, 
        syncMessage: 'Berhasil mengunduh data untuk ${selectedList.length} kelas. Sesi ujian siap!',
        downloadedClassIds: newDownloaded,
        selectedClassIds: {}, // Reset seleksi setelah sukses
      );

      // Refresh provider sesi aktif agar mengambil data terbaru dari database
      ref.read(aktifSesiProvider.notifier).refresh();

    } catch (e) {
      log('[Kelas] Download Error: $e');
      state = state.copyWith(
        isDownloading: false, 
        syncMessage: 'Gagal mengunduh data: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }
}
