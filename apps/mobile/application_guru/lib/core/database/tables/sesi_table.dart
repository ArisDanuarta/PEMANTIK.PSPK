import 'package:drift/drift.dart';

/// Tabel metadata sesi ujian offline yang dijalankan oleh guru.
/// Satu baris = satu sesi (1 kelas + 1 paket soal).
class SesiTable extends Table {
  @override
  String get tableName => 'sesi';

  TextColumn get id => text()();
  TextColumn get kelasId => text()();
  TextColumn get kelasNama => text()();
  TextColumn get paketId => text()();
  TextColumn get paketNama => text()();
  TextColumn get faseUjian => text()();
  DateTimeColumn get dimulaiPada => dateTime()();
  DateTimeColumn get diakhiriPada => dateTime().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('aktif'))();
  // status: aktif | selesai | synced

  @override
  Set<Column> get primaryKey => {id};
}
