import 'package:flutter/material.dart';
import '../../features/auth/login_page.dart';
import '../../features/shell/main_shell.dart';

/// Router utama aplikasi Guru Pemantik.
/// Named routes terdaftar di sini; MaterialPageRoute dibuat di generateRoute.
class AppRouter {
  // ── Route Names ────────────────────────────────────────────────────────
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';

  // Sub-routes (akan aktif setelah tiap tahap selesai)
  static const String beranda = '/beranda';
  static const String kelas = '/kelas';
  static const String siswa = '/siswa';
  static const String siswaRiwayat = '/siswa/riwayat';
  static const String intervensi = '/intervensi';
  static const String intervensiDetail = '/intervensi/detail';

  static const String sesiUjian = '/sesi-ujian';
  static const String sesiPersiapan = '/sesi-ujian/persiapan';
  static const String sesiSetupHotspot = '/sesi-ujian/setup-hotspot';
  static const String sesiMonitoring = '/sesi-ujian/monitoring';
  static const String sesiRiwayat = '/sesi-ujian/riwayat';

  // ── Route Generator ────────────────────────────────────────────────────
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _fadeRoute(const LoginPage());

      case home:
        return _fadeRoute(const MainShell());

      case intervensiDetail:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        final id = args['id'] as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => _PlaceholderPage(title: 'Detail Intervensi $id'),
        );

      default:
        return _fadeRoute(const LoginPage());
    }
  }

  /// Route dengan transisi fade — lebih halus dari slide default.
  static PageRouteBuilder<void> _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, anim, secondaryAnim, child) {
        return FadeTransition(opacity: anim, child: child);
      },
      transitionDuration: const Duration(milliseconds: 250),
    );
  }
}

/// Placeholder page — akan diganti widget nyata di tahap berikutnya.
class _PlaceholderPage extends StatelessWidget {
  final String title;
  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title\n(Dalam Pengembangan)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
