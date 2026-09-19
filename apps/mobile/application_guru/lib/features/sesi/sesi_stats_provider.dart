import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/supabase/supabase_client.dart';
import '../kelas/kelas_provider.dart';

class LevelDetail {
  final String levelId;
  final int levelNumber;
  final int totalSoal;
  final int soalDownloadedCount;
  final bool isDownloaded;

  const LevelDetail({
    required this.levelId,
    required this.levelNumber,
    required this.totalSoal,
    this.soalDownloadedCount = 0,
    this.isDownloaded = true,
  });
}

class PaketDetail {
  final String id; // category_id
  final String nama;
  final String subjectArea; // 'literasi' | 'numerasi'
  final int totalLevel;
  final int totalSoal;
  final int soalDownloadedCount;
  final bool isDownloaded;
  final List<LevelDetail> levels;

  const PaketDetail({
    required this.id,
    required this.nama,
    required this.subjectArea,
    required this.totalLevel,
    required this.totalSoal,
    required this.soalDownloadedCount,
    required this.isDownloaded,
    required this.levels,
  });
}

class KelasSiapDetail {
  final String kelasId;
  final String namaKelas;
  final int jumlahSiswa;

  const KelasSiapDetail({
    required this.kelasId,
    required this.namaKelas,
    required this.jumlahSiswa,
  });
}

class SesiStats {
  final int totalSiswa;
  final int totalSoal;
  final int totalLevel;
  final List<PaketDetail> packages;
  final List<LevelDetail> levels; // Flat list for legacy support
  final List<KelasSiapDetail> kelasSiap;

  const SesiStats({
    required this.totalSiswa,
    required this.totalSoal,
    required this.totalLevel,
    required this.packages,
    required this.levels,
    this.kelasSiap = const [],
  });
}

