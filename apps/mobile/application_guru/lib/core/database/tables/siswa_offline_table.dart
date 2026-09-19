import 'package:drift/drift.dart';

/// Tabel daftar siswa yang diizinkan ikut sesi offline.
/// Di-pull dari Supabase saat persiapan, PIN di-generate secara lokal.
class SiswaOfflineTable extends Table {
  @override
  String get tableName => 'siswa_offline';

  TextColumn get id => text()();         // Supabase student.id
  TextColumn get sesiId => text()();
  TextColumn get namaLengkap => text()();
  TextColumn get username => text()();
  TextColumn get pin => text()();        // PIN 4-6 digit unik per sesi
  TextColumn get kelasId => text()();
  TextColumn get schoolId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id, sesiId};
}
