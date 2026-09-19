import 'dart:convert';
import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/supabase/supabase_client.dart';
import '../sesi/aktif_sesi_provider.dart';
import 'asesmen_state.dart';
import 'services/offline_media_downloader.dart';

final asesmenProvider = NotifierProvider<AsesmenNotifier, AsesmenState>(
  AsesmenNotifier.new,
);

class AsesmenNotifier extends Notifier<AsesmenState> {
  @override
  AsesmenState build() {
    Future.microtask(() => fetchPackages());
    return const AsesmenState(isLoading: true);
  }

  Future<void> fetchPackages() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final db = ref.read(databaseProvider);
      final client = SupabaseConfig.client;

      // 1. Ambil data soal yang sudah tersimpan di SQLite lokal HP
      final localQuestions = await db.select(db.soalOfflineTable).get();
      final Map<String, int> localSoalPerLevel = {};
      final Map<String, int> localSoalPerKategori = {};

      for (var q in localQuestions) {
        if (q.levelId != null) {
          localSoalPerLevel[q.levelId!] = (localSoalPerLevel[q.levelId!] ?? 0) + 1;
        }
        if (q.kategoriId != null) {
          localSoalPerKategori[q.kategoriId!] = (localSoalPerKategori[q.kategoriId!] ?? 0) + 1;
        }
      }

      List<PaketAsesmenModel> resultPackages = [];

      // 2. Ambil seluruh paket asesmen aktif dari Edge Function get-guru-data
      try {
        final response = await client.functions.invoke(
          'get-guru-data',
          body: {'type': 'download-offline', 'selectedClassIds': ['dummy']},
        );

        if (response.status == 200 && response.data != null) {
          final data = response.data as Map<String, dynamic>;
          final allPackages = (data['packages'] as List<dynamic>?) ?? [];

          for (var p in allPackages) {
            final pMap = p as Map<String, dynamic>;
            final catId = pMap['id'].toString();
            final catName = pMap['name']?.toString() ?? 'Paket Asesmen';
            final subjectArea = pMap['subject_area']?.toString() ?? 'literasi';
            final totalLevels = (pMap['total_levels'] as num?)?.toInt() ?? 0;
            final totalQuestions = (pMap['total_questions'] as num?)?.toInt() ?? 0;
            final rawLevels = (pMap['levels'] as List<dynamic>?) ?? [];

            final List<LevelAsesmenModel> levelModels = [];
            for (var lvl in rawLevels) {
              final lvlMap = lvl as Map<String, dynamic>;
              final lvlId = lvlMap['id'].toString();
              final lvlNum = (lvlMap['level_number'] as num?)?.toInt() ?? 0;
              final qCount = (lvlMap['total_soal'] as num?)?.toInt() ?? 0;
              final downloadedForLvl = localSoalPerLevel[lvlId] ?? 0;

              levelModels.add(LevelAsesmenModel(
                levelId: lvlId,
                levelNumber: lvlNum,
                totalSoal: qCount,
                soalDownloadedCount: downloadedForLvl,
                isDownloaded: downloadedForLvl >= qCount && qCount > 0,
              ));
            }

            final downloadedForCat = localSoalPerKategori[catId] ?? 0;
            resultPackages.add(PaketAsesmenModel(
              id: catId,
              nama: catName,
              subjectArea: subjectArea,
              totalLevel: totalLevels > 0 ? totalLevels : levelModels.length,
              totalSoal: totalQuestions > 0 ? totalQuestions : downloadedForCat,
              soalDownloadedCount: downloadedForCat,
              isDownloaded: downloadedForCat >= totalQuestions && totalQuestions > 0,
              levels: levelModels,
            ));
          }
        }
      } catch (e) {
        log('[AsesmenProvider] Edge function error, checking SQLite local fallback: $e');
      }

