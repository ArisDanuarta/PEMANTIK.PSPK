import 'package:drift/drift.dart';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables/sesi_table.dart';
import 'tables/soal_offline_table.dart';
import 'tables/siswa_offline_table.dart';
import 'tables/submission_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    SesiTable,
    SoalOfflineTable,
    SiswaOfflineTable,
    SubmissionTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Migrasi akan ditambahkan seiring pengembangan
    },
  );

  /// Hapus semua data lokal — dipanggil saat logout.
  Future<void> clearAllData() async {
    await transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    return SqfliteQueryExecutor.inDatabaseFolder(
      path: 'guru_offline.sqlite',
      logStatements: true,
    );
  });
}

/// Riverpod provider untuk AppDatabase — singleton per app lifetime.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
