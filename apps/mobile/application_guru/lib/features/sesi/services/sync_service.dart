import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../../core/supabase/supabase_client.dart';

/// State sinkronisasi untuk memantau progress di UI.
class SyncState {
  final bool isSyncing;
  final double progress; // 0.0 - 1.0
  final String message;
  final String? error;

  const SyncState({
    this.isSyncing = false,
    this.progress = 0.0,
    this.message = '',
    this.error,
  });

  SyncState copyWith({
    bool? isSyncing,
    double? progress,
    String? message,
    String? error,
  }) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      progress: progress ?? this.progress,
      message: message ?? this.message,
      error: error, // overwrite with null or new error
    );
  }
}

/// Provider untuk mengakses dan memantau status SyncService.
final syncServiceProvider = NotifierProvider<SyncService, SyncState>(() {
  return SyncService();
});

class SyncService extends Notifier<SyncState> {
  @override
  SyncState build() {
    return const SyncState();
  }

  /// Fungsi utama untuk mensinkronisasi data Kelas & Paket Soal ke SQLite lokal.
  Future<void> syncSesiOffline({
    required String sesiId,
    required String kelasId,
    required String kelasNama,
    required String paketId,
    required String paketNama,
    required String faseUjian,
  }) async {
    if (state.isSyncing) return;
    
    state = const SyncState(isSyncing: true, progress: 0.1, message: 'Menyiapkan sinkronisasi...');
    final client = SupabaseConfig.client;

    try {
      final db = ref.read(databaseProvider);
      
      // 1. Simpan metadata Sesi ke database lokal
      state = state.copyWith(progress: 0.2, message: 'Menyimpan metadata sesi...');
      await db.into(db.sesiTable).insert(
        SesiTableCompanion.insert(
          id: sesiId,
          kelasId: kelasId,
          kelasNama: kelasNama,
          paketId: paketId,
          paketNama: paketNama,
          faseUjian: faseUjian,
          dimulaiPada: DateTime.now(),
          status: const drift.Value('aktif'),
        ),
        mode: drift.InsertMode.insertOrReplace,
      );

      // 2. Fetch daftar siswa dari Supabase
      state = state.copyWith(progress: 0.3, message: 'Mengunduh data siswa...');
      final studentsRes = await client
          .from('students')
          .select('id, full_name, nis')
          .eq('class_id', kelasId);

      // Generate PIN acak untuk siswa dan simpan ke lokal
      final random = Random();
      final siswaEntries = <SiswaOfflineTableCompanion>[];

      for (var s in studentsRes) {
        final pin = (1000 + random.nextInt(9000)).toString(); // 4 digit PIN
        final namaLengkap = s['full_name'] as String;
        // Gunakan NIS sebagai username jika ada, atau generate dari nama
        final username = s['nis'] != null ? s['nis'].toString() : namaLengkap.split(' ').first.toLowerCase() + random.nextInt(99).toString();

        siswaEntries.add(SiswaOfflineTableCompanion.insert(
          id: s['id'] as String,
          sesiId: sesiId,
          kelasId: kelasId,
          namaLengkap: namaLengkap,
          username: username,
          pin: pin,
        ));
      }

      state = state.copyWith(progress: 0.5, message: 'Menyimpan data siswa ke lokal...');
      await db.batch((batch) {
        batch.insertAll(db.siswaOfflineTable, siswaEntries, mode: drift.InsertMode.insertOrReplace);
      });

      // 3. Fetch daftar soal dari Paket Soal (via assessment_package_questions)
      state = state.copyWith(progress: 0.6, message: 'Mengunduh paket soal...');
      final packageQuestionsRes = await client
          .from('assessment_package_questions')
          .select('question_id, question_order, questions(id, question_text, options, correct_answer, level_id, subject_area)')
          .eq('package_id', paketId);

      final soalEntries = <SoalOfflineTableCompanion>[];
      
      for (var pq in packageQuestionsRes) {
        final q = pq['questions'] as Map<String, dynamic>;
        
        // Asumsi format options dari Supabase (JSONB array of strings)
        final optionsList = q['options'] as List<dynamic>? ?? [];
        String opsiA = optionsList.isNotEmpty ? optionsList[0].toString() : '';
        String opsiB = optionsList.length > 1 ? optionsList[1].toString() : '';
        String opsiC = optionsList.length > 2 ? optionsList[2].toString() : '';
        String opsiD = optionsList.length > 3 ? optionsList[3].toString() : '';

        // Extract correct_answer
        String jawabanBenar = '';
        final ca = q['correct_answer'];
        if (ca != null) {
          if (ca is List && ca.isNotEmpty) {
            jawabanBenar = ca.first.toString();
          } else if (ca is String) {
            jawabanBenar = ca;
          } else if (ca is Map && ca.containsKey('answer')) {
            jawabanBenar = ca['answer'].toString();
          }
        }

        soalEntries.add(SoalOfflineTableCompanion.insert(
          id: q['id'] as String,
          sesiId: sesiId,
          pertanyaan: q['question_text']?.toString() ?? '',
          opsiA: opsiA,
          opsiB: opsiB,
          opsiC: opsiC,
          opsiD: drift.Value(opsiD),
          jawabanBenar: jawabanBenar,
          nomorUrut: (pq['question_order'] as num?)?.toInt() ?? 0,
          levelId: drift.Value(q['level_id']?.toString()),
        ));
      }

      state = state.copyWith(progress: 0.8, message: 'Menyimpan data soal ke lokal...');
      await db.batch((batch) {
        batch.insertAll(db.soalOfflineTable, soalEntries, mode: drift.InsertMode.insertOrReplace);
      });

      state = const SyncState(isSyncing: false, progress: 1.0, message: 'Sinkronisasi berhasil!');
    } catch (e) {
      state = SyncState(isSyncing: false, error: 'Gagal sinkronisasi: ${e.toString()}');
    }
  }
}
