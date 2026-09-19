import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/offline/offline_server_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'offline_levels_page.dart';
import 'server_connect_page.dart';

/// Halaman Dashboard Siswa saat Mode Ujian Offline.
///
/// Menampilkan:
/// 1. Profil siswa & status koneksi ke server guru lokal.
/// 2. Pilihan paket asesmen (Literasi Membaca, Numerasi, dll).
/// 3. Status progres level siswa (Level 0..N) yang telah diselesaikan.
class OfflineDashboardPage extends StatefulWidget {
  final String serverUrl;
  final String siswaId;
  final String namaLengkap;
  final String sesiId;
  final String faseUjian;
  final String? schoolId;
  final DateTime? validUntil;

  const OfflineDashboardPage({
    super.key,
    required this.serverUrl,
    required this.siswaId,
    required this.namaLengkap,
    required this.sesiId,
    required this.faseUjian,
    this.schoolId,
    this.validUntil,
  });

  @override
  State<OfflineDashboardPage> createState() => _OfflineDashboardPageState();
}

class _OfflineDashboardPageState extends State<OfflineDashboardPage> {
  late final OfflineApiClient _client;
  List<OfflinePackage> _packages = [];
  OfflineStudentProgress? _progress;
  bool _isLoading = true;
  String? _error;

  Timer? _timer;
  String _sisaWaktuText = '';

  @override
  void initState() {
    super.initState();
    _client = OfflineApiClient(serverUrl: widget.serverUrl);
    _initCountdown();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initCountdown() {
    if (widget.validUntil == null) return;
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    if (widget.validUntil == null) return;
    final diff = widget.validUntil!.difference(DateTime.now());
    if (diff.isNegative) {
      _timer?.cancel();
      if (mounted) {
        setState(() => _sisaWaktuText = 'Selesai');
      }
    } else {
      final hours = diff.inHours.toString().padLeft(2, '0');
      final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
      final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');
      if (mounted) {
        setState(() {
          _sisaWaktuText = '$hours:$minutes:$seconds';
        });
      }
    }
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final pkgs = await _client.getPackages();
      OfflineStudentProgress? prog;
      try {
        prog = await _client.getStudentProgress(widget.siswaId);
      } catch (_) {}

      if (mounted) {
        setState(() {
          _packages = pkgs;
          _progress = prog;
          _isLoading = false;
        });
      }
    } on OfflineApiException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Gagal memuat data asesmen: $e';
        });
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: AppColors.merahMarun),
            SizedBox(width: 8),
            Text('Keluar Akun Ujian?'),
          ],
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari sesi ujian di HP ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.merahMarun,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await OfflineServerConfig.clearLoginData();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ServerConnectPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Dashboard Asesmen Offline'),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan',
            onPressed: _isLoading ? null : _loadDashboardData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.birNavy,
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Hero Card Profil Siswa
              _buildStudentHeader(),
              const SizedBox(height: 20),

              // 2. Banner Status Server & Waktu
              _buildStatusInfoBar(),
              const SizedBox(height: 24),

              // 3. Konten Utama: Daftar Paket Asesmen
              Text(
                'Pilih Paket Soal',
                style: AppTextStyles.heading2.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 6),
              Text(
                'Kerjakan secara berurutan mulai dari Level 0.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(48.0),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppColors.birNavy),
                        SizedBox(height: 16),
                        Text('Memuat paket asesmen...'),
                      ],
                    ),
                  ),
                )
              else if (_error != null)
                _buildErrorState()
              else if (_packages.isEmpty)
                _buildEmptyState()
              else
                ..._packages.map(_buildPackageCard),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.birNavy, Color(0xFF1B4977)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.birNavy.withAlpha(50),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.kuningEmas,
            child: const Icon(Icons.school, size: 32, color: AppColors.birNavyGelap),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo,',
                  style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withAlpha(200)),
                ),
                Text(
                  widget.namaLengkap,
                  style: AppTextStyles.heading2.copyWith(color: Colors.white, fontSize: 18),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(40),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Sesi: ${widget.faseUjian}',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusInfoBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.sukses,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Terhubung ke Guru',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.birNavy),
              ),
            ],
          ),
          if (_sisaWaktuText.isNotEmpty)
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 16, color: AppColors.kuningEmas),
                const SizedBox(width: 6),
                Text(
                  _sisaWaktuText,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.birNavy),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPackageCard(OfflinePackage pkg) {
    // Hitung level yang selesai
    final totalLevels = pkg.levels.isNotEmpty ? pkg.levels.length : pkg.totalLevel;
    int completedCount = 0;
    if (_progress != null) {
      for (final lvl in pkg.levels) {
        if (_progress!.isLevelPassed(lvl.id)) {
          completedCount++;
        }
      }
    }

    final double progressRatio = totalLevels > 0 ? (completedCount / totalLevels).clamp(0.0, 1.0) : 0.0;
    final bool isAllCompleted = totalLevels > 0 && completedCount >= totalLevels;

    // Warna & ikon sesuai nama paket
    final isLiterasi = pkg.nama.toLowerCase().contains('literasi');
    final isNumerasi = pkg.nama.toLowerCase().contains('numerasi');
    final IconData pkgIcon = isLiterasi
        ? Icons.menu_book_rounded
        : isNumerasi
            ? Icons.calculate_rounded
            : Icons.assignment_rounded;

    final Color themeColor = isLiterasi
        ? const Color(0xFFDF632F) // jingga PSPK
        : isNumerasi
            ? const Color(0xFF0874AA) // biru teal PSPK
            : AppColors.birNavy;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isAllCompleted ? AppColors.sukses.withAlpha(100) : AppColors.border,
          width: isAllCompleted ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: themeColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(pkgIcon, color: themeColor, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pkg.nama,
                        style: AppTextStyles.heading2.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pkg.subjectArea ?? 'Mata Pelajaran Ujian',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                if (isAllCompleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.sukses.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 14, color: AppColors.sukses),
                        SizedBox(width: 4),
                        Text(
                          'Selesai',
                          style: TextStyle(color: AppColors.sukses, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progres Level',
                  style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  '$completedCount dari $totalLevels Level Lulus',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isAllCompleted ? AppColors.sukses : AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progressRatio,
                minHeight: 8,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isAllCompleted ? AppColors.sukses : themeColor,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tombol Navigasi ke Level Soal
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OfflineLevelsPage(
                        serverUrl: widget.serverUrl,
                        siswaId: widget.siswaId,
                        namaLengkap: widget.namaLengkap,
                        sesiId: widget.sesiId,
                        faseUjian: widget.faseUjian,
                        schoolId: widget.schoolId,
                        validUntil: widget.validUntil,
                        package: pkg,
                        progress: _progress,
                      ),
                    ),
                  );
                  // Refresh progres setelah kembali dari pengerjaan level
                  _loadDashboardData();
                },
                icon: const Icon(Icons.play_circle_outline, size: 20),
                label: Text(
                  completedCount == 0
                      ? 'Mulai Level 0'
                      : isAllCompleted
                          ? 'Lihat & Ulangi Level'
                          : 'Lanjutkan Level $completedCount',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isAllCompleted ? AppColors.birNavy : AppColors.kuningEmas,
                  foregroundColor: isAllCompleted ? Colors.white : AppColors.birNavyGelap,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.merahMarun),
            const SizedBox(height: 12),
            Text(
              _error ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.merahMarun),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDashboardData,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.birNavy),
              child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: AppColors.textMuted.withAlpha(120)),
            const SizedBox(height: 12),
            const Text(
              'Belum ada paket asesmen di server guru.',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
