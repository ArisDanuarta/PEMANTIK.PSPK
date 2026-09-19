import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Kunci-kunci yang dipakai untuk menyimpan konfigurasi server guru.
const _kServerUrl = 'offline_server_url';
const _kSiswaId  = 'offline_siswa_id';
const _kNama     = 'offline_nama';
const _kSesiId   = 'offline_sesi_id';
const _kFase     = 'offline_fase';
const _kSchoolId = 'offline_school_id';

/// Menyimpan & membaca konfigurasi koneksi ke server guru via SecureStorage.
///
/// Data disimpan per sesi — saat siswa logout offline atau sesi berakhir,
/// data ini harus dihapus agar tidak bocor ke sesi berikutnya.
class OfflineServerConfig {
  static const _storage = FlutterSecureStorage();

  // ─── Simpan ─────────────────────────────────────────────────────────────

  static Future<void> saveServerUrl(String url) async {
    await _storage.write(key: _kServerUrl, value: url);
  }

  static Future<void> saveLoginData({
    required String siswaId,
    required String namaLengkap,
    required String sesiId,
    required String faseUjian,
    String? schoolId,
  }) async {
    await _storage.write(key: _kSiswaId, value: siswaId);
    await _storage.write(key: _kNama,    value: namaLengkap);
    await _storage.write(key: _kSesiId,  value: sesiId);
    await _storage.write(key: _kFase,    value: faseUjian);
    if (schoolId != null && schoolId.isNotEmpty) {
      await _storage.write(key: _kSchoolId, value: schoolId);
    }
  }

  // ─── Baca ────────────────────────────────────────────────────────────────

  static Future<String?> getServerUrl()   => _storage.read(key: _kServerUrl);
  static Future<String?> getSiswaId()     => _storage.read(key: _kSiswaId);
  static Future<String?> getNama()        => _storage.read(key: _kNama);
  static Future<String?> getSesiId()      => _storage.read(key: _kSesiId);
  static Future<String?> getFaseUjian()   => _storage.read(key: _kFase);
  static Future<String?> getSchoolId()    => _storage.read(key: _kSchoolId);

  /// Apakah siswa sudah login ke server guru?
  static Future<bool> isLoggedInOffline() async {
    final id  = await _storage.read(key: _kSiswaId);
    final url = await _storage.read(key: _kServerUrl);
    return id != null && url != null;
  }

  /// Apakah server URL tersimpan (tapi belum tentu login)?
  static Future<bool> hasServerUrl() async {
    final url = await _storage.read(key: _kServerUrl);
    return url != null && url.isNotEmpty;
  }

  // ─── Hapus ───────────────────────────────────────────────────────────────

  /// Hapus data login offline saja (URL server tetap), untuk re-login.
  static Future<void> clearLoginData() async {
    await _storage.delete(key: _kSiswaId);
    await _storage.delete(key: _kNama);
    await _storage.delete(key: _kSesiId);
    await _storage.delete(key: _kFase);
    await _storage.delete(key: _kSchoolId);
  }

  /// Hapus semua data offline termasuk server URL (sesi benar-benar selesai).
  static Future<void> clearAll() async {
    await _storage.delete(key: _kServerUrl);
    await _storage.delete(key: _kSiswaId);
    await _storage.delete(key: _kNama);
    await _storage.delete(key: _kSesiId);
    await _storage.delete(key: _kFase);
    await _storage.delete(key: _kSchoolId);
  }
}