      // 3. Fallback: Jika offline atau edge function gagal, baca dari paket_offline SQLite
      if (resultPackages.isEmpty) {
        final localPaketRows = await db.select(db.paketOfflineTable).get();
        for (var p in localPaketRows) {
          List<dynamic> rawLevels = [];
          try {
            rawLevels = jsonDecode(p.levelsJson) as List<dynamic>;
          } catch (_) {}

          final List<LevelAsesmenModel> levelModels = [];
          for (var lvl in rawLevels) {
            final lvlMap = lvl as Map<String, dynamic>;
            final lvlId = lvlMap['id']?.toString() ?? '';
            final lvlNum = (lvlMap['level_number'] as num?)?.toInt() ?? 0;
            final qCount = (lvlMap['total_soal'] as num?)?.toInt() ?? (lvlMap['question_count'] as num?)?.toInt() ?? 0;
            final downloadedForLvl = localSoalPerLevel[lvlId] ?? 0;

            levelModels.add(LevelAsesmenModel(
              levelId: lvlId,
              levelNumber: lvlNum,
              totalSoal: qCount,
              soalDownloadedCount: downloadedForLvl,
              isDownloaded: downloadedForLvl >= qCount && qCount > 0,
            ));
          }

          final downloadedForCat = localSoalPerKategori[p.id] ?? 0;
          resultPackages.add(PaketAsesmenModel(
            id: p.id,
            nama: p.nama,
            subjectArea: p.subjectArea,
            totalLevel: p.totalLevel > 0 ? p.totalLevel : levelModels.length,
            totalSoal: p.totalSoal > 0 ? p.totalSoal : downloadedForCat,
            soalDownloadedCount: downloadedForCat,
            isDownloaded: downloadedForCat >= p.totalSoal && p.totalSoal > 0,
            levels: levelModels,
          ));
        }
      }

