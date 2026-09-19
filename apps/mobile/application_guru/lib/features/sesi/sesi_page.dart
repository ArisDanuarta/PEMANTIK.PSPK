import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:drift/drift.dart' as drift;

import '../../core/server/server_provider.dart';
import '../shell/server_status_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/section_header.dart';
import '../../core/database/app_database.dart';
import 'services/fase_monitor_service.dart';
import 'services/offline_sync_service.dart';

import 'aktif_sesi_provider.dart';
import 'sesi_stats_provider.dart';

enum FaseStatus { aktif, selesai, belumDimulai }

extension FaseStatusString on String? {
  FaseStatus toFaseStatus() {
    if (this == 'aktif') return FaseStatus.aktif;
    if (this == 'selesai') return FaseStatus.selesai;
    return FaseStatus.belumDimulai;
  }
}

class SesiPage extends ConsumerStatefulWidget {
  const SesiPage({super.key});

  @override
  ConsumerState<SesiPage> createState() => _SesiPageState();
}

class _SesiPageState extends ConsumerState<SesiPage> {
  bool _isLoading = false;
  bool _isSyncing = false;

  Future<void> _handleSyncCloud() async {
    final syncService = ref.read(offlineSyncServiceProvider);
    final unsyncedCount = await syncService.getUnsyncedCount();

    if (!mounted) return;

    if (unsyncedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua hasil asesmen offline sudah tersinkron ke cloud.'),
          backgroundColor: AppColors.sukses,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.cloud_upload_outlined, color: AppColors.birNavy),
            SizedBox(width: 8),
            Text('Sinkronkan ke Cloud'),
          ],
        ),
        content: Text(
          'Ditemukan $unsyncedCount sesi asesmen offline yang belum disinkronkan ke Supabase.\n\nPastikan perangkat Anda terhubung ke internet sebelum melanjutkan.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.birNavy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Mulai Sinkron'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSyncing = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            SizedBox(width: 12),
            Text('Sedang menyinkronkan data ke Supabase...'),
          ],
        ),
        duration: Duration(seconds: 30),
      ),
    );

    try {
      final res = await syncService.syncAllToCloud();
      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      if (res.success) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.sukses),
                SizedBox(width: 8),
                Text('Sinkronisasi Berhasil'),
              ],
            ),
            content: Text(
              'Berhasil menyinkronkan ${res.syncedSessions} sesi asesmen dan ${res.syncedAnswers} butir jawaban ke Supabase Cloud!',
              style: AppTextStyles.bodyMedium,
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.sukses, foregroundColor: Colors.white),
                child: const Text('Selesai'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal sinkron: ${res.errorMessage ?? "Koneksi terputus"}'),
            backgroundColor: AppColors.merahMarun,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: AppColors.merahMarun,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _toggleServer(bool isActive) async {
    setState(() => _isLoading = true);
    try {
      final server = ref.read(localServerProvider);
      
      if (isActive) {
        await server.stop();
        ref.read(serverStatusProvider.notifier).setStopped();
        ref.read(faseMonitorServiceProvider).stopMonitoring();
        ref.invalidate(serverIpProvider);
      } else {
        await server.start();
        ref.read(serverStatusProvider.notifier).setActive();
        ref.read(faseMonitorServiceProvider).startMonitoring();
        ref.invalidate(serverIpProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error Server: $e'), backgroundColor: AppColors.merahMarun),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _tutupSesi(SesiTableData sesi) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tutup Sesi Ujian?'),
        content: const Text(
          'Apakah Anda yakin ingin menutup sesi ini? Siswa tidak akan bisa lagi mengumpulkan jawaban dan server akan dimatikan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.merahMarun,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tutup Sesi'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && mounted) {
      final server = ref.read(localServerProvider);
      if (server.isRunning) {
        await server.stop();
        ref.read(serverStatusProvider.notifier).setStopped();
        ref.read(faseMonitorServiceProvider).stopMonitoring();
      }
      await ref.read(databaseProvider).tutupSesi(sesi.id);
      await ref.read(aktifSesiProvider.notifier).refresh();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sesi berhasil ditutup secara manual.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final serverStatus = ref.watch(serverStatusProvider);
    final isServerAktif = serverStatus.isActive;
    
    final serverIpAsync = isServerAktif
        ? ref.watch(serverIpProvider)
        : const AsyncValue<String?>.data(null);
        
    final aktifSesiAsync = ref.watch(aktifSesiProvider);

    ref.listen<MonitorNotification?>(monitorNotificationProvider, (prev, next) {
      if (next != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.message, style: const TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: next.backgroundColor,
              duration: const Duration(seconds: 8),
              behavior: SnackBarBehavior.floating,
            ),
          );
        ref.read(monitorNotificationProvider.notifier).clear();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Sesi Ujian Offline', style: AppTextStyles.heading2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: _isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.cloud_sync_outlined),
            tooltip: 'Sinkronkan Hasil ke Cloud',
            onPressed: _isSyncing ? null : _handleSyncCloud,
          ),
          if (isServerAktif)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.sukses,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.wifi, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'ONLINE',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: aktifSesiAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.merahMarun))),
        data: (sesi) {
          if (sesi == null) {
            return _buildEmptyState();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Hero Header Sesi & Countdown
                _buildHeroHeader(sesi, isServerAktif),
                const SizedBox(height: 20),
                
                // 2. Pusat Kontrol Server (Tombol Nyalakan/Matikan Server Jelas & Menonjol)
                _buildServerControlCard(isServerAktif, serverIpAsync),
                const SizedBox(height: 24),

                // 3. Detail Asesmen (Kategori, Total Level, Total Soal, Rincian Level)
                _buildAsesmenDetailCard(sesi),
                const SizedBox(height: 28),
                
                // 4. Live Monitor
                SectionHeader(
                  title: 'Live Monitor Pengumpulan',
                  trailing: isServerAktif
                      ? const SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.sukses),
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                Text('Pantau siswa yang mengumpulkan jawaban secara langsung.', style: AppTextStyles.bodySmall),
                const SizedBox(height: 14),
                
                if (isServerAktif) _buildLiveMonitor(sesi) else _buildServerOffMessage(),
                
                const SizedBox(height: 28),

                // 5. Card Sinkronisasi Cloud Supabase
                _buildCloudSyncCard(),

                const SizedBox(height: 36),
                
                // 6. Tombol tutup sesi manual
                _buildDangerZone(sesi),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 80, color: AppColors.textMuted.withAlpha(100)),
            const SizedBox(height: 24),
            Text(
              'Tidak ada sesi aktif',
              style: AppTextStyles.heading3.copyWith(color: AppColors.birNavy),
            ),
            const SizedBox(height: 8),
            const Text(
              'Silakan unduh data offline dari menu Kelas terlebih dahulu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _isSyncing ? null : _handleSyncCloud,
              icon: _isSyncing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.birNavy),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(_isSyncing ? 'Menyinkronkan...' : 'Sinkronkan Data Offline ke Cloud'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.birNavy,
                side: const BorderSide(color: AppColors.birNavy),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 1. Hero Card: Status Sesi & Countdown
  Widget _buildHeroHeader(SesiTableData sesi, bool isServerAktif) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.birNavy, Color(0xFF163E6C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.birNavy.withAlpha(40),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isServerAktif ? AppColors.sukses : AppColors.kuningEmas,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7, height: 7,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isServerAktif ? 'SERVER ONLINE' : 'SESI SIAP',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.school_outlined, color: Colors.white70, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      sesi.kelasNama,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            sesi.faseUjian,
            style: GoogleFonts.lora(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Consumer(
            builder: (context, ref, _) {
              final statsAsync = ref.watch(sesiStatsProvider(sesi.id));
              return statsAsync.maybeWhen(
                data: (stats) {
                  if (stats.packages.length > 1) {
                    return Text(
                      '${stats.packages.length} Paket: ${stats.packages.map((p) => p.nama).join(" • ")}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    );
                  }
                  return Text(
                    'Paket Asesmen: ${sesi.paketNama}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  );
                },
                orElse: () => Text(
                  'Paket Asesmen: ${sesi.paketNama}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          
          if (sesi.validUntil != null)
            Row(
              children: [
                const Icon(Icons.timer_outlined, color: AppColors.kuningEmas, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: _CountdownTimer(validUntil: sesi.validUntil!),
                ),
              ],
            )
          else
            const Row(
              children: [
                Icon(Icons.all_inclusive, color: Colors.white70, size: 16),
                SizedBox(width: 8),
                Text('Tidak ada batas waktu sesi', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
        ],
      ),
    );
  }

  /// 2. Pusat Kontrol Server: Tombol Nyalakan/Matikan Server Sangat Jelas & Menonjol
  Widget _buildServerControlCard(bool isActive, AsyncValue<String?> serverIpAsync) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? AppColors.sukses : AppColors.border,
          width: isActive ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isActive ? 12 : 6),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Status Server
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.suksesContainer : const Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isActive ? Icons.wifi_tethering : Icons.wifi_tethering_off,
                  color: isActive ? AppColors.sukses : AppColors.textMuted,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isActive ? 'Server Sedang Berjalan' : 'Server Ujian Mati',
                      style: AppTextStyles.heading3.copyWith(
                        color: isActive ? AppColors.sukses : AppColors.birNavy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isActive
                          ? 'Siswa dapat terhubung dan mengerjakan ujian'
                          : 'Nyalakan server agar siswa dapat terhubung',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 16),

          if (isActive) ...[
            // Status Server Online: QR Code + URL Box + Tombol Hentikan Server
            serverIpAsync.when(
              data: (ip) {
                if (ip == null) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      '⚠️ Gagal mendeteksi IP Lokal. Pastikan HP terhubung ke Wi-Fi atau Hotspot.',
                      style: TextStyle(color: AppColors.merahMarun, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                final serverUrl = 'http://$ip:8080';
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          QrImageView(
                            data: serverUrl,
                            version: QrVersions.auto,
                            size: 170.0,
                            backgroundColor: Colors.transparent,
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: serverUrl));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('URL Server berhasil disalin ke clipboard!'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.link, size: 16, color: AppColors.birTeal),
                                  const SizedBox(width: 8),
                                  Text(
                                    serverUrl,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.birNavy),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.copy, size: 15, color: AppColors.textMuted),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Minta siswa scan QR Code ini atau buka URL di atas dari aplikasi mereka.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Tombol Hentikan Server
                    SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : () => _toggleServer(true),
                        icon: const Icon(Icons.stop_circle_outlined),
                        label: Text(_isLoading ? 'Menghentikan Server...' : 'Hentikan Server Ujian'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.merahMarun,
                          side: const BorderSide(color: AppColors.merahMarun, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('Error IP: $e', style: const TextStyle(color: AppColors.merahMarun)),
            ),
          ] else ...[
            // Status Server Mati: Panduan & TOMBOL BESAR NYALAKAN SERVER
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.birNavyMuda,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.birNavy, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pastikan Wi-Fi atau Hotspot HP Guru sudah aktif dan semua siswa terhubung ke jaringan yang sama sebelum memulai server.',
                      style: TextStyle(color: AppColors.birNavy, fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // 🔥 TOMBOL UTAMA NYALAKAN SERVER 🔥
            SizedBox(
              height: 52,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : () => _toggleServer(false),
                icon: _isLoading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.play_circle_fill_rounded, size: 26),
                label: Text(
                  _isLoading ? 'Menghidupkan Server...' : 'Nyalakan Server Sekarang',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sukses,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 3. Kesiapan Sesi Offline: Tampilan sekilas kelas & paket soal yang sudah terdownload
  Widget _buildAsesmenDetailCard(SesiTableData sesi) {
    final statsAsync = ref.watch(sesiStatsProvider(sesi.id));

    return statsAsync.when(
      data: (stats) {
        final downloadedPackages = stats.packages
            .where((p) => p.isDownloaded || p.soalDownloadedCount > 0)
            .toList();
        final totalDownloadedSoal = stats.packages.fold<int>(0, (sum, p) => sum + p.soalDownloadedCount);
        final isSiap = stats.totalSiswa > 0 && downloadedPackages.isNotEmpty;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(6),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Baris Status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSiap ? AppColors.suksesContainer : AppColors.birNavyMuda,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isSiap ? Icons.offline_pin_rounded : Icons.info_outline,
                        color: isSiap ? AppColors.sukses : AppColors.birNavy,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kesiapan Sesi Offline',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.birNavy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isSiap
                                ? 'Data kelas dan paket soal siap untuk ujian'
                                : 'Lengkapi unduhan data sebelum memulai ujian',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSiap ? AppColors.suksesContainer : AppColors.peringatanContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSiap
                              ? AppColors.sukses.withValues(alpha: 0.3)
                              : AppColors.peringatan.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSiap ? Icons.check_circle : Icons.warning_amber_rounded,
                            size: 13,
                            color: isSiap ? AppColors.sukses : AppColors.peringatan,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isSiap ? 'Siap Offline' : 'Belum Lengkap',
                            style: TextStyle(
                              color: isSiap ? AppColors.sukses : AppColors.peringatan,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 14),

                // Ringkasan Cepat Tiga Metrik
                Row(
                  children: [
                    _buildOverviewStat('Kelas Siap', '${stats.kelasSiap.length} Kelas', Icons.class_outlined),
                    const SizedBox(width: 8),
                    _buildOverviewStat('Akun Siswa', '${stats.totalSiswa} Siswa', Icons.people_outline),
                    const SizedBox(width: 8),
                    _buildOverviewStat('Paket Soal', '${downloadedPackages.length} Paket', Icons.quiz_outlined),
                  ],
                ),
                const SizedBox(height: 16),

                // 1. Sekilas Kelas yang Terdownload
                Row(
                  children: [
                    const Icon(Icons.class_, size: 16, color: AppColors.birNavy),
                    const SizedBox(width: 6),
                    const Text(
                      'Kelas Terunduh:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.birNavy,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${stats.kelasSiap.length} Kelas',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (stats.kelasSiap.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: stats.kelasSiap.map((k) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.suksesContainer.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.sukses.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: AppColors.sukses),
                            const SizedBox(width: 6),
                            Text(
                              '${k.namaKelas} (${k.jumlahSiswa} Siswa)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.birNavy,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, size: 16, color: AppColors.peringatan),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Belum ada akun siswa terunduh. Buka tab Kelas untuk mengunduh akun siswa offline.',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // 2. Sekilas Paket Soal yang Terdownload
                Row(
                  children: [
                    const Icon(Icons.quiz, size: 16, color: AppColors.birNavy),
                    const SizedBox(width: 6),
                    const Text(
                      'Paket Soal Terunduh:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.birNavy,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${downloadedPackages.length} Paket ($totalDownloadedSoal Soal)',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (downloadedPackages.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: downloadedPackages.map((p) {
                      final isLiterasi = p.subjectArea.toLowerCase().contains('literasi');
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isLiterasi
                              ? AppColors.birNavyMuda
                              : AppColors.kuningMuda.withAlpha(40),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isLiterasi
                                ? AppColors.birNavy.withValues(alpha: 0.3)
                                : AppColors.kuningEmas.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 14,
                              color: isLiterasi ? AppColors.birNavy : AppColors.secondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${p.nama} (${p.soalDownloadedCount} Soal)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isLiterasi ? AppColors.birNavy : AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, size: 16, color: AppColors.peringatan),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Belum ada paket soal terunduh. Buka tab Asesmen untuk mengunduh paket soal offline.',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 14),
                // Catatan Navigasi Tab
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.birNavyMuda.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lightbulb_outline, size: 15, color: AppColors.birNavy),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Rincian siswa & PIN (standar: 123456) dapat dilihat di tab Kelas. Rincian level & soal di tab Asesmen.',
                          style: TextStyle(fontSize: 11, color: AppColors.birNavy),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (e, _) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.gagalContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Error memuat status kesiapan sesi: $e',
          style: const TextStyle(color: AppColors.merahMarun),
        ),
      ),
    );
  }

  Widget _buildOverviewStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: AppColors.birNavy),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppColors.birNavy,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// 4. Live Monitor
  Widget _buildLiveMonitor(SesiTableData sesi) {
    final db = ref.watch(databaseProvider);
    
    final liveQuery = db.select(db.submissionTable).join([
      drift.leftOuterJoin(
        db.siswaOfflineTable,
        db.siswaOfflineTable.id.equalsExp(db.submissionTable.siswaId),
      ),
    ])..where(db.submissionTable.sesiId.equals(sesi.id));
    
    final totalSiswaFuture = db.countSiswaBySesi(sesi.id);

    return FutureBuilder<int>(
      future: totalSiswaFuture,
      builder: (context, totalSnapshot) {
        final int totalSiswa = totalSnapshot.hasData ? totalSnapshot.data! : 0;
        
        return StreamBuilder<List<drift.TypedResult>>(
          stream: liveQuery.watch(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(),
              ));
            }
            
            final results = snapshot.data ?? [];
            final terkumpul = results.length;
            final double progress = totalSiswa > 0 ? (terkumpul / totalSiswa).clamp(0.0, 1.0) : 0.0;
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Summary Progress Card
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Progres Terkumpul', style: TextStyle(color: AppColors.birNavy, fontWeight: FontWeight.w600)),
                          Text(
                            '$terkumpul dari $totalSiswa Siswa',
                            style: const TextStyle(color: AppColors.birNavy, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.sukses),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // List Submissions
                if (results.isEmpty)
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
                    child: const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: Text('Belum ada siswa yang mengumpulkan jawaban.', style: TextStyle(color: AppColors.textMuted)),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final row = results[index];
                      final sub = row.readTable(db.submissionTable);
                      final siswa = row.readTableOrNull(db.siswaOfflineTable);
                      
                      final nama = siswa?.namaLengkap ?? 'Siswa Tidak Dikenal';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 1,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.sukses.withAlpha(30),
                            child: const Icon(Icons.check_circle, color: AppColors.sukses),
                          ),
                          title: Text(nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          subtitle: Text(
                            'Waktu: ${sub.submittedAt.toLocal().toString().split('.').first}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildServerOffMessage() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.border)),
      child: const Padding(
        padding: EdgeInsets.all(28.0),
        child: Column(
          children: [
            Icon(Icons.power_settings_new_rounded, size: 40, color: AppColors.textMuted),
            SizedBox(height: 12),
            Text(
              'Server Sedang Mati',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.birNavy),
            ),
            SizedBox(height: 6),
            Text(
              'Tekan tombol "Nyalakan Server Sekarang" di atas untuk mulai memantau pengumpulan siswa secara live.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloudSyncCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(50)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.cloud_upload_outlined, color: AppColors.birNavy, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sinkronisasi Hasil ke Cloud',
                      style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.birNavy),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kirim data asesmen offline siswa ke database pusat (Supabase) saat terhubung internet.',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSyncing ? null : _handleSyncCloud,
              icon: _isSyncing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.birNavy),
                    )
                  : const Icon(Icons.sync, size: 18),
              label: Text(_isSyncing ? 'Sedang Menyinkronkan...' : 'Sinkronkan Sekarang ke Cloud'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.birNavy,
                side: const BorderSide(color: AppColors.birNavy),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDangerZone(SesiTableData sesi) {
    return SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        onPressed: () => _tutupSesi(sesi),
        icon: const Icon(Icons.cancel_outlined),
        label: const Text('Tutup Sesi Ujian Manual'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.merahMarun,
          side: const BorderSide(color: AppColors.merahMarun),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

/// Helper widget untuk countdown timer
class _CountdownTimer extends StatefulWidget {
  final DateTime validUntil;
  const _CountdownTimer({required this.validUntil});

  @override
  State<_CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<_CountdownTimer> {
  Timer? _timer;
  late String _timeLeft;
  bool _isExpired = false;

  @override
  void initState() {
    super.initState();
    _initTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _initTime() {
    final now = DateTime.now();
    final diff = widget.validUntil.difference(now);
    
    if (diff.isNegative) {
      _isExpired = true;
      _timeLeft = 'Waktu Habis';
      return;
    }
    
    final h = diff.inHours.toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
    _timeLeft = '$h:$m:$s tersisa';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    final diff = widget.validUntil.difference(now);
    
    if (diff.isNegative) {
      if (!_isExpired && mounted) {
        setState(() {
          _isExpired = true;
          _timeLeft = 'Waktu Habis';
        });
      }
      return;
    }
    
    final h = diff.inHours.toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
    
    if (mounted) {
      setState(() {
        _timeLeft = '$h:$m:$s tersisa';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _timeLeft,
      style: TextStyle(
        color: _isExpired ? AppColors.merahMarun : Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
