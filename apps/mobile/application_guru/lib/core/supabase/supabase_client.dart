import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../storage/secure_storage.dart';

/// Konfigurasi Supabase untuk aplikasi Guru.
///
/// POLA PENTING — In-Memory Token Cache:
/// Token dibaca SEKALI dari SecureStorage saat startup, lalu di-cache di memori.
/// accessToken callback membaca dari memori (bukan disk) agar tidak memicu
/// concurrent Android Keystore access yang menyebabkan ANR/deadlock.
class SupabaseConfig {
  static final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  static final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  /// Token JWT yang di-cache di memori.
  /// null = belum login (Supabase akan menggunakan anon key).
  static String? _cachedToken;

  /// Menyimpan token baru ke memori DAN ke SecureStorage.
  /// Dipanggil oleh auth_provider setelah login berhasil.
  static Future<void> setToken(String token) async {
    _cachedToken = token;
    try {
      await secureStorage.write(key: StorageKeys.teacherJwt, value: token);
    } catch (e) {
      debugPrint('[Supabase] Error saving token to storage: $e');
    }
  }

  /// Menghapus token dari memori DAN dari SecureStorage.
  /// Dipanggil oleh auth_provider saat logout.
  static Future<void> clearToken() async {
    _cachedToken = null;
    try {
      await secureStorage.deleteAll();
    } catch (e) {
      debugPrint('[Supabase] Error clearing storage: $e');
    }
  }

  /// Inisialisasi Supabase. Dipanggil sekali di main().
  /// Membaca token dari disk SEKALI dan menyimpan ke cache memori.
  static Future<void> initialize() async {
    // Baca token SEKALI dari disk — setelah ini semua read dari memori
    try {
      _cachedToken = await secureStorage
          .read(key: StorageKeys.teacherJwt)
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('[Supabase] Error reading initial token: $e');
      _cachedToken = null;
    }

    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
      // Callback ini dipanggil setiap request — HARUS cepat dan tidak async I/O
      accessToken: () async => _cachedToken,
    );
  }

  /// Akses Supabase client di mana saja.
  static SupabaseClient get client => Supabase.instance.client;
}
