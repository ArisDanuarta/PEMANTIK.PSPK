import 'package:drift/drift.dart';

/// Tabel metadata sesi ujian offline yang dijalankan oleh guru.
/// Satu baris = satu sesi (1 kelas + 1 paket soal), terikat ke fase aktif Supabase.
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

  /// ID dari assessment_access di Supabase — pengikat sesi ke fase resmi.
  /// Nullable agar kompatibel dengan data sesi lama (schema v1).
  TextColumn get accessId => text().nullable()();

  /// ID dari assessment_phase_requests — untuk referensi laporan.
  TextColumn get phaseRequestId => text().nullable()();

  /// Cache waktu berakhir fase dari Supabase (valid_until).
  /// Dipakai untuk countdown dan auto-close tanpa perlu query ulang.
  DateTimeColumn get validUntil => dateTime().nullable()();

  /// ID sekolah dari Supabase untuk keperluan relasi assessment_sessions
  TextColumn get schoolId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
