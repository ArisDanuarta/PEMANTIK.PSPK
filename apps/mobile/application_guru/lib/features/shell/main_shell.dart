import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import 'tab_indicator.dart';
import 'server_status_provider.dart';

// Halaman nyata
import '../dashboard/dashboard_page.dart';

// Placeholder pages sementara (akan diganti di Tahap 4, 5, 6)
class _KelasPage extends StatelessWidget {
  const _KelasPage();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Kelas\n(Akan dibangun di Tahap 4)')),
      );
}

class _SesiUjianPage extends StatelessWidget {
  const _SesiUjianPage();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Sesi Ujian\n(Akan dibangun di Tahap 6)')),
      );
}

class _SiswaPage extends StatelessWidget {
  const _SiswaPage();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Siswa\n(Akan dibangun di Tahap 4)')),
      );
}

class _IntervensiPage extends StatelessWidget {
  const _IntervensiPage();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Intervensi\n(Akan dibangun di Tahap 5)')),
      );
}

/// Shell navigasi utama aplikasi guru — 5 tab sesuai Blueprint.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  static const _pages = [
    DashboardPage(),
    _KelasPage(),
    _SesiUjianPage(),
    _SiswaPage(),
    _IntervensiPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final serverStatus = ref.watch(serverStatusProvider);
    final isServerAktif = serverStatus.isActive;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.birNavyMuda,
          height: 72,
          destinations: [
            // ── 0. Beranda ────────────────────────────────────────────
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Beranda',
            ),

            // ── 1. Kelas ─────────────────────────────────────────────
            const NavigationDestination(
              icon: Icon(Icons.class_outlined),
              selectedIcon: Icon(Icons.class_),
              label: 'Kelas',
            ),

            // ── 2. Sesi Ujian (dot berdenyut saat server aktif) ───────
            NavigationDestination(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.wifi_tethering_outlined),
                  if (isServerAktif) const PulsingServerDot(),
                ],
              ),
              selectedIcon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.wifi_tethering),
                  if (isServerAktif) const PulsingServerDot(),
                ],
              ),
              label: 'Sesi Ujian',
            ),

            // ── 3. Siswa ─────────────────────────────────────────────
            const NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Siswa',
            ),

            // ── 4. Intervensi ─────────────────────────────────────────
            const NavigationDestination(
              icon: Icon(Icons.edit_note_outlined),
              selectedIcon: Icon(Icons.edit_note),
              label: 'Intervensi',
            ),
          ],
        ),
      ),
    );
  }
}
