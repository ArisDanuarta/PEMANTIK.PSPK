import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Model soal dari server guru
class OfflineSoal {
  final String id;
  final String pertanyaan;
  final String opsiA;
  final String opsiB;
  final String opsiC;
  final String opsiD;
  final int nomorUrut;

  const OfflineSoal({
    required this.id,
    required this.pertanyaan,
    required this.opsiA,
    required this.opsiB,
    required this.opsiC,
    required this.opsiD,
    required this.nomorUrut,
  });

  factory OfflineSoal.fromJson(Map<String, dynamic> json) {
    return OfflineSoal(
      id:         json['id']?.toString() ?? '',
      pertanyaan: json['pertanyaan']?.toString() ?? '',
      opsiA:      json['opsiA']?.toString() ?? '',
      opsiB:      json['opsiB']?.toString() ?? '',
      opsiC:      json['opsiC']?.toString() ?? '',
      opsiD:      json['opsiD']?.toString() ?? '',
      nomorUrut:  (json['nomorUrut'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Model status sesi dari server guru
class OfflineSesiStatus {
  final bool isActive;
  final String? sesiId;
  final String? faseUjian;
  final DateTime? validUntil;
  final int? sisaDetik;
  final String? message;

  const OfflineSesiStatus({
    required this.isActive,
    this.sesiId,
    this.faseUjian,
    this.validUntil,
    this.sisaDetik,
    this.message,
  });

  factory OfflineSesiStatus.fromJson(Map<String, dynamic> json) {
    return OfflineSesiStatus(
      isActive:   json['isActive'] as bool? ?? false,
      sesiId:     json['sesiId']?.toString(),
      faseUjian:  json['faseUjian']?.toString(),
      validUntil: json['validUntil'] != null
          ? DateTime.tryParse(json['validUntil'].toString())
          : null,
      sisaDetik:  (json['sisaDetik'] as num?)?.toInt(),
      message:    json['message']?.toString(),
    );
  }
}

/// HTTP client untuk berkomunikasi dengan server guru (Shelf HTTP).
///
/// Semua metode mengembalikan hasil atau melempar [OfflineApiException]
/// sehingga UI bisa menampilkan pesan yang berarti.
class OfflineApiClient {
  final String serverUrl;
  final Duration timeout;

  OfflineApiClient({
    required this.serverUrl,
    this.timeout = const Duration(seconds: 10),
  });

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Uri _uri(String path) => Uri.parse('$serverUrl$path');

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
  /// Returns: { siswaId, namaLengkap, sesiId, faseUjian }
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

  /// Ambil daftar soal untuk sesi aktif.
  Future<List<OfflineSoal>> getSoal() async {
    try {
      final res = await http.get(_uri('/api/questions'), headers: _headers)
          .timeout(timeout);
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

  /// Kirim jawaban ke server guru.
  ///
  /// [jawaban] = Map<soalId, pilihanJawaban> (contoh: `{'abc-123': 'A', ...}`)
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
      _decode(res); // throws jika server mengembalikan error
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
