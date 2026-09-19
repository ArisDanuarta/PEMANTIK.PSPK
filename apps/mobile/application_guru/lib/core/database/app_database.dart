import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables/sesi_table.dart';
import 'tables/soal_offline_table.dart';
import 'tables/siswa_offline_table.dart';
import 'tables/submission_table.dart';
import 'tables/paket_offline_table.dart';
import 'tables/offline_assessment_session_table.dart';
import 'tables/offline_student_answer_table.dart';

part 'app_database.g.dart';

// ⚠️ Path di-resolve di main isolate sebelum DB dibuka.
// JANGAN panggil getApplicationDocumentsDirectory() dari dalam LazyDatabase callback
// karena callback itu dieksekusi di background isolate Drift → crash MethodChannel!
String? _resolvedDbPath;

@DriftDatabase(
  tables: [
    SesiTable,
    SoalOfflineTable,
    SiswaOfflineTable,
    SubmissionTable,
    PaketOfflineTable,
    OfflineAssessmentSessionTable,
    OfflineStudentAnswerTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Migrasi v1 → v2: tambah kolom baru ke tabel sesi
      // Menggunakan ALTER TABLE ADD COLUMN agar data lama tidak hilang.
      if (from < 2) {
        await m.addColumn(sesiTable, sesiTable.accessId);
        await m.addColumn(sesiTable, sesiTable.phaseRequestId);
        await m.addColumn(sesiTable, sesiTable.validUntil);
      }
      if (from < 3) {
        // Drop dan buat ulang tabel karena SQLite tidak mendukung perubahan Primary Key secara langsung.
        // Data lama dihapus karena fase sebelumnya dianggap sudah selesai dan kita butuh clean state
        // untuk composite primary key (id, sesiId) yang baru.
        await m.deleteTable(soalOfflineTable.actualTableName);
        await m.createTable(soalOfflineTable);
        
        await m.deleteTable(siswaOfflineTable.actualTableName);
        await m.createTable(siswaOfflineTable);
      }
      if (from < 4) {
        await m.createTable(paketOfflineTable);
      }
      if (from < 5) {
        await m.addColumn(sesiTable, sesiTable.schoolId);
        await m.addColumn(siswaOfflineTable, siswaOfflineTable.schoolId);
        await m.createTable(offlineAssessmentSessionTable);
        await m.createTable(offlineStudentAnswerTable);
      }
      if (from < 6) {
        await m.addColumn(soalOfflineTable, soalOfflineTable.questionType);
        await m.addColumn(soalOfflineTable, soalOfflineTable.instruction);
        await m.addColumn(soalOfflineTable, soalOfflineTable.questionImageUrl);
        await m.addColumn(soalOfflineTable, soalOfflineTable.questionAudioUrl);
        await m.addColumn(soalOfflineTable, soalOfflineTable.questionVideoUrl);
        await m.addColumn(soalOfflineTable, soalOfflineTable.optionsJson);
        await m.addColumn(soalOfflineTable, soalOfflineTable.localMediaFilenames);
      }
    },
  );

  // ─── Helper Methods: Manajemen Sesi ───────────────────────────────────────

  /// Ambil sesi yang sedang aktif (status = 'aktif'), jika ada.
  Future<SesiTableData?> getAktifSesi() async {
    final query = select(sesiTable)
      ..where((s) => s.status.equals('aktif'))
      ..orderBy([(s) => OrderingTerm.desc(s.dimulaiPada)])
      ..limit(1);
    final results = await query.get();
    return results.isEmpty ? null : results.first;
  }

  /// Tutup sesi berdasarkan ID — set status='selesai' dan catat waktu berakhir.
  Future<int> tutupSesi(String sesiId) async {
    return (update(sesiTable)..where((s) => s.id.equals(sesiId))).write(
      SesiTableCompanion(
        status: const Value('selesai'),
        diakhiriPada: Value(DateTime.now()),
      ),
    );
  }

  /// Tandai semua sesi aktif lain sebagai 'selesai' sebelum membuat sesi baru.
  /// Dipanggil saat download offline baru dari halaman Kelas.
  Future<void> archiveSesiLama() async {
    await (update(sesiTable)..where((s) => s.status.equals('aktif'))).write(
      SesiTableCompanion(
        status: const Value('selesai'),
        diakhiriPada: Value(DateTime.now()),
      ),
    );
  }

  /// Ambil semua submission untuk sesi tertentu (difilter per sesiId).
  Stream<List<SubmissionTableData>> watchSubmissionsBySesi(String sesiId) {
    return (select(submissionTable)
          ..where((s) => s.sesiId.equals(sesiId))
          ..orderBy([(s) => OrderingTerm.desc(s.submittedAt)]))
        .watch();
  }

  /// Ambil nama siswa dari ID — untuk live monitor.
  Future<String?> getNamaSiswa(String siswaId, String sesiId) async {
    final q = select(siswaOfflineTable)
      ..where((s) => s.id.equals(siswaId) & s.sesiId.equals(sesiId))
      ..limit(1);
    final results = await q.get();
    return results.isEmpty ? null : results.first.namaLengkap;
  }

  /// Jumlah total siswa terdaftar dalam satu sesi.
  Future<int> countSiswaBySesi(String sesiId) async {
    final count = countAll();
    final q = selectOnly(siswaOfflineTable)
      ..addColumns([count])
      ..where(siswaOfflineTable.sesiId.equals(sesiId));
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }

  /// Ambil daftar paket asesmen dalam satu sesi.
  Future<List<PaketOfflineTableData>> getPaketBySesi(String sesiId) async {
    return (select(paketOfflineTable)..where((p) => p.sesiId.equals(sesiId))).get();
  }

  /// Stream daftar paket asesmen dalam satu sesi.
  Stream<List<PaketOfflineTableData>> watchPaketBySesi(String sesiId) {
    return (select(paketOfflineTable)..where((p) => p.sesiId.equals(sesiId))).watch();
  }

  // ─── Helper Methods: Sesi & Jawaban Asesmen Offline (1:1 Supabase) ────────

  /// Simpan atau perbarui sesi asesmen per level siswa offline.
  Future<void> saveOfflineAssessmentSession(OfflineAssessmentSessionTableCompanion session) async {
    await into(offlineAssessmentSessionTable).insertOnConflictUpdate(session);
  }

  /// Simpan jawaban butir soal per level siswa offline.
  Future<void> saveOfflineStudentAnswer(OfflineStudentAnswerTableCompanion answer) async {
    await into(offlineStudentAnswerTable).insertOnConflictUpdate(answer);
  }

  /// Ambil semua sesi asesmen offline untuk siswa tertentu dalam satu sesi guru.
  Future<List<OfflineAssessmentSessionTableData>> getStudentOfflineSessions({
    required String studentId,
    required String sesiId,
  }) async {
    return (select(offlineAssessmentSessionTable)
      ..where((s) => s.studentId.equals(studentId) & s.sesiId.equals(sesiId))
      ..orderBy([(s) => OrderingTerm(expression: s.completedAt, mode: OrderingMode.asc)]))
      .get();
  }

  /// Ambil seluruh sesi yang belum disinkronkan ke Supabase.
  Future<List<OfflineAssessmentSessionTableData>> getUnsyncedOfflineSessions() async {
    return (select(offlineAssessmentSessionTable)..where((s) => s.isSynced.equals(false))).get();
  }

  /// Ambil seluruh butir jawaban untuk suatu ID sesi.
  Future<List<OfflineStudentAnswerTableData>> getAnswersBySessionId(String sessionId) async {
    return (select(offlineStudentAnswerTable)..where((a) => a.sessionId.equals(sessionId))).get();
  }

  /// Tandai sesi dan jawaban terkait sebagai 'synced'.
  Future<void> markSessionAsSynced(String sessionId) async {
    await transaction(() async {
      await (update(offlineAssessmentSessionTable)..where((s) => s.id.equals(sessionId))).write(
        OfflineAssessmentSessionTableCompanion(
          isSynced: const Value(true),
          syncStatus: const Value('synced'),
          syncedAt: Value(DateTime.now()),
        ),
      );
      await (update(offlineStudentAnswerTable)..where((a) => a.sessionId.equals(sessionId))).write(
        const OfflineStudentAnswerTableCompanion(
          isSynced: Value(true),
          syncStatus: Value('synced'),
        ),
      );
    });
  }

  /// Hapus semua data lokal — dipanggil saat logout.
  Future<void> clearAllData() async {
    await transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }
}


/// Wajib dipanggil dari main() SEBELUM runApp() agar path sudah tersedia
/// di main isolate. Ini menghindari crash MethodChannel di background isolate Drift.
Future<void> initDatabasePath() async {
  final dbFolder = await getApplicationDocumentsDirectory();
  _resolvedDbPath = p.join(dbFolder.path, 'guru_offline_v2.sqlite');
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final path = _resolvedDbPath;
    if (path == null) {
      throw StateError(
        '[AppDatabase] _resolvedDbPath belum diinisialisasi. '
        'Pastikan initDatabasePath() dipanggil di main() sebelum runApp().',
      );
    }
    final file = File(path);
    return NativeDatabase(file);
  });
}

/// Riverpod provider untuk AppDatabase — singleton per app lifetime.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

