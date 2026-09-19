import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Model butir soal dari server guru.
///
/// Mendukung seluruh tipe soal yang ada di Supabase:
/// - `multiple_choice`  : opsiA–opsiD berisi teks jawaban pilihan.
/// - `image_choice`     : [options] berisi `List<{url, label}>` pilihan gambar.
/// - `audio_question`   : [questionAudioUrl] berisi URL audio stimulus.
/// - `video_question`   : [questionVideoUrl] berisi URL video stimulus.
/// - `drag_drop`        : [options] berisi struktur pasangan item yang akan diseret.
///
/// URL media ([questionImageUrl], [questionAudioUrl], [questionVideoUrl], dan
/// URL di dalam [options]) sudah di-rewrite oleh server guru ke URL server
/// lokal (http://\<ip-guru\>:8080/api/media/\<filename\>) sehingga HP siswa
/// dapat mengaksesnya tanpa internet, hanya melalui WiFi lokal.
class OfflineSoal {
  final String id;
  final String pertanyaan;
  final String opsiA;
  final String opsiB;
  final String opsiC;
  final String opsiD;
  final int nomorUrut;
  final String? kategoriId;
  final String? levelId;

  // ─── Media & Tipe Soal (baru, dari Tahap 2 Multimedia Offline) ────────────

  /// Tipe soal: `multiple_choice`, `image_choice`, `audio_question`,
  /// `video_question`, `drag_drop`, `voice_recording`.
  final String questionType;

  /// Instruksi soal (opsional) — ditampilkan sebagai teks keterangan di atas soal.
  final String? instruction;

  /// URL gambar stimulus soal (sudah di-rewrite ke URL server lokal guru).
  final String? questionImageUrl;

  /// URL audio stimulus soal (sudah di-rewrite ke URL server lokal guru).
  final String? questionAudioUrl;

  /// URL video stimulus soal (sudah di-rewrite ke URL server lokal guru).
  final String? questionVideoUrl;

  /// Opsi jawaban dalam format JSON mentah — strukturnya bergantung pada [questionType]:
  /// - `multiple_choice`  : `List<String>` → ['Jawaban A', 'Jawaban B', ...]
  /// - `image_choice`     : `List<Map>`    → [{url: '...', label: '...'},...]
  /// - `drag_drop`        : `Map`          → {items: [...], pairs: [...]}
  /// - tipe lain          : null atau struktur variatif
  final dynamic options;

  /// Field lama — dipertahankan untuk kompatibilitas mundur.
  /// Untuk soal baru, gunakan [questionAudioUrl] dan [questionVideoUrl].
  @Deprecated('Gunakan questionImageUrl, questionAudioUrl, atau questionVideoUrl.')
  final String? mediaUrl;

  const OfflineSoal({
    required this.id,
    required this.pertanyaan,
    required this.opsiA,
    required this.opsiB,
    required this.opsiC,
    required this.opsiD,
    required this.nomorUrut,
    this.kategoriId,
    this.levelId,
    this.questionType = 'multiple_choice',
    this.instruction,
    this.questionImageUrl,
    this.questionAudioUrl,
    this.questionVideoUrl,
    this.options,
    // ignore: deprecated_member_use_from_same_package
    this.mediaUrl,
  });

  factory OfflineSoal.fromJson(Map<String, dynamic> json) {
    return OfflineSoal(
      id:          json['id']?.toString() ?? '',
      pertanyaan:  json['pertanyaan']?.toString() ?? '',
      opsiA:       json['opsiA']?.toString() ?? '',
      opsiB:       json['opsiB']?.toString() ?? '',
      opsiC:       json['opsiC']?.toString() ?? '',
      opsiD:       json['opsiD']?.toString() ?? '',
      nomorUrut:   (json['nomorUrut'] as num?)?.toInt() ?? 0,
      kategoriId:  json['kategoriId']?.toString(),
      levelId:     json['levelId']?.toString(),
      // Field media & tipe baru
      questionType:     json['questionType']?.toString() ?? 'multiple_choice',
      instruction:      json['instruction']?.toString(),
      questionImageUrl: json['questionImageUrl']?.toString(),
      questionAudioUrl: json['questionAudioUrl']?.toString(),
      questionVideoUrl: json['questionVideoUrl']?.toString(),
      options:          json['options'],
      // Field lama (kompatibilitas mundur)
      // ignore: deprecated_member_use_from_same_package
      mediaUrl:    json['mediaUrl']?.toString(),
    );
  }

