import 'package:flutter/material.dart';

// Placeholder imports - akan diisi saat fitur dibangun per tahap.
// Gunakan stub widget sementara agar router bisa dikompilasi tanpa error.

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
        return MaterialPageRoute(
          builder: (_) => const _PlaceholderPage(title: 'Login'),
        );
      case home:
        return MaterialPageRoute(
          builder: (_) => const _PlaceholderPage(title: 'Home Shell'),
        );
      case sesiUjian:
        return MaterialPageRoute(
          builder: (_) => const _PlaceholderPage(title: 'Sesi Ujian'),
        );
      case intervensiDetail:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        final id = args['id'] as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => _PlaceholderPage(title: 'Detail Intervensi $id'),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const _PlaceholderPage(title: '404'),
        );
    }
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
