import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../core/database/app_database.dart';

class SesiStats {
  final int totalSiswa;
  final int totalSoal;
  const SesiStats(this.totalSiswa, this.totalSoal);
}

final sesiStatsProvider = FutureProvider.family<SesiStats, String>((ref, sesiId) async {
  final db = ref.watch(databaseProvider);
  
  final countSiswaExp = db.siswaOfflineTable.id.count();
  final siswaQuery = db.selectOnly(db.siswaOfflineTable)
    ..addColumns([countSiswaExp])
    ..where(db.siswaOfflineTable.sesiId.equals(sesiId));
  final siswaRow = await siswaQuery.getSingle();
  final totalSiswa = siswaRow.read(countSiswaExp) ?? 0;

  final countSoalExp = db.soalOfflineTable.id.count();
  final soalQuery = db.selectOnly(db.soalOfflineTable)
    ..addColumns([countSoalExp])
    ..where(db.soalOfflineTable.sesiId.equals(sesiId));
  final soalRow = await soalQuery.getSingle();
  final totalSoal = soalRow.read(countSoalExp) ?? 0;

  return SesiStats(totalSiswa, totalSoal);
});
