import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';

class SesiStats {
  final int totalSiswa;
  final int totalSoal;
  const SesiStats(this.totalSiswa, this.totalSoal);
}

final sesiStatsProvider = FutureProvider.family<SesiStats, String>((ref, sesiId) async {
  final db = ref.watch(databaseProvider);
  
  final siswaList = await (db.select(db.siswaOfflineTable)..where((t) => t.sesiId.equals(sesiId))).get();
  final soalList = await (db.select(db.soalOfflineTable)..where((t) => t.sesiId.equals(sesiId))).get();
  
  return SesiStats(siswaList.length, soalList.length);
});
