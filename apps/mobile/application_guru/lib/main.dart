import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'core/supabase/supabase_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/secure_storage.dart';
import 'core/database/app_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await SupabaseConfig.initialize();

  // ✅ FIX UTAMA: Setup SQLite temp directory untuk Android.
  //
  // Tanpa sqlite3.tempDirectory, SQLite menggunakan /tmp sebagai temp directory
  // yang TIDAK bisa diakses oleh Android app. Query yang butuh temp space
  // (JOIN query, ORDER BY pada dataset besar, subquery, dll) akan
  // CRASH dengan native exception (Signal 3 / SIGQUIT).
  //
  // Ini adalah root cause sebenarnya dari semua crash yang terjadi di sesi ujian
  // — khususnya _buildLiveMonitor yang menjalankan LEFT JOIN query.
  final tempDir = await getTemporaryDirectory();
  sqlite3.tempDirectory = tempDir.path;

  // ⚠️ Resolve path SQLite di main isolate sebelum runApp().
  // getApplicationDocumentsDirectory() menggunakan MethodChannel yang hanya
  // tersedia di main isolate.
  await initDatabasePath();

  // Global error handler
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('Flutter Error: ${details.exception}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Async Error: $error\n$stack');
    return true;
  };

  runApp(const ProviderScope(child: GuruApp()));
}

class GuruApp extends ConsumerStatefulWidget {
  const GuruApp({super.key});

  @override
  ConsumerState<GuruApp> createState() => _GuruAppState();
}

class _GuruAppState extends ConsumerState<GuruApp> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  List<ConnectivityResult> _lastStatus = [ConnectivityResult.none];
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((result) {
      final wasOffline = _lastStatus.every((r) => r == ConnectivityResult.none);
      final isNowOnline = result.any((r) => r != ConnectivityResult.none);

      if (wasOffline && isNowOnline && _isAuthenticated) {
        // Tahap berikutnya: trigger auto-sync intervensi pending & submission
        debugPrint('[Connectivity] Kembali online — siap sync data pending.');
      }
      _lastStatus = result;
    });
  }

  void _setAuthenticated(bool value) {
    _isAuthenticated = value;
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pemantik Guru',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        // Batasi max width agar tampil baik di tablet
        return Container(
          color: const Color(0xFFF1F3F5),
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ClipRect(
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: _AppEntry(onAuthResolved: _setAuthenticated),
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}

/// Entry point: cek auth token → routing ke halaman yang tepat.
class _AppEntry extends ConsumerStatefulWidget {
  final void Function(bool isAuthenticated) onAuthResolved;

  const _AppEntry({required this.onAuthResolved});

  @override
  ConsumerState<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends ConsumerState<_AppEntry> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    String? sessionStr;
    try {
      sessionStr = await readSecure(StorageKeys.teacherSession)
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Error reading secure storage: $e');
      sessionStr = null;
    }

    // Jika belum ada di secure storage, cek apakah Supabase Auth memiliki sesi aktif
    if (sessionStr == null) {
      try {
        final supaSession = Supabase.instance.client.auth.currentSession;
        if (supaSession != null) {
          final userMeta = supaSession.user.userMetadata ?? {};
          final teacherMap = {
            'id': supaSession.user.id,
            'full_name': userMeta['full_name'] ?? supaSession.user.email ?? '',
            'email': supaSession.user.email ?? '',
            'role': userMeta['role'] ?? 'teacher',
          };
          final combined = jsonEncode({
            'access_token': supaSession.accessToken,
            'refresh_token': supaSession.refreshToken,
            'expires_at': DateTime.now().millisecondsSinceEpoch + 3600 * 1000,
            'teacher': teacherMap,
          });
          await writeSecure(StorageKeys.teacherSession, combined);
          SupabaseConfig.setToken(supaSession.accessToken);
          sessionStr = combined;
        }
      } catch (e) {
        debugPrint('Error restoring Supabase session: $e');
      }
    }

    if (!mounted) return;

    if (sessionStr != null) {
      widget.onAuthResolved(true);
      Navigator.of(context).pushReplacementNamed(AppRouter.home);
    } else {
      widget.onAuthResolved(false);
      Navigator.of(context).pushReplacementNamed(AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading spinner saat cek token
    return const Scaffold(
      backgroundColor: Color(0xFFF9FAFB),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Color(0xFF102E50),
              strokeWidth: 3,
            ),
            SizedBox(height: 16),
            Text(
              'Memuat...',
              style: TextStyle(
                fontFamily: 'Rubik',
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
