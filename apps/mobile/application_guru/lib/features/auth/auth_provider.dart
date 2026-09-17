import 'dart:async';
import 'dart:convert';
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

  AuthState copyWith({bool? isLoading, String? error, bool? isAuthenticated}) {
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
  /// Mengecek storage DAN apakah Supabase Auth session sudah aktif.
  Future<bool> checkInitialAuth() async {
    try {
      // Cek storage: apakah ada sesi tersimpan?
      final sessionStr = await readSecure(
        StorageKeys.teacherSession,
      ).timeout(const Duration(seconds: 3));

      if (!_mounted) return false;

      if (sessionStr == null) return false;

      // Cek apakah Supabase Auth session aktif (di-restore oleh SupabaseConfig.initialize())
      final currentSession = Supabase.instance.client.auth.currentSession;
      if (currentSession != null) {
        log('[Auth] Sesi guru ditemukan dan aktif.');
        // Update token cache dari session yang aktif
        SupabaseConfig.setToken(currentSession.accessToken);
        state = const AuthState(isAuthenticated: true);
        return true;
      }

      // Session ada di storage tapi tidak aktif (mungkin expired dan restore gagal)
      // Data sudah dibersihkan oleh SupabaseConfig.initialize(), redirect ke login
      log('[Auth] Sesi di storage tidak valid/expired. Perlu login ulang.');
      return false;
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
              throw TimeoutException(
                'Koneksi timeout. Pastikan internet stabil.',
              );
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

        // Edge function sudah memvalidasi role + is_active.
        // Ambil data profil dari response (tidak perlu query Supabase ke-2).
        final teacherData = data['teacher'] as Map<String, dynamic>?;

        if (teacherData == null) {
          state = const AuthState(
            error: 'Respons server tidak mengandung data profil guru.',
          );
          return;
        }

        // Pulihkan sesi ke Supabase Auth agar auth.uid() berfungsi di semua RLS
        // PENTING: harus dilakukan SEBELUM menyimpan ke storage
        if (sessionData['refresh_token'] != null) {
          final restored = await Supabase.instance.client.auth.setSession(
            sessionData['refresh_token'],
          );
          if (restored.session != null) {
            // Gunakan token dari session yang di-restore (mungkin sudah di-refresh)
            SupabaseConfig.setToken(restored.session!.accessToken);
            log('[Auth] Supabase Auth session berhasil diaktifkan.');
          } else {
            // Fallback: gunakan token dari response edge function
            SupabaseConfig.setToken(sessionData['access_token']);
          }
        } else {
          SupabaseConfig.setToken(sessionData['access_token']);
        }

        // Simpan profil + token ke SecureStorage HANYA DENGAN 1 WRITE (JSON)
        // Ini menghindari 4 kali sequential writes yang menyebabkan ANR (Signal 3)
        // dan dibungkus lock agar thread-safe
        final teacherMap = Map<String, dynamic>.from(teacherData);
        teacherMap['email'] = username;

        final combined = jsonEncode({
          'access_token': sessionData['access_token'],
          'refresh_token': sessionData['refresh_token'],
          'expires_at':
              DateTime.now().millisecondsSinceEpoch +
              ((sessionData['expires_in'] ?? 3600) as num).toInt() * 1000,
          'teacher': teacherMap,
        });

        await writeSecure(StorageKeys.teacherSession, combined);

        log('[Auth] Login guru berhasil: ${teacherData['full_name']}');

        if (!_mounted) return;
        state = const AuthState(isAuthenticated: true);
      } else {
        final errorMsg =
            response.data?['error'] ??
            'Login gagal. Periksa username dan password Anda.';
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

      String errorMsg =
          'Terjadi kesalahan jaringan. Pastikan perangkat terhubung internet.';

      if (e is FunctionsHttpException) {
        if (e.status == 404) {
          errorMsg =
              'Sistem sedang dalam pemeliharaan (Fungsi belum tersedia). Hubungi administrator.';
        } else {
          errorMsg =
              'Terjadi kesalahan server (Kode: ${e.status}). Silakan coba lagi.';
        }
      } else if (e.toString().contains('FunctionException') ||
          e.toString().toLowerCase().contains('error')) {
        try {
          final errorStr = e.toString().toLowerCase();
          if (errorStr.contains('tidak ditemukan') ||
              errorStr.contains('tidak terdaftar')) {
            errorMsg = 'Username tidak terdaftar atau akun dinonaktifkan.';
          } else if (errorStr.contains('password salah') ||
              errorStr.contains('invalid login credentials')) {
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
      // clearToken() menghapus dari memori DAN dari secureStorage sekaligus
      await SupabaseConfig.clearToken();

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

  /// Mendapatkan data guru saat ini dari SecureStorage
  static Future<Map<String, dynamic>?> getTeacherSession() async {
    try {
      final sessionStr = await readSecure(StorageKeys.teacherSession);
      if (sessionStr != null) {
        final sessionData = jsonDecode(sessionStr) as Map<String, dynamic>;
        return sessionData['teacher'] as Map<String, dynamic>?;
      }
    } catch (e) {
      log('[Auth] ERROR getTeacherSession: $e');
    }
    return null;
  }
}
