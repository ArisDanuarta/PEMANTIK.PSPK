import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../core/database/app_database.dart';

class LevelDetail {
  final String levelId;
  final int levelNumber;
  final int totalSoal;

  const LevelDetail({
    required this.levelId,
    required this.levelNumber,
    required this.totalSoal,
  });
}

class SesiStats {
  final int totalSiswa;
  final int totalSoal;
  final int totalLevel;
  final List<LevelDetail> levels;

  const SesiStats({
    required this.totalSiswa,
    required this.totalSoal,
    required this.totalLevel,
    required this.levels,
  });
}

final sesiStatsProvider = FutureProvider.family<SesiStats, String>((ref, sesiId) async {
  final db = ref.watch(databaseProvider);
  
  // 1. Total Siswa
  final countSiswaExp = db.siswaOfflineTable.id.count();
  final siswaQuery = db.selectOnly(db.siswaOfflineTable)
    ..addColumns([countSiswaExp])
    ..where(db.siswaOfflineTable.sesiId.equals(sesiId));
  final siswaRow = await siswaQuery.getSingle();
  final totalSiswa = siswaRow.read(countSiswaExp) ?? 0;

  // 2. Rincian per Level Soal
  final levelCol = db.soalOfflineTable.levelId;
  final countSoalExp = db.soalOfflineTable.id.count();
  final levelQuery = db.selectOnly(db.soalOfflineTable)
    ..addColumns([levelCol, countSoalExp])
    ..where(db.soalOfflineTable.sesiId.equals(sesiId))
    ..groupBy([levelCol]);
  
  final levelRows = await levelQuery.get();
  
  final levels = <LevelDetail>[];
  int totalSoal = 0;
  for (var i = 0; i < levelRows.length; i++) {
    final row = levelRows[i];
    final lId = row.read(levelCol) ?? 'Level ${i + 1}';
    final count = row.read(countSoalExp) ?? 0;
    totalSoal += count;
    levels.add(LevelDetail(
      levelId: lId,
      levelNumber: i + 1,
      totalSoal: count,
    ));
  }

  return SesiStats(
    totalSiswa: totalSiswa,
    totalSoal: totalSoal,
    totalLevel: levels.length,
    levels: levels,
  );
});
