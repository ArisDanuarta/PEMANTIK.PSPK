import 'package:drift/drift.dart';

/// Tabel jawaban siswa offline tingkat butir soal yang selaras 100% dengan
/// skema `public.student_answers` di Supabase.
///
/// Setiap butir soal yang dijawab siswa dalam suatu level disimpan di sini
/// dengan relasi foreign key ke `sessionId` di `OfflineAssessmentSessionTable`.
class OfflineStudentAnswerTable extends Table {
  @override
  String get tableName => 'offline_student_answers';

  TextColumn get id => text()(); // UUID v4 (Primary Key)
  TextColumn get sessionId => text()(); // FK ke OfflineAssessmentSessionTable.id (NOT NULL)
  TextColumn get questionId => text()(); // Supabase questions.id (NOT NULL)
  TextColumn get answerData => text()(); // JSON String misal: '{"selected": "A"}' (NOT NULL)

  BoolColumn get isCorrect => boolean().nullable()();
  RealColumn get score => real().nullable()();
  IntColumn get timeSpentSec => integer().nullable()();

  TextColumn get status => text().withDefault(const Constant('answered'))(); // answered | reviewed | graded
  DateTimeColumn get answeredAt => dateTime()();

  TextColumn get syncStatus => text().withDefault(const Constant('pending'))(); // pending | syncing | synced | failed
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
