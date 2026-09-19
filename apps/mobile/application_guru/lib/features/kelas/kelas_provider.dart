import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/supabase/supabase_client.dart';
import '../sesi/aktif_sesi_provider.dart';
import 'kelas_state.dart';

part 'kelas_provider.g.dart';

@riverpod
class KelasNotifier extends _$KelasNotifier {
  @override
  KelasState build() {
    Future.microtask(() => _fetchKelas());
    return const KelasState(isLoading: true);
  }

  Future<void> _fetchKelas() async {
    try {
      final client = SupabaseConfig.client;

      // Gunakan Edge Function get-guru-data (service role, bypass RLS)
      log('[Kelas] Memanggil Edge Function get-guru-data...');

      final response = await client.functions.invoke(
        'get-guru-data',
        body: {'type': 'kelas'},
      );

      if (response.status != 200) {
        throw Exception('Edge function error: ${response.status}');
      }

      final data = response.data as Map<String, dynamic>;
      final classesData = (data['kelas'] as List<dynamic>?) ?? [];
      final studentsData = (data['students'] as List<dynamic>?) ?? [];
      final sessionsData = (data['sessions'] as List<dynamic>?) ?? [];

      log('[Kelas] Kelas: ${classesData.length}, Siswa: ${studentsData.length}');

      if (classesData.isEmpty) {
        state = state.copyWith(isLoading: false, kelas: []);
        return;
      }

      // Ambil data downloadedClassIds dari SQLite
      final db = ref.read(databaseProvider);
      final offlineStudents = await db.select(db.siswaOfflineTable).get();
      final downloadedClasses = offlineStudents.map((s) => s.kelasId).toSet();

      final realKelas = <KelasModel>[];

      for (var c in classesData) {
        final classId = c['id'].toString();

        final studentsInClass = studentsData
            .where((s) => s['class_id'] == classId)
            .toList();
        final jumlahSiswa = studentsInClass.length;

        final studentIdsInClass = studentsInClass.map((s) => s['id']).toSet();

        final completedInClass = sessionsData.where((s) {
          return studentIdsInClass.contains(s['student_id']);
        }).toList();

        final uniqueCompleted =
            completedInClass.map((s) => s['student_id']).toSet().length;

        String statusSesi = 'Belum Dimulai';
        if (uniqueCompleted > 0) {
          if (uniqueCompleted >= jumlahSiswa && jumlahSiswa > 0) {
            statusSesi = 'Selesai';
          } else {
            statusSesi = 'Berjalan';
          }
        }

        DateTime? lastSync;
        for (var s in completedInClass) {
          if (s['synced_at'] != null) {
            final dt = DateTime.parse(s['synced_at'].toString());
            if (lastSync == null || dt.isAfter(lastSync)) {
              lastSync = dt;
            }
          }
        }

        realKelas.add(KelasModel(
          id: classId,
          nama: c['name'].toString(),
          jumlahSiswa: jumlahSiswa,
          jumlahSelesai: uniqueCompleted,
          statusSesi: statusSesi,
          terakhirSinkron: lastSync,
        ));
      }

      state = state.copyWith(isLoading: false, kelas: realKelas, downloadedClassIds: downloadedClasses);
    } catch (e) {
      log('[Kelas] ERROR: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat data kelas: $e',
      );
    }
  }

  Future<void> sinkronisasiData() async {
    if (state.isSyncing) return;
    state = state.copyWith(isSyncing: true, syncMessage: 'Memulai sinkronisasi...');

    try {
      state = state.copyWith(syncMessage: 'Menarik data terbaru dari server...');
      await _fetchKelas();
      state = state.copyWith(isSyncing: false, syncMessage: 'Sinkronisasi berhasil.');
    } catch (e) {
      state = state.copyWith(isSyncing: false, syncMessage: 'Sinkronisasi gagal: $e');
    }
  }

  void toggleClassSelection(String classId) {
    final currentSelection = Set<String>.from(state.selectedClassIds);
    if (currentSelection.contains(classId)) {
      currentSelection.remove(classId);
    } else {
      currentSelection.add(classId);
    }
    state = state.copyWith(selectedClassIds: currentSelection);
  }

  void toggleSelectAll() {
    if (state.selectedClassIds.length == state.kelas.length) {
      state = state.copyWith(selectedClassIds: {});
    } else {
      state = state.copyWith(selectedClassIds: state.kelas.map((k) => k.id).toSet());
    }
  }

