import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../storage/secure_storage.dart';

/// Konfigurasi Supabase untuk aplikasi Guru.
/// Pola: accessToken callback → token dibaca segar dari SecureStorage
/// setiap request → tidak perlu re-init setelah login.
class SupabaseConfig {
  static final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  static final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  /// Inisialisasi Supabase. Dipanggil sekali di main().
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
      accessToken: () async {
        try {
          final token = await secureStorage
              .read(key: StorageKeys.teacherJwt)
              .timeout(const Duration(seconds: 3));
          return token; // null → fallback ke anon key
        } catch (e) {
          debugPrint('[Supabase] Error reading token: $e');
          return null;
        }
      },
    );
  }

  /// Akses Supabase client di mana saja.
  static SupabaseClient get client => Supabase.instance.client;
}