  /// Apakah soal ini memiliki gambar stimulus.
  bool get hasImage => questionImageUrl != null && questionImageUrl!.isNotEmpty;

  /// Apakah soal ini memiliki audio stimulus.
  bool get hasAudio => questionAudioUrl != null && questionAudioUrl!.isNotEmpty;

  /// Apakah soal ini memiliki video stimulus.
  bool get hasVideo => questionVideoUrl != null && questionVideoUrl!.isNotEmpty;

  /// Apakah soal ini memiliki instruksi teks.
  bool get hasInstruction => instruction != null && instruction!.isNotEmpty;

  /// Apakah soal ini bertipe pilihan gambar.
  bool get isImageChoice => questionType == 'image_choice';

  /// Apakah soal ini bertipe pilihan teks biasa.
  bool get isMultipleChoice => questionType == 'multiple_choice';

  /// Parsing pilihan gambar untuk tipe `image_choice`.
  /// Mengembalikan list `{url, label}` map, atau list kosong jika bukan image_choice.
  List<Map<String, String>> get imageChoices {
    if (!isImageChoice || options == null) return [];
    try {
      final raw = options is List ? options as List : [];
      return raw
          .whereType<Map>()
          .map((m) => {
                'url': m['url']?.toString() ?? m['imageUrl']?.toString() ?? '',
                'label': m['label']?.toString() ?? m['text']?.toString() ?? '',
              })
          .toList();
    } catch (_) {
      return [];
    }
  }
}


/// Model status sesi dari server guru
class OfflineSesiStatus {
  final bool isActive;
  final String? sesiId;
  final String? faseUjian;
  final String? schoolId;
  final DateTime? validUntil;
  final int? sisaDetik;
  final String? message;

  const OfflineSesiStatus({
    required this.isActive,
    this.sesiId,
    this.faseUjian,
    this.schoolId,
    this.validUntil,
    this.sisaDetik,
    this.message,
  });

  factory OfflineSesiStatus.fromJson(Map<String, dynamic> json) {
    return OfflineSesiStatus(
      isActive:   json['isActive'] as bool? ?? false,
      sesiId:     json['sesiId']?.toString(),
      faseUjian:  json['faseUjian']?.toString(),
      schoolId:   json['schoolId']?.toString(),
      validUntil: json['validUntil'] != null
          ? DateTime.tryParse(json['validUntil'].toString())
          : null,
      sisaDetik:  (json['sisaDetik'] as num?)?.toInt(),
      message:    json['message']?.toString(),
    );
  }
}

/// Model level pada paket asesmen offline
class OfflineLevelInfo {
  final String id;
  final int levelNumber;
  final int totalSoal;
  final int timeLimitSec;
  final int passingThreshold;
  final String? learningObjective;
  final String? successMessage;
  final String? failureMessage;

  const OfflineLevelInfo({
    required this.id,
    required this.levelNumber,
    required this.totalSoal,
    required this.timeLimitSec,
    required this.passingThreshold,
    this.learningObjective,
    this.successMessage,
    this.failureMessage,
  });

  factory OfflineLevelInfo.fromJson(Map<String, dynamic> json) {
    return OfflineLevelInfo(
      id: json['id']?.toString() ?? '',
      levelNumber: (json['levelNumber'] as num?)?.toInt() ?? 0,
      totalSoal: (json['totalSoal'] as num?)?.toInt() ?? 0,
      timeLimitSec: (json['timeLimitSec'] as num?)?.toInt() ?? 60,
      passingThreshold: (json['passingThreshold'] as num?)?.toInt() ?? 0,
      learningObjective: json['learningObjective']?.toString(),
      successMessage: json['successMessage']?.toString(),
      failureMessage: json['failureMessage']?.toString(),
    );
  }
}

