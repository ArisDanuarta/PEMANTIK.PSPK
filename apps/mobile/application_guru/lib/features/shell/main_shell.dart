import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import 'tab_indicator.dart';
import 'server_status_provider.dart';

import '../dashboard/dashboard_page.dart';
import '../kelas/kelas_page.dart';
import '../siswa/siswa_page.dart';
import '../intervensi/intervensi_page.dart';
import '../sesi/sesi_page.dart';

/// Shell navigasi utama aplikasi guru — 5 tab sesuai Blueprint.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  /// Instans halaman dibuat SEKALI di initState — tidak di build().
  /// Memanggil constructor di dalam build() menyebabkan widget baru dibuat
  /// setiap rebuild, memicu infinite loop provider → rebuild → provider.
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = const [
      DashboardPage(),
      KelasPage(),
      SesiPage(),
      SiswaPage(),
      IntervensiPage(),
    ];
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final serverStatus = ref.watch(serverStatusProvider);
    final isServerAktif = serverStatus.isActive;

    return Scaffold(
      // IndexedStack: hanya halaman aktif yang dirender,
      // halaman lain tetap 'hidup' (state terjaga) tapi tidak dirender.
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
          onDestinationSelected: _onTabSelected,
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