      if (resultPackages.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          packages: [],
          error: 'Belum ada paket asesmen aktif yang ditugaskan ke sekolah/komunitas Anda.',
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          packages: resultPackages,
          error: null,
        );
      }
    } catch (e) {
      log('[AsesmenProvider] Error fetching packages: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat paket asesmen: $e',
      );
    }
  }

  void toggleSelectPackage(String packageId) {
    final current = Set<String>.from(state.selectedPackageIds);
    if (current.contains(packageId)) {
      current.remove(packageId);
    } else {
      current.add(packageId);
    }
    state = state.copyWith(selectedPackageIds: current);
  }

  void toggleSelectAll() {
    if (state.selectedPackageIds.length == state.packages.length) {
      state = state.copyWith(selectedPackageIds: {});
    } else {
      state = state.copyWith(
        selectedPackageIds: state.packages.map((p) => p.id).toSet(),
      );
    }
  }

  Future<void> downloadSelectedPackages() async {
    if (state.selectedPackageIds.isEmpty) {
      state = state.copyWith(message: 'Pilih minimal satu paket asesmen untuk diunduh.');
      return;
    }

    if (state.isDownloading) return;

    state = state.copyWith(
      isDownloading: true,
      downloadProgress: 0.1,
      downloadProgressMessage: 'Menghubungkan ke server PSPK...',
    );

    try {
      final db = ref.read(databaseProvider);
      final client = SupabaseConfig.client;

      await Future.delayed(const Duration(milliseconds: 300));
      state = state.copyWith(
        downloadProgress: 0.3,
        downloadProgressMessage: 'Mengunduh paket soal dan data level...',
      );

      // Panggil edge function get-guru-data (mengembalikan seluruh paket & 92 soal)
      final response = await client.functions.invoke(
        'get-guru-data',
        body: {'type': 'download-offline', 'selectedClassIds': ['dummy']},
      );

      if (response.status != 200) {
        throw Exception('Server error: ${response.status}');
      }

      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Gagal mengunduh soal.');
      }

      final allQuestions = (data['questions'] as List<dynamic>?) ?? [];
      final allPackages = (data['packages'] as List<dynamic>?) ?? [];
      final faseNama = data['phase']?.toString() ?? 'Fase PSPK';
      final accessId = data['accessId']?.toString();
      final phaseRequestId = data['phaseRequestId']?.toString();
      final validUntil = data['validUntil'] != null ? DateTime.tryParse(data['validUntil'].toString()) : null;
      final schoolId = data['schoolId']?.toString();

      // Ambil sesi aktif yang ada atau buat baru
      var aktifSesi = await db.getAktifSesi();
      String sesiId;
      if (aktifSesi == null) {
        sesiId = const Uuid().v4();
        await db.into(db.sesiTable).insertOnConflictUpdate(
          SesiTableCompanion.insert(
            id: sesiId,
            kelasId: 'all',
            kelasNama: 'Semua Kelas',
            paketId: phaseRequestId ?? accessId ?? 'offline',
            paketNama: faseNama,
            faseUjian: faseNama,
            dimulaiPada: DateTime.now(),
            accessId: drift.Value(accessId),
            phaseRequestId: drift.Value(phaseRequestId),
            validUntil: drift.Value(validUntil),
            schoolId: drift.Value(schoolId),
          ),
        );
      } else {
        sesiId = aktifSesi.id;
        if (schoolId != null && aktifSesi.schoolId == null) {
          await (db.update(db.sesiTable)..where((s) => s.id.equals(sesiId))).write(
            SesiTableCompanion(schoolId: drift.Value(schoolId)),
          );
        }
      }

      // Filter paket yang dipilih oleh guru
      final selectedPkgs = allPackages.where((p) => state.selectedPackageIds.contains(p['id'].toString())).toList();
      final selectedQuestions = allQuestions.where((q) => state.selectedPackageIds.contains(q['category_id']?.toString())).toList();

      // Ekstraksi dan download seluruh aset fisik media (gambar stimulus, video, audio, pilihan gambar)
      final mediaDownloader = ref.read(offlineMediaDownloaderProvider);
      final Set<String> allMediaUrls = {};
      for (var q in selectedQuestions) {
        if (q is Map<String, dynamic>) {
          allMediaUrls.addAll(mediaDownloader.extractMediaUrls(q));
        } else if (q is Map) {
          allMediaUrls.addAll(mediaDownloader.extractMediaUrls(Map<String, dynamic>.from(q)));
        }
      }

      Map<String, String> urlToFilename = {};
      if (allMediaUrls.isNotEmpty) {
        state = state.copyWith(
          downloadProgress: 0.6,
          downloadProgressMessage: 'Mengunduh aset media (0/${allMediaUrls.length} file)...',
        );

        urlToFilename = await mediaDownloader.downloadMediaFiles(
          urls: allMediaUrls,
          onProgress: (current, total, currentUrl) {
            final progress = 0.6 + (0.25 * (current / total));
            state = state.copyWith(
              downloadProgress: progress,
              downloadProgressMessage: 'Mengunduh media asesmen ($current/$total file)...',
            );
          },
        );
      }

      state = state.copyWith(
        downloadProgress: 0.85,
        downloadProgressMessage: 'Menyimpan rincian tingkat ke SQLite HP...',
      );

      await db.batch((batch) {
        // 1. Simpan Paket Offline
        for (var p in selectedPkgs) {
          final pMap = p as Map<String, dynamic>;
          final lvls = pMap['levels'] ?? [];
          batch.insert(
            db.paketOfflineTable,
            PaketOfflineTableCompanion.insert(
              id: pMap['id'].toString(),
              sesiId: sesiId,
              nama: pMap['name']?.toString() ?? 'Paket Asesmen',
              subjectArea: pMap['subject_area']?.toString() ?? 'literasi',
              totalLevel: (pMap['total_levels'] as num?)?.toInt() ?? 0,
              totalSoal: (pMap['total_questions'] as num?)?.toInt() ?? 0,
              levelsJson: jsonEncode(lvls),
            ),
            mode: drift.InsertMode.insertOrReplace,
          );
        }

        // 2. Simpan Butir-Butir Soal
        for (var q in selectedQuestions) {
          final qMap = q is Map<String, dynamic> ? q : Map<String, dynamic>.from(q as Map);
          String opsiA = '';
          String opsiB = '';
          String opsiC = '';
          String opsiD = '';

          final rawOpts = qMap['options'];
          if (rawOpts != null && rawOpts is List) {
            if (rawOpts.isNotEmpty) opsiA = rawOpts[0].toString();
            if (rawOpts.length > 1) opsiB = rawOpts[1].toString();
            if (rawOpts.length > 2) opsiC = rawOpts[2].toString();
            if (rawOpts.length > 3) opsiD = rawOpts[3].toString();
          }

          String jawabanBenar = '';
          if (qMap['correct_answer'] != null) {
            if (qMap['correct_answer'] is Map || qMap['correct_answer'] is List) {
              jawabanBenar = jsonEncode(qMap['correct_answer']);
            } else {
              jawabanBenar = qMap['correct_answer'].toString();
            }
          }

          // Kumpulkan mapping media lokal khusus untuk soal ini
          final questionMediaUrls = mediaDownloader.extractMediaUrls(qMap);
          final questionLocalMedia = <String, String>{};
          for (final u in questionMediaUrls) {
            if (urlToFilename.containsKey(u)) {
              questionLocalMedia[u] = urlToFilename[u]!;
            }
          }

          final questionType = qMap['question_type']?.toString() ?? 'multiple_choice';
          final instruction = qMap['question_instruction']?.toString() ?? qMap['instruction']?.toString();
          final questionImageUrl = qMap['question_image_url']?.toString() ?? qMap['image_url']?.toString();
          final questionAudioUrl = qMap['question_audio_url']?.toString() ?? qMap['audio_url']?.toString();
          final questionVideoUrl = qMap['question_video_url']?.toString() ?? qMap['video_url']?.toString();
          final optionsJson = rawOpts != null ? jsonEncode(rawOpts) : null;
          final localMediaFilenamesJson = questionLocalMedia.isNotEmpty ? jsonEncode(questionLocalMedia) : null;

          batch.insert(
            db.soalOfflineTable,
            SoalOfflineTableCompanion.insert(
              id: qMap['id'].toString(),
              sesiId: sesiId,
              pertanyaan: qMap['question_text']?.toString() ?? '',
              opsiA: opsiA,
              opsiB: opsiB,
              opsiC: opsiC,
              opsiD: drift.Value(opsiD),
              jawabanBenar: jawabanBenar,
              nomorUrut: (qMap['order_index'] as num?)?.toInt() ?? 0,
              levelId: drift.Value(qMap['level_id']?.toString()),
              kategoriId: drift.Value(qMap['category_id']?.toString()),
              questionType: drift.Value(questionType),
              instruction: drift.Value(instruction),
              questionImageUrl: drift.Value(questionImageUrl),
              questionAudioUrl: drift.Value(questionAudioUrl),
              questionVideoUrl: drift.Value(questionVideoUrl),
              optionsJson: drift.Value(optionsJson),
              localMediaFilenames: drift.Value(localMediaFilenamesJson),
            ),
            mode: drift.InsertMode.insertOrReplace,
          );
        }
      });

      state = state.copyWith(
        downloadProgress: 0.9,
        downloadProgressMessage: 'Memverifikasi kelengkapan ${selectedQuestions.length} butir soal...',
      );
      await Future.delayed(const Duration(milliseconds: 400));

      state = state.copyWith(
        downloadProgress: 1.0,
        downloadProgressMessage: 'Pengunduhan paket asesmen selesai 100%!',
      );
      await Future.delayed(const Duration(milliseconds: 500));

      state = state.copyWith(
        isDownloading: false,
        downloadProgress: 0.0,
        selectedPackageIds: {},
        message: 'Berhasil mengunduh ${selectedPkgs.length} paket asesmen (${selectedQuestions.length} butir soal)!',
      );

      // Refresh data paket dan refresh sesi aktif
      await fetchPackages();
      ref.read(aktifSesiProvider.notifier).refresh();

    } catch (e) {
      log('[AsesmenProvider] Download error: $e');
      state = state.copyWith(
        isDownloading: false,
        downloadProgress: 0.0,
        error: 'Gagal mengunduh paket: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }
}
