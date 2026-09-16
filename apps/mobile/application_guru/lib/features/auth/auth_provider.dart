import 'dart:async';
import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/storage/secure_storage.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../../core/database/app_database.dart';

part 'auth_provider.g.dart';

/// Model state autentikasi guru.
class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

/// Provider autentikasi guru — Riverpod Notifier + keepAlive.
@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  bool _mounted = true;

  @override
  AuthState build() {
    _mounted = true;
    ref.onDispose(() => _mounted = false);
    return const AuthState();
  }

  /// Cek auth awal — dipanggil dari _AppEntry di main.dart.
  Future<bool> checkInitialAuth() async {
    try {
      final token = await secureStorage
          .read(key: StorageKeys.teacherJwt)
          .timeout(const Duration(seconds: 3));

      if (!_mounted) return false;

      if (token != null) {
        log('[Auth] Sesi guru ditemukan.');
        state = const AuthState(isAuthenticated: true);
        return true;
      }
    } catch (e) {
      log('[Auth] ERROR checkInitialAuth: $e');
    }
    return false;
  }

  /// Login guru menggunakan username + password via Supabase Edge Function.
  Future<void> login(String username, String password) async {
    if (!_mounted) return;
    state = const AuthState(isLoading: true);

    try {
      final response = await SupabaseConfig.client.functions
          .invoke(
            'authenticate-teacher',
            body: {'username': username, 'password': password},
          )
          .timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          throw TimeoutException('Koneksi timeout. Pastikan internet stabil.');
        },
      );

      if (!_mounted) return;

      if (response.status == 200) {
        final data = response.data;
        final sessionData = data['session'];

        if (sessionData == null || sessionData['access_token'] == null) {
          state = const AuthState(
            error: 'Respons server tidak valid. Hubungi administrator.',
          );
          return;
        }

        final userId = sessionData['user']?['id'];
        
        if (userId == null) {
          state = const AuthState(
            error: 'Gagal mendapatkan data user dari sesi.',
          );
          return;
        }

        // Karena Supabase diinisialisasi dengan accessToken callback,
        // kita tidak boleh menggunakan supabase.auth.setSession() secara manual.
        // Cukup simpan token ke secureStorage, dan client otomatis menggunakannya.
        await secureStorage.write(
          key: StorageKeys.teacherJwt,
          value: sessionData['access_token'],
        );

        // Verifikasi bahwa user memiliki role teacher
        final userData = await SupabaseConfig.client
            .from('users')
            .select('id, full_name, school_id, role')
            .eq('id', userId)
            .maybeSingle();

        if (!_mounted) return;

        if (userData == null || userData['role'] != 'teacher') {
          await secureStorage.deleteAll();
          state = AuthState(
            error: 'Akun ini bukan akun guru. Role: ${userData?['role'] ?? "tidak diketahui"}',
          );
          return;
        }

        // Simpan data ke SecureStorage
        await secureStorage.write(
          key: StorageKeys.teacherJwt,
          value: sessionData['access_token'],
        );
        await secureStorage.write(
          key: StorageKeys.teacherId,
          value: userData['id'] as String,
        );
        await secureStorage.write(
          key: StorageKeys.schoolId,
          value: userData['school_id'] as String? ?? '',
        );
        await secureStorage.write(
          key: StorageKeys.teacherName,
          value: userData['full_name'] as String? ?? '',
        );
        // Save username instead of email
        await secureStorage.write(
          key: StorageKeys.teacherEmail, // We still use this key for simplicity, but it stores username
          value: username,
        );

        log('[Auth] Login guru berhasil: ${userData['full_name']}');

        if (!_mounted) return;
        state = const AuthState(isAuthenticated: true);

      } else {
        final errorMsg = response.data?['error'] ?? 'Login gagal. Periksa username dan password Anda.';
        if (!_mounted) return;
        state = AuthState(error: errorMsg);
      }

    } on TimeoutException catch (e) {
      if (!_mounted) return;
      log('[Auth] TIMEOUT LOGIN: $e');
      state = const AuthState(
        error: 'Koneksi timeout. Pastikan internet stabil lalu coba lagi.',
      );
    } catch (e) {
      if (!_mounted) return;
      log('[Auth] ERROR LOGIN: $e');

      String errorMsg = 'Terjadi kesalahan jaringan. Pastikan perangkat terhubung internet.';

      if (e is FunctionsHttpException) {
        if (e.status == 404) {
          errorMsg = 'Sistem sedang dalam pemeliharaan (Fungsi belum tersedia). Hubungi administrator.';
        } else {
          errorMsg = 'Terjadi kesalahan server (Kode: ${e.status}). Silakan coba lagi.';
        }
      } else if (e.toString().contains('FunctionException') || e.toString().toLowerCase().contains('error')) {
        try {
          final errorStr = e.toString().toLowerCase();
          if (errorStr.contains('tidak ditemukan') || errorStr.contains('tidak terdaftar')) {
            errorMsg = 'Username tidak terdaftar atau akun dinonaktifkan.';
          } else if (errorStr.contains('password salah') || errorStr.contains('invalid login credentials')) {
            errorMsg = 'Password salah. Silakan coba lagi.';
          } else {
            errorMsg = 'Login ditolak oleh server. Periksa kembali data Anda.';
          }
        } catch (_) {}
      }

      state = AuthState(error: errorMsg);
    }
  }

  /// Logout: hapus semua data sesi + clear database lokal.
  Future<void> logout() async {
    try {
      await secureStorage.deleteAll();

      final db = ref.read(databaseProvider);
      await db.clearAllData();

      log('[Auth] Logout berhasil. Semua data dihapus.');
    } catch (e) {
      log('[Auth] ERROR LOGOUT: $e');
    } finally {
      if (_mounted) {
        state = const AuthState(isAuthenticated: false);
      }
    }
  }
}
