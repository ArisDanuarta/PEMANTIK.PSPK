import 'dart:async';
import 'dart:developer';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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

  /// Login guru menggunakan email + password via Supabase Auth.
  Future<void> login(String email, String password) async {
    if (!_mounted) return;
    state = const AuthState(isLoading: true);

    try {
      final response = await SupabaseConfig.client.auth
          .signInWithPassword(email: email, password: password)
          .timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          throw TimeoutException('Koneksi timeout. Pastikan internet stabil.');
        },
      );

      if (!_mounted) return;

      final session = response.session;
      final user = response.user;

      if (session == null || user == null) {
        state = const AuthState(
          error: 'Login gagal. Periksa email dan password Anda.',
        );
        return;
      }

      // Verifikasi bahwa user memiliki role teacher
      final userData = await SupabaseConfig.client
          .from('users')
          .select('id, full_name, school_id, role')
          .eq('id', user.id)
          .maybeSingle();

      if (!_mounted) return;

      if (userData == null) {
        await SupabaseConfig.client.auth.signOut();
        state = const AuthState(
          error: 'Akun tidak ditemukan di sistem Pemantik.',
        );
        return;
      }

      final role = userData['role'] as String?;
      if (role != 'teacher') {
        await SupabaseConfig.client.auth.signOut();
        state = AuthState(
          error: 'Akun ini bukan akun guru. Role: ${role ?? "tidak diketahui"}',
        );
        return;
      }

      // Simpan data ke SecureStorage
      await secureStorage.write(
        key: StorageKeys.teacherJwt,
        value: session.accessToken,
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
      await secureStorage.write(
        key: StorageKeys.teacherEmail,
        value: email,
      );

      log('[Auth] Login guru berhasil: ${userData['full_name']}');

      if (!_mounted) return;
      state = const AuthState(isAuthenticated: true);
    } on TimeoutException catch (e) {
      if (!_mounted) return;
      log('[Auth] TIMEOUT LOGIN: $e');
      state = const AuthState(
        error: 'Koneksi timeout. Pastikan internet stabil lalu coba lagi.',
      );
    } catch (e) {
      if (!_mounted) return;
      log('[Auth] ERROR LOGIN: $e');

      String errorMsg =
          'Terjadi kesalahan. Pastikan perangkat terhubung internet.';

      final msg = e.toString().toLowerCase();
      if (msg.contains('invalid login credentials') ||
          msg.contains('invalid_credentials')) {
        errorMsg = 'Email atau password salah.';
      } else if (msg.contains('email not confirmed')) {
        errorMsg = 'Email belum dikonfirmasi. Periksa inbox email Anda.';
      } else if (msg.contains('network') || msg.contains('socket')) {
        errorMsg = 'Tidak ada koneksi internet.';
      }

      state = AuthState(error: errorMsg);
    }
  }

  /// Logout: hapus semua data sesi + clear database lokal.
  Future<void> logout() async {
    try {
      await SupabaseConfig.client.auth.signOut();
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