/// Model paket asesmen offline (misal Literasi Membaca, Numerasi)
class OfflinePackage {
  final String id;
  final String nama;
  final String? subjectArea;
  final int totalLevel;
  final int totalSoal;
  final List<OfflineLevelInfo> levels;

  const OfflinePackage({
    required this.id,
    required this.nama,
    this.subjectArea,
    required this.totalLevel,
    required this.totalSoal,
    required this.levels,
  });

  factory OfflinePackage.fromJson(Map<String, dynamic> json) {
    final rawLevels = (json['levels'] as List<dynamic>?) ?? [];
    return OfflinePackage(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      subjectArea: json['subjectArea']?.toString(),
      totalLevel: (json['totalLevel'] as num?)?.toInt() ?? 0,
      totalSoal: (json['totalSoal'] as num?)?.toInt() ?? 0,
      levels: rawLevels
          .map((l) => OfflineLevelInfo.fromJson(l as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Sesi level yang sudah diselesaikan siswa
class OfflineCompletedLevel {
  final String sessionId;
  final String categoryId;
  final String levelId;
  final String? currentLevelId;
  final double score;
  final bool isPassed;
  final int timeSpentSec;
  final String status;
  final DateTime? completedAt;

  const OfflineCompletedLevel({
    required this.sessionId,
    required this.categoryId,
    required this.levelId,
    this.currentLevelId,
    required this.score,
    required this.isPassed,
    required this.timeSpentSec,
    required this.status,
    this.completedAt,
  });

  factory OfflineCompletedLevel.fromJson(Map<String, dynamic> json) {
    return OfflineCompletedLevel(
      sessionId: json['sessionId']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      levelId: json['levelId']?.toString() ?? '',
      currentLevelId: json['currentLevelId']?.toString(),
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      isPassed: json['isPassed'] as bool? ?? false,
      timeSpentSec: (json['timeSpentSec'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'completed',
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'].toString())
          : null,
    );
  }
}

/// Progres siswa yang dikembalikan oleh server guru
class OfflineStudentProgress {
  final List<OfflineCompletedLevel> completedLevels;

  const OfflineStudentProgress({required this.completedLevels});

  factory OfflineStudentProgress.fromJson(Map<String, dynamic> json) {
    final list = (json['completedLevels'] as List<dynamic>?) ?? [];
    return OfflineStudentProgress(
      completedLevels: list
          .map((e) => OfflineCompletedLevel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Cek apakah suatu level sudah diselesaikan oleh siswa
  bool isLevelCompleted(String levelId) {
    return completedLevels.any((c) => c.levelId == levelId);
  }

  /// Cek apakah suatu level sudah lulus oleh siswa
  bool isLevelPassed(String levelId) {
    return completedLevels.any((c) => c.levelId == levelId && c.isPassed);
  }

  /// Ambil skor untuk suatu level jika sudah pernah dikerjakan
  double? getScore(String levelId) {
    for (final c in completedLevels) {
      if (c.levelId == levelId) return c.score;
    }
    return null;
  }
}

/// Hasil pengumpulan jawaban 1 level
class OfflineLevelSubmitResult {
  final String status;
  final String sessionId;
  final String levelId;
  final int levelNumber;
  final int score;
  final int totalQuestions;
  final int correctCount;
  final bool isPassed;
  final int passingThreshold;
  final String? nextLevelId;
  final int? nextLevelNumber;

  const OfflineLevelSubmitResult({
    required this.status,
    required this.sessionId,
    required this.levelId,
    required this.levelNumber,
    required this.score,
    required this.totalQuestions,
    required this.correctCount,
    required this.isPassed,
    required this.passingThreshold,
    this.nextLevelId,
    this.nextLevelNumber,
  });

  factory OfflineLevelSubmitResult.fromJson(Map<String, dynamic> json) {
    return OfflineLevelSubmitResult(
      status: json['status']?.toString() ?? 'success',
      sessionId: json['sessionId']?.toString() ?? '',
      levelId: json['levelId']?.toString() ?? '',
      levelNumber: (json['levelNumber'] as num?)?.toInt() ?? 0,
      score: (json['score'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      isPassed: json['isPassed'] as bool? ?? false,
      passingThreshold: (json['passingThreshold'] as num?)?.toInt() ?? 0,
      nextLevelId: json['nextLevelId']?.toString(),
      nextLevelNumber: (json['nextLevelNumber'] as num?)?.toInt(),
    );
  }
}

/// HTTP client untuk berkomunikasi dengan server guru (Shelf HTTP).
class OfflineApiClient {
  final String serverUrl;
  final Duration timeout;

  OfflineApiClient({
    required this.serverUrl,
    this.timeout = const Duration(seconds: 10),
  });

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Uri _uri(String path, [Map<String, dynamic>? queryParameters]) {
    final base = Uri.parse(serverUrl);
    return base.replace(
      path: '${base.path.isEmpty || base.path == '/' ? '' : base.path}$path',
      queryParameters: queryParameters,
    );
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Map<String, dynamic> _decode(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    // Coba parse pesan error dari server
    try {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final msg = body['error'] ?? body['message'] ?? 'Error ${res.statusCode}';
      throw OfflineApiException(msg.toString(), statusCode: res.statusCode);
    } catch (e) {
      if (e is OfflineApiException) rethrow;
      throw OfflineApiException('Error ${res.statusCode}', statusCode: res.statusCode);
    }
  }

  // ─── API Calls ───────────────────────────────────────────────────────────

  /// Cek konektivitas ke server guru.
  Future<bool> ping() async {
    try {
      final res = await http.get(_uri('/api/ping'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Cek status sesi aktif — dipanggil sebelum login dan berkala selama ujian.
  Future<OfflineSesiStatus> getStatus() async {
    try {
      final res = await http.get(_uri('/api/status'), headers: _headers)
          .timeout(timeout);
      final json = _decode(res);
      return OfflineSesiStatus.fromJson(json);
    } on OfflineApiException {
      rethrow;
    } on SocketException {
      throw const OfflineApiException('Tidak bisa terhubung ke server guru. Pastikan WiFi sama.');
    } on Exception catch (e) {
      throw OfflineApiException('Terjadi kesalahan: $e');
    }
  }

  /// Login offline dengan username & PIN ke server guru.
  ///
  /// Returns: { siswaId, namaLengkap, sesiId, faseUjian, schoolId }
  Future<Map<String, dynamic>> login({
    required String username,
    required String pin,
  }) async {
    try {
      final res = await http.post(
        _uri('/api/login'),
        headers: _headers,
        body: jsonEncode({'username': username, 'pin': pin}),
      ).timeout(timeout);
      return _decode(res);
    } on OfflineApiException {
      rethrow;
    } on SocketException {
      throw const OfflineApiException('Koneksi terputus. Pastikan terhubung WiFi yang sama dengan guru.');
    } on Exception catch (e) {
      throw OfflineApiException('Login gagal: $e');
    }
  }

  /// Ambil daftar paket asesmen (Literasi, Numerasi) beserta detail level dari server guru.
  Future<List<OfflinePackage>> getPackages() async {
    try {
      final res = await http.get(_uri('/api/packages'), headers: _headers)
          .timeout(timeout);
      final json = _decode(res);
      final list = (json['data'] as List<dynamic>?) ?? [];
      return list.map((e) => OfflinePackage.fromJson(e as Map<String, dynamic>)).toList();
    } on OfflineApiException {
      rethrow;
    } on SocketException {
      throw const OfflineApiException('Koneksi terputus saat mengambil paket asesmen.');
    } on Exception catch (e) {
      throw OfflineApiException('Gagal ambil paket: $e');
    }
  }

  /// Ambil riwayat level yang telah diselesaikan oleh siswa tertentu dalam sesi ini.
  Future<OfflineStudentProgress> getStudentProgress(String siswaId) async {
    try {
      final res = await http.get(
        _uri('/api/student-progress', {'siswa_id': siswaId}),
        headers: _headers,
      ).timeout(timeout);
      final json = _decode(res);
      return OfflineStudentProgress.fromJson(json);
    } on OfflineApiException {
      rethrow;
    } on SocketException {
      throw const OfflineApiException('Koneksi terputus saat mengambil progres siswa.');
    } on Exception catch (e) {
      throw OfflineApiException('Gagal ambil progres: $e');
    }
  }

  /// Ambil daftar butir soal, opsional dengan filter paket dan level.
  Future<List<OfflineSoal>> getSoal({
    String? packageId,
    String? levelId,
    int? levelNumber,
  }) async {
    try {
      final qParams = <String, String>{};
      if (packageId != null && packageId.isNotEmpty) qParams['package_id'] = packageId;
      if (levelId != null && levelId.isNotEmpty) qParams['level_id'] = levelId;
      if (levelNumber != null) qParams['level_number'] = levelNumber.toString();

      final res = await http.get(
        _uri('/api/questions', qParams.isNotEmpty ? qParams : null),
        headers: _headers,
      ).timeout(timeout);
      final json = _decode(res);
      final list = (json['data'] as List<dynamic>?) ?? [];
      return list.map((e) => OfflineSoal.fromJson(e as Map<String, dynamic>)).toList();
    } on OfflineApiException {
      rethrow;
    } on SocketException {
      throw const OfflineApiException('Koneksi terputus saat mengambil soal.');
    } on Exception catch (e) {
      throw OfflineApiException('Gagal ambil soal: $e');
    }
  }

  /// Kirim jawaban 1 level untuk dinilai dan disimpan langsung 1:1 ke skema Supabase.
  Future<OfflineLevelSubmitResult> submitLevel({
    required String studentId,
    required String sessionId,
    required String categoryId,
    required String levelId,
    required int levelNumber,
    required List<Map<String, dynamic>> answers,
    required int timeSpentSec,
    String? schoolId,
    String? phase,
  }) async {
    try {
      final payload = <String, dynamic>{
        'studentId': studentId,
        'sessionId': sessionId,
        'categoryId': categoryId,
        'levelId': levelId,
        'levelNumber': levelNumber,
        'answers': answers,
        'timeSpentSec': timeSpentSec,
      };
      if (schoolId != null) payload['schoolId'] = schoolId;
      if (phase != null) payload['phase'] = phase;

      final res = await http.post(
        _uri('/api/submit-level'),
        headers: _headers,
        body: jsonEncode(payload),
      ).timeout(timeout);
      final json = _decode(res);
      return OfflineLevelSubmitResult.fromJson(json);
    } on OfflineApiException {
      rethrow;
    } on SocketException {
      throw const OfflineApiException('Koneksi terputus saat mengumpulkan jawaban level. Coba lagi.');
    } on Exception catch (e) {
      throw OfflineApiException('Gagal kumpul level: $e');
    }
  }

  /// Kirim jawaban ke server guru (Legacy submit).
  ///
  /// `jawaban` = Map string soalId ke pilihanJawaban
  Future<void> submitJawaban({
    required String siswaId,
    required String sesiId,
    required Map<String, String> jawaban,
  }) async {
    try {
      final res = await http.post(
        _uri('/api/submit'),
        headers: _headers,
        body: jsonEncode({
          'siswaId': siswaId,
          'sesiId': sesiId,
          'jawaban': jawaban,
        }),
      ).timeout(timeout);
      _decode(res);
    } on OfflineApiException {
      rethrow;
    } on SocketException {
      throw const OfflineApiException('Koneksi terputus saat mengirim jawaban. Coba lagi.');
    } on Exception catch (e) {
      throw OfflineApiException('Gagal kirim jawaban: $e');
    }
  }
}

/// Exception khusus untuk error API offline agar mudah ditampilkan di UI.
class OfflineApiException implements Exception {
  final String message;
  final int? statusCode;

  const OfflineApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
