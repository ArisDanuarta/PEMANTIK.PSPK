import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/theme/app_theme.dart';
import 'core/supabase/supabase_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/secure_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await SupabaseConfig.initialize();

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
    String? token;
    try {
      token = await secureStorage
          .read(key: StorageKeys.teacherJwt)
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Error reading secure storage: $e');
      try {
        await secureStorage.deleteAll().timeout(const Duration(seconds: 1));
      } catch (_) {}
      token = null;
    }

    if (!mounted) return;

    if (token != null) {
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
