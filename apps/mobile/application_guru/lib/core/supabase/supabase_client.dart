import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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
        final token = await const FlutterSecureStorage()
          .read(key: StorageKeys.teacherJwt);
        return token; // null → fallback ke anon key
      },
    );
  }

  /// Akses Supabase client di mana saja.
  static SupabaseClient get client => Supabase.instance.client;
}
