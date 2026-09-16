import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../storage/secure_storage.dart';

/// Konfigurasi Supabase untuk aplikasi Guru.
class SupabaseConfig {
  static final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  static final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  /// Token JWT yang di-cache di memori.
  static String? _cachedToken;
  static String? _cachedRefreshToken;
  static int? _cachedExpiresAt;

  /// Update token di memory (dipanggil dari AuthProvider).
  /// Kita tidak lagi write ke storage di sini, karena digabungkan
  /// di AuthProvider sebagai satu JSON object (teacherSession).
  static void setToken(String token) {
    if (_cachedToken != token) {
      _cachedToken = token;
      _authClient = null; // Paksa pembuatan ulang client dengan token baru
    }
  }

  /// Menghapus token dari memori DAN dari SecureStorage.
  static Future<void> clearToken() async {
    _cachedToken = null;
    _cachedRefreshToken = null;
    _cachedExpiresAt = null;
    _authClient = null; // Reset auth client
    try {
      await deleteAllSecure();
    } catch (e) {
      debugPrint('[Supabase] Error clearing storage: $e');
    }
  }

  /// Inisialisasi Supabase. Dipanggil sekali di main().
  static Future<void> initialize() async {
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

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      accessToken: () async {
        return _cachedToken;
      },
    );

    // Jika ada session tersimpan, pulihkan sesi tersebut ke Supabase Auth
    // Hal ini sangat penting agar PostgREST dan RLS secara otomatis
    // mengirimkan header Authorization: Bearer <token>.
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

          // Simpan token yang di-refresh (jika ada) kembali ke memory dan storage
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
      }
    }
  }

  static SupabaseClient? _authClient;

  /// Akses Supabase client yang secara eksplisit mengirimkan token JWT di header.
  /// Ini menghindari masalah di Supabase-flutter v2 di mana REST client
  /// kadang mengabaikan sesi auth jika setSession gagal.
  static SupabaseClient get client {
    if (_cachedToken != null) {
      if (_authClient == null) {
        _authClient = SupabaseClient(
          supabaseUrl,
          supabaseAnonKey,
          headers: {
            'Authorization': 'Bearer $_cachedToken',
          },
        );
      }
      return _authClient!;
    }
    return Supabase.instance.client;
  }
}
