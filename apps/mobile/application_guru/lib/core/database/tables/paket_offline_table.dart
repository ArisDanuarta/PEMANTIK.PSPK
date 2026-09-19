import 'package:drift/drift.dart';

/// Metadata paket asesmen yang aktif dalam sesi offline guru.
/// Menyimpan informasi paket (Literasi, Numerasi, Uji Coba) beserta rincian levelnya.
class PaketOfflineTable extends Table {
  @override
  String get tableName => 'paket_offline';

  TextColumn get id => text()(); // category_id dari Supabase
  TextColumn get sesiId => text()();
  TextColumn get nama => text()();
  TextColumn get subjectArea => text()();
  IntColumn get totalLevel => integer()();
  IntColumn get totalSoal => integer()();
  TextColumn get levelsJson => text()(); // JSON string rincian level

  @override
  Set<Column> get primaryKey => {id, sesiId};
}
