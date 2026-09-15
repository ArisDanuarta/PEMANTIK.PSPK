import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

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
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'guru_offline.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

/// Riverpod provider untuk AppDatabase — singleton per app lifetime.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
