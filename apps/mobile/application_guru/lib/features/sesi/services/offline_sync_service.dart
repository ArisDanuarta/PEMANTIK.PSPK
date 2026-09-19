import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/supabase/supabase_client.dart';

class SyncResult {
  final int syncedSessions;
  final int syncedAnswers;
  final bool success;
  final String? errorMessage;

  const SyncResult({
    required this.syncedSessions,
    required this.syncedAnswers,
    required this.success,
    this.errorMessage,
  });
}

class OfflineSyncService {
  final AppDatabase db;

  OfflineSyncService(this.db);

  /// Hitung jumlah sesi offline yang belum tersinkron ke Supabase.
  Future<int> getUnsyncedCount() async {
    final list = await db.getUnsyncedOfflineSessions();
    return list.length;
  }

  /// Sinkronkan seluruh sesi dan jawaban offline ke Supabase Cloud.
  Future<SyncResult> syncAllToCloud({
    void Function(int current, int total)? onProgress,
  }) async {
    try {
      final unsyncedSessions = await db.getUnsyncedOfflineSessions();
      if (unsyncedSessions.isEmpty) {
        return const SyncResult(
          syncedSessions: 0,
          syncedAnswers: 0,
          success: true,
        );
      }

      final client = SupabaseConfig.client;
      int sessionsCount = 0;
      int answersCount = 0;
      final total = unsyncedSessions.length;

      for (int i = 0; i < unsyncedSessions.length; i++) {
        final session = unsyncedSessions[i];

        // 1. Siapkan payload assessment_sessions sesuai skema Supabase 1:1
        final sessionPayload = <String, dynamic>{
          'id': session.id,
          'school_id': session.schoolId,
          'student_id': session.studentId,
          'category_id': session.categoryId,
          'level_id': session.levelId,
          if (session.currentLevelId != null && session.currentLevelId!.isNotEmpty)
            'current_level_id': session.currentLevelId,
          if (session.accessId != null && session.accessId!.isNotEmpty)
            'access_id': session.accessId,
          'phase': session.phase,
          'status': session.status,
          'score': session.score,
          'time_spent_sec': session.timeSpentSec,
          'attempt_number': session.attemptNumber,
          'is_void': session.isVoid,
          'cheat_strikes': session.cheatStrikes,
          'is_passed': session.isPassed,
          'started_at': session.startedAt.toIso8601String(),
          'completed_at': session.completedAt.toIso8601String(),
        };

        // Upsert sesi ke Supabase
        await client.from('assessment_sessions').upsert(sessionPayload);

        // 2. Ambil seluruh butir jawaban untuk sesi ini
        final answers = await db.getAnswersBySessionId(session.id);
        if (answers.isNotEmpty) {
          final answersPayload = answers.map((ans) {
            dynamic parsedAnswerData;
            try {
              parsedAnswerData = jsonDecode(ans.answerData);
            } catch (_) {
              parsedAnswerData = {'selected': ans.answerData};
            }

            return <String, dynamic>{
              'id': ans.id,
              'session_id': ans.sessionId,
              'question_id': ans.questionId,
              'answer_data': parsedAnswerData,
              if (ans.isCorrect != null) 'is_correct': ans.isCorrect,
              if (ans.score != null) 'score': ans.score,
              if (ans.timeSpentSec != null) 'time_spent_sec': ans.timeSpentSec,
              'status': ans.status,
              'answered_at': ans.answeredAt.toIso8601String(),
            };
          }).toList();

          // Upsert jawaban ke Supabase
          await client.from('student_answers').upsert(answersPayload);
          answersCount += answers.length;
        }

        // 3. Tandai sesi dan jawaban sebagai tersinkron di SQLite lokal
        await db.markSessionAsSynced(session.id);
        sessionsCount++;

        if (onProgress != null) {
          onProgress(i + 1, total);
        }
      }

      return SyncResult(
        syncedSessions: sessionsCount,
        syncedAnswers: answersCount,
        success: true,
      );
    } catch (e, stack) {
      debugPrint('[OfflineSyncService] Error syncing to Supabase: $e\n$stack');
      return SyncResult(
        syncedSessions: 0,
        syncedAnswers: 0,
        success: false,
        errorMessage: e.toString(),
      );
    }
  }
}

final offlineSyncServiceProvider = Provider<OfflineSyncService>((ref) {
  final db = ref.watch(databaseProvider);
  return OfflineSyncService(db);
});