final sesiStatsProvider = FutureProvider.family<SesiStats, String>((ref, sesiId) async {
  final db = ref.watch(databaseProvider);
  
  // 1. Ambil data Siswa Offline & Kelas Siap
  final offlineStudents = await (db.select(db.siswaOfflineTable)
    ..where((s) => s.sesiId.equals(sesiId))).get();
  final totalSiswa = offlineStudents.length;

  final Map<String, int> siswaPerKelas = {};
  for (var s in offlineStudents) {
    siswaPerKelas[s.kelasId] = (siswaPerKelas[s.kelasId] ?? 0) + 1;
  }

  final kelasList = ref.watch(kelasProvider).kelas;
  final List<KelasSiapDetail> kelasSiap = [];
  siswaPerKelas.forEach((kId, count) {
    final match = kelasList.where((k) => k.id == kId).firstOrNull;
    final nama = match?.nama ?? 'Kelas ${kId.length > 6 ? kId.substring(0, 6) : kId}';
    kelasSiap.add(KelasSiapDetail(
      kelasId: kId,
      namaKelas: nama,
      jumlahSiswa: count,
    ));
  });
  kelasSiap.sort((a, b) => a.namaKelas.compareTo(b.namaKelas));

  // 2. Cek apakah ada data di tabel paket_offline
  final localPaketRows = await db.getPaketBySesi(sesiId);

  // Ambil rincian soal yang sudah tersimpan di SQLite lokal untuk sesi ini
  final allOfflineQuestions = await (db.select(db.soalOfflineTable)
    ..where((q) => q.sesiId.equals(sesiId))).get();

  final Map<String, int> soalPerLevel = {};
  final Map<String, int> soalPerKategori = {};
  for (var q in allOfflineQuestions) {
    if (q.levelId != null) {
      soalPerLevel[q.levelId!] = (soalPerLevel[q.levelId!] ?? 0) + 1;
    }
    if (q.kategoriId != null) {
      soalPerKategori[q.kategoriId!] = (soalPerKategori[q.kategoriId!] ?? 0) + 1;
    }
  }

  List<PaketDetail> packages = [];

  if (localPaketRows.isNotEmpty) {
    // A. Baca langsung dari SQLite lokal guru
    for (var p in localPaketRows) {
      List<dynamic> rawLevels = [];
      try {
        rawLevels = jsonDecode(p.levelsJson) as List<dynamic>;
      } catch (_) {}

      final List<LevelDetail> levels = [];
      int downloadedInPaket = 0;

      for (var l in rawLevels) {
        final lMap = l as Map<String, dynamic>;
        final lId = lMap['id']?.toString() ?? '';
        final lNum = (lMap['level_number'] as num?)?.toInt() ?? 0;
        final targetCount = (lMap['total_soal'] as num?)?.toInt() ?? (lMap['question_count'] as num?)?.toInt() ?? 0;
        final downloadedCount = soalPerLevel[lId] ?? 0;
        downloadedInPaket += downloadedCount;

        levels.add(LevelDetail(
          levelId: lId,
          levelNumber: lNum,
          totalSoal: targetCount > 0 ? targetCount : downloadedCount,
          soalDownloadedCount: downloadedCount,
          isDownloaded: downloadedCount > 0,
        ));
      }

      final isDownloaded = downloadedInPaket > 0;
      packages.add(PaketDetail(
        id: p.id,
        nama: p.nama,
        subjectArea: p.subjectArea,
        totalLevel: p.totalLevel > 0 ? p.totalLevel : levels.length,
        totalSoal: p.totalSoal > 0 ? p.totalSoal : downloadedInPaket,
        soalDownloadedCount: downloadedInPaket,
        isDownloaded: isDownloaded,
        levels: levels,
      ));
    }
  } else {
    // B. Belum ada di paket_offline — coba fetch dari Supabase untuk mendapatkan paket aktif sekolah
    try {
      final supa = SupabaseConfig.client;
      // Ambil active access sekolah ini
      final accessRes = await supa
          .from('assessment_access')
          .select('category_id, question_categories(id, name, subject_area)')
          .eq('target_type', 'school')
          .eq('is_active', true);

      final List<dynamic> accessList = (accessRes as List<dynamic>?) ?? [];
      final List<String> catIds = [];
      final Map<String, Map<String, dynamic>> catMap = {};

      for (var item in accessList) {
        final cat = item['question_categories'] as Map<String, dynamic>?;
        if (cat != null && cat['id'] != null) {
          final cId = cat['id'].toString();
          if (!catIds.contains(cId)) {
            catIds.add(cId);
            catMap[cId] = cat;
          }
        }
      }

      if (catIds.isNotEmpty) {
        // Ambil levels & questions count per level dari Supabase
        final levelsRes = await supa
            .from('question_levels')
            .select('id, category_id, level_number, questions(id)')
            .inFilter('category_id', catIds)
            .order('level_number', ascending: true);

        final List<dynamic> levelsList = (levelsRes as List<dynamic>?) ?? [];

        for (var cId in catIds) {
          final cat = catMap[cId]!;
          final catLevels = levelsList.where((l) => l['category_id']?.toString() == cId).toList();
          final List<LevelDetail> levels = [];
          int totalQuestionsTarget = 0;
          int totalQuestionsDownloaded = 0;

          for (var l in catLevels) {
            final lId = l['id']?.toString() ?? '';
            final lNum = (l['level_number'] as num?)?.toInt() ?? 0;
            final qList = (l['questions'] as List<dynamic>?) ?? [];
            final targetCount = qList.length;
            totalQuestionsTarget += targetCount;

            final downloadedCount = soalPerLevel[lId] ?? 0;
            totalQuestionsDownloaded += downloadedCount;

            levels.add(LevelDetail(
              levelId: lId,
              levelNumber: lNum,
              totalSoal: targetCount,
              soalDownloadedCount: downloadedCount,
              isDownloaded: downloadedCount > 0,
            ));
          }

          packages.add(PaketDetail(
            id: cId,
            nama: cat['name']?.toString() ?? 'Paket Asesmen',
            subjectArea: cat['subject_area']?.toString() ?? 'literasi',
            totalLevel: catLevels.length,
            totalSoal: totalQuestionsTarget,
            soalDownloadedCount: totalQuestionsDownloaded,
            isDownloaded: totalQuestionsDownloaded > 0,
            levels: levels,
          ));
        }
      }
    } catch (e) {
      debugPrint('[sesiStatsProvider] Error fetching packages from Supabase: $e');
    }

    // C. Jika offline dan Supabase gagal, fallback menggunakan data soal_offline yang ada
    if (packages.isEmpty && allOfflineQuestions.isNotEmpty) {
      final List<LevelDetail> fallbackLevels = [];
      var idx = 0;
      soalPerLevel.forEach((lId, count) {
        fallbackLevels.add(LevelDetail(
          levelId: lId,
          levelNumber: idx,
          totalSoal: count,
          soalDownloadedCount: count,
          isDownloaded: true,
        ));
        idx++;
      });

      packages.add(PaketDetail(
        id: 'offline_default',
        nama: 'Paket Asesmen Offline',
        subjectArea: 'literasi',
        totalLevel: fallbackLevels.length,
        totalSoal: allOfflineQuestions.length,
        soalDownloadedCount: allOfflineQuestions.length,
        isDownloaded: true,
        levels: fallbackLevels,
      ));
    }
  }

  // Flatten levels untuk backward compatibility
  final allLevels = packages.expand((p) => p.levels).toList();
  final totalSoal = packages.fold<int>(0, (sum, p) => sum + p.totalSoal);
  final totalLevel = packages.fold<int>(0, (sum, p) => sum + p.totalLevel);

  return SesiStats(
    totalSiswa: totalSiswa,
    totalSoal: totalSoal > 0 ? totalSoal : allOfflineQuestions.length,
    totalLevel: totalLevel > 0 ? totalLevel : allLevels.length,
    packages: packages,
    levels: allLevels,
    kelasSiap: kelasSiap,
  );
});
