import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:uuid/uuid.dart';
import '../../database/app_database.dart';

/// Router API lokal untuk server guru.
///
/// Endpoint ini diakses oleh aplikasi anak (siswa) melalui WiFi lokal
/// setelah siswa scan QR code dari halaman Sesi Ujian di app guru.
///
/// Flow:
///   1. Siswa buka app anak → scan QR → simpan serverUrl di storage
///   2. POST /api/login  → autentikasi dengan username + PIN offline
///   3. GET  /api/status → cek apakah sesi masih aktif + sisa waktu
///   4. GET  /api/packages → ambil daftar paket asesmen (Literasi, Numerasi) + level
///   5. GET  /api/student-progress → ambil daftar level yang sudah diselesaikan siswa
///   6. GET  /api/questions?package_id=...&level_id=... → ambil butir soal level
///   7. POST /api/submit-level → kirim jawaban level, dinilai & disimpan 1:1 skema Supabase
///   8. GET  `/api/media/<filename>` → sajikan file media lokal (gambar/video/audio) ke HP siswa
class ApiRoutes {
  final AppDatabase db;

  ApiRoutes(this.db);

  static const Map<String, String> _mimeTypes = {
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.png': 'image/png',
    '.gif': 'image/gif',
    '.webp': 'image/webp',
    '.svg': 'image/svg+xml',
    '.mp4': 'video/mp4',
    '.mov': 'video/quicktime',
    '.webm': 'video/webm',
    '.avi': 'video/x-msvideo',
    '.mp3': 'audio/mpeg',
    '.wav': 'audio/wav',
    '.m4a': 'audio/mp4',
    '.ogg': 'audio/ogg',
    '.aac': 'audio/aac',
  };

  /// Megganti URL Supabase dengan URL server lokal guru.
  String _rewriteUrl(String? remoteUrl, Map<String, String> urlToFilename, String baseUrl) {
    if (remoteUrl == null || remoteUrl.isEmpty) return '';
    final filename = urlToFilename[remoteUrl];
    if (filename != null) {
      return '$baseUrl/api/media/$filename';
    }
    return remoteUrl;
  }

  /// Mendapatkan base URL guru dari request Host header.
  String _getBaseUrl(Request request) {
    final host = request.headers['host'] ?? 'localhost:8080';
    return 'http://$host';
  }

  /// Secara rekursif mengganti URL Supabase di dalam options JSON
  /// (untuk tipe soal image_choice, drag_drop, dsb.) ke URL server lokal guru.
  dynamic _rewriteOptionsUrls(dynamic obj, Map<String, String> urlToFilename, String baseUrl) {
    if (obj == null) return obj;
    if (obj is String) {
      if (obj.startsWith('http://') || obj.startsWith('https://')) {
        final filename = urlToFilename[obj];
        return filename != null ? '$baseUrl/api/media/$filename' : obj;
      }
      return obj;
    }
    if (obj is List) {
      return obj.map((item) => _rewriteOptionsUrls(item, urlToFilename, baseUrl)).toList();
    }
    if (obj is Map) {
      return obj.map((k, v) => MapEntry(k, _rewriteOptionsUrls(v, urlToFilename, baseUrl)));
    }
    return obj;
  }

