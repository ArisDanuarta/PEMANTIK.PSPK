import 'package:drift/drift.dart';

/// Tabel sesi asesmen offline tingkat level yang selaras 100% dengan
/// skema `public.assessment_sessions` di Supabase.
///
/// Setiap kali siswa menyelesaikan 1 level (Level 0 - N), satu baris
/// dibuat di tabel ini dengan semua kolom NOT NULL terisi lengkap.
class OfflineAssessmentSessionTable extends Table {
  @override
  String get tableName => 'offline_assessment_sessions';

  TextColumn get id => text()(); // UUID v4 (Primary Key)
  TextColumn get sesiId => text()(); // ID sesi guru di SesiTable
  TextColumn get studentId => text()(); // Supabase students.id (NOT NULL)
  TextColumn get schoolId => text()(); // Supabase schools.id (NOT NULL)
  TextColumn get categoryId => text()(); // Supabase question_categories.id (NOT NULL)
  TextColumn get levelId => text()(); // Supabase question_levels.id
  TextColumn get currentLevelId => text().nullable()(); // Supabase next question_levels.id
  TextColumn get accessId => text().nullable()(); // Supabase assessment_access.id
  TextColumn get phase => text().withDefault(const Constant('Tahap 1'))();
  TextColumn get status => text().withDefault(const Constant('completed'))(); // pending | in_progress | completed

  RealColumn get score => real().withDefault(const Constant(0.0))();
  IntColumn get timeSpentSec => integer().withDefault(const Constant(0))();
  IntColumn get attemptNumber => integer().withDefault(const Constant(1))();
  BoolColumn get isVoid => boolean().withDefault(const Constant(false))();
  IntColumn get cheatStrikes => integer().withDefault(const Constant(0))();
  BoolColumn get isPassed => boolean().withDefault(const Constant(false))();

  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime()();

  TextColumn get syncStatus => text().withDefault(const Constant('pending'))(); // pending | syncing | synced | failed
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