  Future<void> downloadOfflineData() async {
    if (state.selectedClassIds.isEmpty) {
      state = state.copyWith(syncMessage: 'Gagal: Pilih minimal satu kelas untuk didownload.');
      return;
    }

    if (state.isDownloading) return;
    state = state.copyWith(isDownloading: true, syncMessage: 'Memulai unduhan data offline...');

    try {
      final client = SupabaseConfig.client;
      final selectedList = state.selectedClassIds.toList();

      log('[Kelas] Download offline untuk kelas: $selectedList');
      final response = await client.functions.invoke(
        'get-guru-data',
        body: {
          'type': 'download-offline',
          'selectedClassIds': selectedList,
        },
      );

      if (response.status != 200) {
        throw Exception('Edge function error: ${response.status}');
      }

      final data = response.data as Map<String, dynamic>;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Gagal mengambil data offline.');
      }

      final questions = (data['questions'] as List<dynamic>?) ?? [];
      final students = (data['students'] as List<dynamic>?) ?? [];

      // Metadata fase aktif dari edge function
      final String faseNama = data['phase']?.toString() ?? 'Fase Tidak Diketahui';
      final String? accessId = data['accessId']?.toString();
      final String? phaseRequestId = data['phaseRequestId']?.toString();
      final DateTime? validUntil = data['validUntil'] != null
          ? DateTime.tryParse(data['validUntil'].toString())
          : null;
      final String? schoolId = data['schoolId']?.toString();

      log('[Kelas] Berhasil unduh ${questions.length} soal dan ${students.length} siswa.');
      log('[Kelas] Fase: $faseNama, accessId: $accessId, validUntil: $validUntil');

      final db = ref.read(databaseProvider);
      
      // Ambil sesi aktif yang ada atau buat sesi baru jika belum ada
      var aktifSesi = await db.getAktifSesi();
      String sesiId;
      if (aktifSesi == null) {
        sesiId = const Uuid().v4();
        await db.into(db.sesiTable).insertOnConflictUpdate(
          SesiTableCompanion.insert(
            id: sesiId,
            kelasId: selectedList.first,
            kelasNama: '${selectedList.length} Kelas',
            paketId: phaseRequestId ?? accessId ?? 'offline',
            paketNama: faseNama,
            faseUjian: faseNama,
            dimulaiPada: DateTime.now(),
            accessId: drift.Value(accessId),
            phaseRequestId: drift.Value(phaseRequestId),
            validUntil: drift.Value(validUntil),
            schoolId: drift.Value(schoolId),
          ),
        );
      } else {
        sesiId = aktifSesi.id;
        if (schoolId != null && aktifSesi.schoolId == null) {
          await (db.update(db.sesiTable)..where((s) => s.id.equals(sesiId))).write(
            SesiTableCompanion(schoolId: drift.Value(schoolId)),
          );
        }
      }

      // Simpan Siswa ke SQLite lokal untuk login offline
      // PIN diseragamkan menjadi '123456' untuk semua anak agar memudahkan proses ujian
      const defaultPin = '123456';
      await db.batch((batch) {
        for (var s in students) {
          final studentId = s['id'].toString();
          final uname = s['username']?.toString().trim();
          final nisn = s['nisn']?.toString().trim();
          final studentSchoolId = s['school_id']?.toString() ?? schoolId;
          final username = (uname != null && uname.isNotEmpty && uname != 'null')
              ? uname
              : ((nisn != null && nisn.isNotEmpty && nisn != 'null')
                  ? nisn
                  : 'siswa_${studentId.length > 8 ? studentId.substring(0, 8) : studentId}');

          batch.insert(
            db.siswaOfflineTable,
            SiswaOfflineTableCompanion.insert(
              id: studentId,
              sesiId: sesiId,
              namaLengkap: s['full_name']?.toString() ?? 'Tanpa Nama',
              username: username,
              pin: defaultPin,
              kelasId: s['class_id'].toString(),
              schoolId: drift.Value(studentSchoolId),
            ),
            mode: drift.InsertMode.insertOrReplace,
          );
        }
      });

      // Update seluruh data siswa offline yang ada ke PIN '123456'
      await db.customUpdate("UPDATE siswa_offline SET pin = '$defaultPin' WHERE pin != '$defaultPin'");

      // Update downloadedClassIds di state
      final newDownloaded = Set<String>.from(state.downloadedClassIds);
      newDownloaded.addAll(selectedList);

      state = state.copyWith(
        isDownloading: false, 
        syncMessage: 'Berhasil mengunduh akun login ${students.length} siswa untuk ${selectedList.length} kelas.',
        downloadedClassIds: newDownloaded,
        selectedClassIds: {}, // Reset seleksi setelah sukses
      );

      // Refresh provider sesi aktif agar mengambil data terbaru dari database
      ref.read(aktifSesiProvider.notifier).refresh();

    } catch (e) {
      log('[Kelas] Download Error: $e');
      state = state.copyWith(
        isDownloading: false, 
        syncMessage: 'Gagal mengunduh akun siswa: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }
}
