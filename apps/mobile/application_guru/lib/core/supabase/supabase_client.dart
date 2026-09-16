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

  /// Update token di memory (dipanggil dari AuthProvider).
  /// Kita tidak lagi write ke storage di sini, karena digabungkan
  /// di AuthProvider sebagai satu JSON object (teacherSession).
  static void setToken(String token) {
    _cachedToken = token;
  }

  /// Menghapus token dari memori DAN dari SecureStorage.
  static Future<void> clearToken() async {
    _cachedToken = null;
    try {
      await deleteAllSecure();
    } catch (e) {
      debugPrint('[Supabase] Error clearing storage: $e');
    }
  }

  /// Inisialisasi Supabase. Dipanggil sekali di main().
  static Future<void> initialize() async {
    try {
      final sessionStr = await readSecure(StorageKeys.teacherSession)
          .timeout(const Duration(seconds: 3));
          
      if (sessionStr != null) {
        final sessionData = jsonDecode(sessionStr) as Map<String, dynamic>;
        _cachedToken = sessionData['access_token'];
      }
    } catch (e) {
      debugPrint('[Supabase] Error reading initial token: $e');
      _cachedToken = null;
    }

    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
      accessToken: () async => _cachedToken,
    );
  }

  /// Akses Supabase client di mana saja.
  static SupabaseClient get client => Supabase.instance.client;
}
