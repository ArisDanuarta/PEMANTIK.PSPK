import 'dart:convert';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../storage/secure_storage.dart';

/// Konfigurasi Supabase untuk aplikasi Guru.
///
/// ARSITEKTUR AUTH:
/// - Kita menggunakan Supabase.initialize() TANPA accessToken callback.
/// - Setelah login via Edge Function, kita panggil auth.setSession(refreshToken)
///   agar Supabase Auth SDK mengelola session secara internal.
/// - Dengan ini, auth.uid() di RLS bekerja normal karena ada auth session aktif.
class SupabaseConfig {
  static final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  static final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  /// Token JWT yang di-cache di memori (untuk referensi, bukan untuk inject manual).
  static String? _cachedToken;
  static String? _cachedRefreshToken;
  static int? _cachedExpiresAt;

  /// Update token di memory (dipanggil dari AuthProvider setelah login).
  static void setToken(String token) {
    _cachedToken = token;
  }

  /// Menghapus token dari memori DAN dari SecureStorage, dan sign out dari Supabase Auth.
  static Future<void> clearToken() async {
    _cachedToken = null;
    _cachedRefreshToken = null;
    _cachedExpiresAt = null;
    try {
      // Sign out dari Supabase Auth agar session dihapus dari memori
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      debugPrint('[Supabase] Error signing out: $e');
    }
    try {
      await deleteAllSecure();
    } catch (e) {
      debugPrint('[Supabase] Error clearing storage: $e');
    }
  }

  /// Inisialisasi Supabase. Dipanggil sekali di main().
  /// PENTING: Tidak menggunakan accessToken callback agar auth.uid() di RLS berfungsi.
  static Future<void> initialize() async {
    // Baca token dari storage terlebih dahulu
    try {
      final sessionStr = await readSecure(
        StorageKeys.teacherSession,
      ).timeout(const Duration(seconds: 3));

      if (sessionStr != null) {
        final sessionData = jsonDecode(sessionStr) as Map<String, dynamic>;
        _cachedToken = sessionData['access_token'];
        _cachedRefreshToken = sessionData['refresh_token'];
        if (sessionData['expires_at'] != null) {
          _cachedExpiresAt = (sessionData['expires_at'] as num).toInt();
        }
      }
    } catch (e) {
      debugPrint('[Supabase] Error reading initial token: $e');
      _cachedToken = null;
      _cachedRefreshToken = null;
      _cachedExpiresAt = null;
    }

    // Inisialisasi Supabase TANPA accessToken callback
    // agar Supabase Auth SDK bisa mengelola session secara normal
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey, // ignore: deprecated_member_use
    );

    // Jika ada session tersimpan, pulihkan sesi ke Supabase Auth
    // Ini memungkinkan auth.uid() bekerja di semua RLS policy
    if (_cachedRefreshToken != null) {
      try {
        final res = await Supabase.instance.client.auth.setSession(
          _cachedRefreshToken!,
        );
        if (res.session != null) {
          _cachedToken = res.session!.accessToken;
          _cachedRefreshToken = res.session!.refreshToken;
          _cachedExpiresAt =
              DateTime.now().millisecondsSinceEpoch +
              ((res.session!.expiresIn ?? 3600) * 1000);

          log('[Supabase] Session dipulihkan saat startup.');

          // Simpan token yang di-refresh kembali ke storage
          readSecure(StorageKeys.teacherSession).then((sessionStr) {
            if (sessionStr != null) {
              final sessionData =
                  jsonDecode(sessionStr) as Map<String, dynamic>;
              sessionData['access_token'] = _cachedToken;
              sessionData['refresh_token'] = _cachedRefreshToken;
              sessionData['expires_at'] = _cachedExpiresAt;
              writeSecure(StorageKeys.teacherSession, jsonEncode(sessionData));
            }
          });
        }
      } catch (e) {
        debugPrint('[Supabase] Gagal merestore session awal: $e');
        // Session mungkin expired, user perlu login ulang
        // Hapus sesi yang tidak valid agar tidak loop
        await deleteAllSecure();
        _cachedToken = null;
        _cachedRefreshToken = null;
        _cachedExpiresAt = null;
      }
    }
  }

  /// Akses Supabase client singleton.
  /// auth.uid() berfungsi karena session dikelola oleh Supabase Auth SDK.
  static SupabaseClient get client {
    return Supabase.instance.client;
  }
}
