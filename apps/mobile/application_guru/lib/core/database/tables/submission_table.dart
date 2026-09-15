import 'package:drift/drift.dart';

/// Tabel jawaban siswa yang di-POST ke server guru (HP guru).
/// Dibuat UPSERT dengan (siswaId, sesiId) sebagai unique constraint
/// untuk mencegah duplikasi jika siswa submit berkali-kali.
class SubmissionTable extends Table {
  @override
  String get tableName => 'submission';

  TextColumn get id => text()();
  TextColumn get sesiId => text()();
  TextColumn get siswaId => text()();
  TextColumn get jawaban => text()();    // JSON: {soal_id: opsi_jawaban, ...}
  DateTimeColumn get submittedAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {siswaId, sesiId};
  // Composite PK → UPSERT otomatis menimpa jika siswa submit ulang
}
