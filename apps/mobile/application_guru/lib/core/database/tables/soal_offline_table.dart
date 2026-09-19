import 'package:drift/drift.dart';

/// Tabel soal yang di-pull dari Supabase saat persiapan sesi offline.
/// Soal tersimpan lokal di HP guru, dikirim ke HP siswa via HTTP lokal.
class SoalOfflineTable extends Table {
  @override
  String get tableName => 'soal_offline';

  TextColumn get id => text()();
  TextColumn get sesiId => text()();
  TextColumn get pertanyaan => text()();
  TextColumn get opsiA => text()();
  TextColumn get opsiB => text()();
  TextColumn get opsiC => text()();
  TextColumn get opsiD => text().nullable()();
  TextColumn get jawabanBenar => text()();
  IntColumn get nomorUrut => integer()();
  TextColumn get levelId => text().nullable()();
  TextColumn get kategoriId => text().nullable()();
  TextColumn get questionType => text().withDefault(const Constant('multiple_choice'))();
  TextColumn get instruction => text().nullable()();
  TextColumn get questionImageUrl => text().nullable()();
  TextColumn get questionAudioUrl => text().nullable()();
  TextColumn get questionVideoUrl => text().nullable()();
  TextColumn get optionsJson => text().nullable()();
  TextColumn get localMediaFilenames => text().nullable()();

  @override
  Set<Column> get primaryKey => {id, sesiId};
}