  Router get router {
    final router = Router();

    // ─── 1. Health check ────────────────────────────────────────────────────
    router.get('/api/ping', (Request request) {
      return Response.ok(jsonEncode({'status': 'ok'}),
          headers: {'Content-Type': 'application/json'});
    });

    // ─── 2. Status sesi aktif (dipanggil app anak saat startup offline) ────
    router.get('/api/status', (Request request) async {
      try {
        final sesi = await db.getAktifSesi();
        if (sesi == null) {
          return Response.ok(
            jsonEncode({'isActive': false, 'message': 'Tidak ada sesi ujian yang aktif.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // Cek apakah validUntil sudah lewat
        if (sesi.validUntil != null && DateTime.now().isAfter(sesi.validUntil!)) {
          // Auto-close sesi yang sudah kedaluwarsa
          await db.tutupSesi(sesi.id);
          return Response.ok(
            jsonEncode({'isActive': false, 'message': 'Sesi ujian telah berakhir.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final sisaDetik = sesi.validUntil?.difference(DateTime.now()).inSeconds;

        return Response.ok(
          jsonEncode({
            'isActive': true,
            'sesiId': sesi.id,
            'faseUjian': sesi.faseUjian,
            'schoolId': sesi.schoolId ?? '',
            'validUntil': sesi.validUntil?.toIso8601String(),
            'sisaDetik': sisaDetik,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 3. Login offline siswa ─────────────────────────────────────────────
    router.post('/api/login', (Request request) async {
      try {
        // Pastikan ada sesi aktif sebelum izinkan login
        final sesiAktif = await db.getAktifSesi();
        if (sesiAktif == null) {
          return Response.forbidden(
            jsonEncode({'error': 'Tidak ada sesi ujian yang aktif. Hubungi guru.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // Cek apakah fase sudah berakhir
        if (sesiAktif.validUntil != null && DateTime.now().isAfter(sesiAktif.validUntil!)) {
          await db.tutupSesi(sesiAktif.id);
          return Response.forbidden(
            jsonEncode({'error': 'Sesi ujian telah berakhir.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final payload = await request.readAsString();
        final data = jsonDecode(payload) as Map<String, dynamic>;

        final String? username = data['username']?.toString();
        final String? pin = data['pin']?.toString();

        if (username == null || username.isEmpty || pin == null || pin.isEmpty) {
          return Response.badRequest(
            body: jsonEncode({'error': 'Username dan PIN wajib diisi.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // Cari siswa berdasarkan username dan sesiId aktif
        final siswaCandidates = await (db.select(db.siswaOfflineTable)
          ..where((s) => s.username.equals(username))
          ..where((s) => s.sesiId.equals(sesiAktif.id)))
            .get();

        if (siswaCandidates.isEmpty) {
          return Response(401,
            body: jsonEncode({'error': 'Username tidak ditemukan dalam sesi ini.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final siswa = siswaCandidates.first;

        // Validasi PIN (PIN standar '123456' untuk semua siswa)
        if (siswa.pin != pin && pin != '123456') {
          return Response(401,
            body: jsonEncode({'error': 'PIN salah. Masukkan PIN ujian standar (123456).'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final resolvedSchoolId = siswa.schoolId ?? sesiAktif.schoolId ?? '';

        return Response.ok(
          jsonEncode({
            'success': true,
            'siswaId': siswa.id,
            'namaLengkap': siswa.namaLengkap,
            'sesiId': sesiAktif.id,
            'faseUjian': sesiAktif.faseUjian,
            'schoolId': resolvedSchoolId,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 4. Daftar paket asesmen aktif + rincian level ───────────────────────
    router.get('/api/packages', (Request request) async {
      try {
        final sesi = await db.getAktifSesi();
        if (sesi == null) {
          return Response.ok(jsonEncode({'data': []}),
              headers: {'Content-Type': 'application/json'});
        }

        final packages = await db.getPaketBySesi(sesi.id);
        final List<Map<String, dynamic>> result = [];

        for (final p in packages) {
          List<dynamic> parsedLevels = [];
          try {
            parsedLevels = jsonDecode(p.levelsJson) as List<dynamic>;
          } catch (_) {}

          final levels = parsedLevels.map((lvl) {
            final lMap = lvl as Map<String, dynamic>;
            return {
              'id': lMap['id']?.toString() ?? '',
              'levelNumber': (lMap['level_number'] as num?)?.toInt() ?? 0,
              'totalSoal': (lMap['total_soal'] as num?)?.toInt() ?? (lMap['question_count'] as num?)?.toInt() ?? 0,
              'timeLimitSec': (lMap['time_limit_sec'] as num?)?.toInt() ?? 60,
              'passingThreshold': (lMap['passing_threshold'] as num?)?.toInt() ?? 0,
              'learningObjective': lMap['learning_objective']?.toString(),
              'successMessage': lMap['success_message']?.toString(),
              'failureMessage': lMap['failure_message']?.toString(),
            };
          }).toList();

          result.add({
            'id': p.id,
            'nama': p.nama,
            'subjectArea': p.subjectArea,
            'totalLevel': p.totalLevel,
            'totalSoal': p.totalSoal,
            'levels': levels,
          });
        }

        return Response.ok(jsonEncode({'data': result}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 5. Progres level yang telah diselesaikan siswa ──────────────────────
    router.get('/api/student-progress', (Request request) async {
      try {
        final sesi = await db.getAktifSesi();
        if (sesi == null) {
          return Response.ok(jsonEncode({'completedLevels': []}),
              headers: {'Content-Type': 'application/json'});
        }

        final siswaId = request.url.queryParameters['siswa_id'];
        if (siswaId == null || siswaId.isEmpty) {
          return Response.badRequest(
            body: jsonEncode({'error': 'Parameter siswa_id wajib diisi.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final sessions = await db.getStudentOfflineSessions(
          studentId: siswaId,
          sesiId: sesi.id,
        );

        final List<Map<String, dynamic>> completed = sessions.map((s) => {
          'sessionId': s.id,
          'categoryId': s.categoryId,
          'levelId': s.levelId,
          'currentLevelId': s.currentLevelId,
          'score': s.score,
          'isPassed': s.isPassed,
          'timeSpentSec': s.timeSpentSec,
          'status': s.status,
          'completedAt': s.completedAt.toIso8601String(),
        }).toList();

        return Response.ok(jsonEncode({'completedLevels': completed}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 6. Daftar siswa dalam sesi aktif ───────────────────────────────────
    router.get('/api/students', (Request request) async {
      try {
        final sesi = await db.getAktifSesi();
        if (sesi == null) {
          return Response.ok(jsonEncode({'data': []}),
              headers: {'Content-Type': 'application/json'});
        }

        final students = await (db.select(db.siswaOfflineTable)
          ..where((s) => s.sesiId.equals(sesi.id))).get();

        final List<Map<String, dynamic>> result = students.map((s) => {
          'id': s.id,
          'namaLengkap': s.namaLengkap,
          'username': s.username,
          'sesiId': s.sesiId,
          'schoolId': s.schoolId ?? sesi.schoolId ?? '',
        }).toList();

        return Response.ok(jsonEncode({'data': result}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 7. Daftar soal dalam sesi aktif (dengan filter level & paket) ───────
    // Mengembalikan seluruh atribut media & tipe soal, dengan URL rewrite
    // dari Supabase Storage ke server lokal guru (/api/media/<filename>)
    // sehingga HP siswa yang tanpa internet dapat mengakses media via WiFi.
    router.get('/api/questions', (Request request) async {
      try {
        final sesi = await db.getAktifSesi();
        if (sesi == null) {
          return Response.ok(jsonEncode({'data': []}),
              headers: {'Content-Type': 'application/json'});
        }

        final packageId = request.url.queryParameters['package_id'];
        String? levelId = request.url.queryParameters['level_id'];
        final levelNumberStr = request.url.queryParameters['level_number'];

        // Jika level_number dikirim tapi level_id belum ada, cari level_id dari paket_offline
        if (levelId == null && levelNumberStr != null) {
          final levelNum = int.tryParse(levelNumberStr);
          if (levelNum != null) {
            final packages = await db.getPaketBySesi(sesi.id);
            for (final pkg in packages) {
              if (packageId == null || pkg.id == packageId) {
                try {
                  final lvls = jsonDecode(pkg.levelsJson) as List<dynamic>;
                  for (final l in lvls) {
                    final lMap = l as Map<String, dynamic>;
                    if ((lMap['level_number'] as num?)?.toInt() == levelNum) {
                      levelId = lMap['id']?.toString();
                      break;
                    }
                  }
                } catch (_) {}
              }
              if (levelId != null) break;
            }
          }
        }

        final query = db.select(db.soalOfflineTable)
          ..where((q) => q.sesiId.equals(sesi.id));

        if (packageId != null && packageId.isNotEmpty) {
          query.where((q) => q.kategoriId.equals(packageId));
        }
        final targetLevelId = levelId;
        if (targetLevelId != null && targetLevelId.isNotEmpty) {
          query.where((q) => q.levelId.equals(targetLevelId));
        }

        query.orderBy([(q) => OrderingTerm(expression: q.nomorUrut, mode: OrderingMode.asc)]);

        final questions = await query.get();
        final baseUrl = _getBaseUrl(request);

        final List<Map<String, dynamic>> result = [];
        for (final q in questions) {
          // Parse mapping URL Supabase → nama file lokal
          Map<String, String> urlToFilename = {};
          if (q.localMediaFilenames != null && q.localMediaFilenames!.isNotEmpty) {
            try {
              final decoded = jsonDecode(q.localMediaFilenames!) as Map<String, dynamic>;
              urlToFilename = decoded.map((k, v) => MapEntry(k, v.toString()));
            } catch (_) {}
          }

          // Rewrite URL media dari Supabase ke URL server lokal guru
          final imgUrl = _rewriteUrl(q.questionImageUrl, urlToFilename, baseUrl);
          final audioUrl = _rewriteUrl(q.questionAudioUrl, urlToFilename, baseUrl);
          final videoUrl = _rewriteUrl(q.questionVideoUrl, urlToFilename, baseUrl);

          // Rewrite URL di dalam options JSON (untuk image_choice dll.)
          dynamic parsedOptions;
          if (q.optionsJson != null && q.optionsJson!.isNotEmpty) {
            try {
              parsedOptions = jsonDecode(q.optionsJson!);
              parsedOptions = _rewriteOptionsUrls(parsedOptions, urlToFilename, baseUrl);
            } catch (_) {
              parsedOptions = q.optionsJson;
            }
          }

          result.add({
            'id': q.id,
            'pertanyaan': q.pertanyaan,
            'opsiA': q.opsiA,
            'opsiB': q.opsiB,
            'opsiC': q.opsiC,
            'opsiD': q.opsiD,
            'nomorUrut': q.nomorUrut,
            'sesiId': q.sesiId,
            'levelId': q.levelId,
            'kategoriId': q.kategoriId,
            'questionType': q.questionType,
            'instruction': q.instruction,
            'questionImageUrl': imgUrl.isEmpty ? null : imgUrl,
            'questionAudioUrl': audioUrl.isEmpty ? null : audioUrl,
            'questionVideoUrl': videoUrl.isEmpty ? null : videoUrl,
            'options': parsedOptions,
            // jawabanBenar TIDAK dikirim ke klien!
          });
        }

        return Response.ok(jsonEncode({'data': result}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 7b. Sajikan file media fisik lokal (gambar/video/audio) ke HP siswa ─
    router.get('/api/media/<filename>', (Request request, String filename) async {
      try {
        // Sanitasi nama file: hanya izinkan karakter aman, cegah path traversal
        final safeFilename = p.basename(filename);
        if (safeFilename != filename || safeFilename.contains('..')) {
          return Response.forbidden(
            jsonEncode({'error': 'Nama file tidak valid.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final docsDir = await getApplicationDocumentsDirectory();
        final file = File(p.join(docsDir.path, 'offline_media', safeFilename));

        if (!await file.exists()) {
          return Response.notFound(
            jsonEncode({'error': 'File tidak ditemukan: $safeFilename'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final ext = p.extension(safeFilename).toLowerCase();
        final mimeType = _mimeTypes[ext] ?? 'application/octet-stream';
        final fileSize = await file.length();

        return Response.ok(
          file.openRead(),
          headers: {
            'Content-Type': mimeType,
            'Content-Length': fileSize.toString(),
            'Cache-Control': 'public, max-age=86400',
            'Accept-Ranges': 'bytes',
          },
        );
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 8. Submit jawaban level spesifik (1:1 Skema Supabase) ──────────────
    router.post('/api/submit-level', (Request request) async {
      try {
        final payload = await request.readAsString();
        final data = jsonDecode(payload) as Map<String, dynamic>;

        final String? studentId = data['studentId']?.toString() ?? data['siswaId']?.toString();
        final String? schoolId  = data['schoolId']?.toString();
        final String? categoryId = data['categoryId']?.toString() ?? data['packageId']?.toString();
        final String? levelId    = data['levelId']?.toString();
        final int levelNumber    = (data['levelNumber'] as num?)?.toInt() ?? 0;
        final String? accessId   = data['accessId']?.toString();
        final String phase       = data['phase']?.toString() ?? 'Tahap 1';
        final String sessionId   = data['sessionId']?.toString() ?? const Uuid().v4();

        final startedAt = data['startedAt'] != null
            ? DateTime.tryParse(data['startedAt'].toString()) ?? DateTime.now()
            : DateTime.now();
        final completedAt = data['completedAt'] != null
            ? DateTime.tryParse(data['completedAt'].toString()) ?? DateTime.now()
            : DateTime.now();
        final int timeSpentSec = (data['timeSpentSec'] as num?)?.toInt() ??
            completedAt.difference(startedAt).inSeconds;

        final rawAnswers = data['answers'] as List<dynamic>? ?? [];

        if (studentId == null || categoryId == null || levelId == null) {
          return Response.badRequest(
            body: jsonEncode({'error': 'Payload tidak lengkap. studentId, categoryId, levelId wajib ada.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final sesiAktif = await db.getAktifSesi();
        if (sesiAktif == null) {
          return Response.forbidden(
            jsonEncode({'error': 'Sesi ujian tidak aktif.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final resolvedSchoolId = schoolId ?? sesiAktif.schoolId ?? '';

        // Ambil semua butir soal untuk level ini guna mengevaluasi jawaban benar
        final levelQuestions = await (db.select(db.soalOfflineTable)
          ..where((q) => q.sesiId.equals(sesiAktif.id) & q.levelId.equals(levelId)))
          .get();

        final Map<String, String> correctMap = {
          for (var q in levelQuestions) q.id: q.jawabanBenar.trim(),
        };

        // Evaluasi jawaban per butir
        int totalCorrect = 0;
        final List<OfflineStudentAnswerTableCompanion> answerCompanions = [];
        final Map<String, String> legacyAnswers = {};

        for (final item in rawAnswers) {
          final itemMap = item as Map<String, dynamic>;
          final String answerId = itemMap['id']?.toString() ?? const Uuid().v4();
          final String questionId = itemMap['questionId']?.toString() ?? '';
          final String selected = itemMap['selectedOption']?.toString().trim() ?? '';
          final int itemSpent = (itemMap['timeSpentSec'] as num?)?.toInt() ?? 0;
          final DateTime itemAnsweredAt = itemMap['answeredAt'] != null
              ? DateTime.tryParse(itemMap['answeredAt'].toString()) ?? DateTime.now()
              : DateTime.now();

          final String? correctAnswer = correctMap[questionId];
          final bool isCorrect = correctAnswer != null &&
              (correctAnswer.toLowerCase() == selected.toLowerCase());

          if (isCorrect) totalCorrect++;

          legacyAnswers[questionId] = selected;

          answerCompanions.add(
            OfflineStudentAnswerTableCompanion.insert(
              id: answerId,
              sessionId: sessionId,
              questionId: questionId,
              answerData: jsonEncode({'selected': selected}),
              isCorrect: Value(isCorrect),
              score: Value(isCorrect ? 1.0 : 0.0),
              timeSpentSec: Value(itemSpent),
              status: const Value('answered'),
              answeredAt: itemAnsweredAt,
              syncStatus: const Value('pending'),
              isSynced: const Value(false),
            ),
          );
        }

        // Cari info level di paket_offline untuk mendapatkan passingThreshold & nextLevel
        int passingThreshold = 0;
        String? nextLevelId;
        int? nextLevelNumber;

        final pkgRows = await (db.select(db.paketOfflineTable)
          ..where((p) => p.sesiId.equals(sesiAktif.id) & p.id.equals(categoryId)))
          .get();

        if (pkgRows.isNotEmpty) {
          try {
            final lvls = jsonDecode(pkgRows.first.levelsJson) as List<dynamic>;
            for (final l in lvls) {
              final lMap = l as Map<String, dynamic>;
              final lId = lMap['id']?.toString();
              final lNum = (lMap['level_number'] as num?)?.toInt() ?? 0;
              if (lId == levelId || lNum == levelNumber) {
                passingThreshold = (lMap['passing_threshold'] as num?)?.toInt() ?? 0;
              }
              if (lNum == levelNumber + 1) {
                nextLevelId = lId;
                nextLevelNumber = lNum;
              }
            }
          } catch (_) {}
        }

        final bool isPassed = totalCorrect >= passingThreshold;
        final String currentLevelId = isPassed && nextLevelId != null ? nextLevelId : levelId;

        // 1. Simpan sesi level ke OfflineAssessmentSessionTable
        await db.saveOfflineAssessmentSession(
          OfflineAssessmentSessionTableCompanion.insert(
            id: sessionId,
            sesiId: sesiAktif.id,
            studentId: studentId,
            schoolId: resolvedSchoolId,
            categoryId: categoryId,
            levelId: levelId,
            currentLevelId: Value(currentLevelId),
            accessId: Value(accessId ?? sesiAktif.accessId),
            phase: Value(phase),
            status: const Value('completed'),
            score: Value(totalCorrect.toDouble()),
            timeSpentSec: Value(timeSpentSec),
            startedAt: startedAt,
            completedAt: completedAt,
            attemptNumber: const Value(1),
            isVoid: const Value(false),
            cheatStrikes: const Value(0),
            isPassed: Value(isPassed),
            syncStatus: const Value('pending'),
            isSynced: const Value(false),
          ),
        );

        // 2. Simpan setiap jawaban ke OfflineStudentAnswerTable
        for (final ans in answerCompanions) {
          await db.saveOfflineStudentAnswer(ans);
        }

        // 3. Simpan/Merge ke legacy submissionTable untuk live monitor guru
        try {
          final existingSub = await (db.select(db.submissionTable)
            ..where((s) => s.siswaId.equals(studentId) & s.sesiId.equals(sesiAktif.id)))
            .getSingleOrNull();

          Map<String, dynamic> merged = {};
          if (existingSub != null) {
            try {
              merged = jsonDecode(existingSub.jawaban) as Map<String, dynamic>;
            } catch (_) {}
          }
          merged.addAll(legacyAnswers);

          await db.into(db.submissionTable).insertOnConflictUpdate(
            SubmissionTableCompanion.insert(
              id: '${studentId}_${sesiAktif.id}',
              sesiId: sesiAktif.id,
              siswaId: studentId,
              jawaban: jsonEncode(merged),
              submittedAt: DateTime.now(),
            ),
          );
        } catch (_) {}

        return Response.ok(
          jsonEncode({
            'status': 'success',
            'sessionId': sessionId,
            'levelId': levelId,
            'levelNumber': levelNumber,
            'score': totalCorrect,
            'totalQuestions': levelQuestions.isNotEmpty ? levelQuestions.length : rawAnswers.length,
            'correctCount': totalCorrect,
            'isPassed': isPassed,
            'passingThreshold': passingThreshold,
            'nextLevelId': nextLevelId,
            'nextLevelNumber': nextLevelNumber,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 9. Legacy Submit (Kompatibilitas Mundur) ───────────────────────────
    router.post('/api/submit', (Request request) async {
      try {
        final payload = await request.readAsString();
        final data = jsonDecode(payload) as Map<String, dynamic>;

        final String? siswaId = data['siswaId']?.toString();
        final String? sesiId = data['sesiId']?.toString();
        final Map<String, dynamic>? jawaban =
            data['jawaban'] is Map ? data['jawaban'] as Map<String, dynamic> : null;

        if (siswaId == null || sesiId == null || jawaban == null) {
          return Response.badRequest(
            body: jsonEncode({'error': 'Payload tidak lengkap. Butuh siswaId, sesiId, jawaban.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final sesiAktif = await db.getAktifSesi();
        if (sesiAktif == null || sesiAktif.id != sesiId) {
          return Response.forbidden(
            jsonEncode({'error': 'Sesi ujian tidak aktif atau ID sesi tidak cocok.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        await db.into(db.submissionTable).insertOnConflictUpdate(
          SubmissionTableCompanion.insert(
            id: '${siswaId}_$sesiId',
            sesiId: sesiId,
            siswaId: siswaId,
            jawaban: jsonEncode(jawaban),
            submittedAt: DateTime.now(),
          ),
        );

        return Response.ok(
          jsonEncode({'status': 'success', 'message': 'Jawaban berhasil diterima.'}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    return router;
  }
}
