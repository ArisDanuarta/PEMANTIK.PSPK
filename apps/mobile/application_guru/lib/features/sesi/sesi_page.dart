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
                
                const SizedBox(height: 36),
                
                // 5. Tombol tutup sesi manual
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

  /// 3. Detail Asesmen: Kategori Paket, Total Level, Total Soal, Rincian Tiap Paket
  Widget _buildAsesmenDetailCard(SesiTableData sesi) {
    final statsAsync = ref.watch(sesiStatsProvider(sesi.id));

    return statsAsync.when(
      data: (stats) {
        final packages = stats.packages;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section Header
            SectionHeader(
              title: 'Daftar Paket Asesmen Aktif',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.birNavyMuda,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  packages.isNotEmpty ? '${packages.length} Paket Disetujui' : '1 Paket',
                  style: const TextStyle(
                    color: AppColors.birNavy,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Daftar seluruh paket asesmen yang aktif untuk sekolah/komunitas beserta status download offline.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 14),

            // Ringkasan 4 Metrik Utama
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(5),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.folder_special_outlined,
                      color: AppColors.birNavy,
                      value: '${packages.isNotEmpty ? packages.length : 1}',
                      unit: 'Paket Aktif',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.layers_outlined,
                      color: AppColors.birTeal,
                      value: '${stats.totalLevel}',
                      unit: 'Total Level',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.assignment_outlined,
                      color: AppColors.jingga,
                      value: '${stats.totalSoal}',
                      unit: 'Total Soal',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.people_outline,
                      color: AppColors.kuningEmas,
                      value: '${stats.totalSiswa}',
                      unit: 'Akun Siswa',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Daftar Card Tiap Paket Asesmen
            if (packages.isNotEmpty)
              ...packages.map((p) => _buildPaketCard(p))
            else
              _buildLegacyPaketCard(sesi, stats),
          ],
        );
      },
      loading: () => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: Column(
            children: [
              CircularProgressIndicator(strokeWidth: 2.5),
              SizedBox(height: 12),
              Text(
                'Memuat rincian paket asesmen...',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
      error: (e, _) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.gagalContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Error memuat statistik asesmen: $e',
          style: const TextStyle(color: AppColors.merahMarun),
        ),
      ),
    );
  }

  /// Card Khusus untuk satu Paket Asesmen (Literasi, Numerasi, Uji Coba, dll)
  Widget _buildPaketCard(PaketDetail p) {
    final isNumerasi = p.subjectArea.toLowerCase() == 'numerasi';
    final primaryColor = isNumerasi ? AppColors.birTeal : AppColors.jingga;
    final bgLightColor = isNumerasi ? AppColors.birNavyMuda : AppColors.kuningMuda.withAlpha(40);
    final icon = isNumerasi ? Icons.calculate_rounded : Icons.auto_stories_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: p.isDownloaded ? AppColors.sukses.withAlpha(120) : AppColors.border,
          width: p.isDownloaded ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgLightColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryColor, size: 24),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: primaryColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  p.subjectArea.toUpperCase(),
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.birNavy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: p.isDownloaded ? AppColors.suksesContainer : AppColors.peringatanContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        p.isDownloaded ? Icons.check_circle_rounded : Icons.cloud_download_outlined,
                        size: 13,
                        color: p.isDownloaded ? AppColors.sukses : AppColors.peringatan,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        p.isDownloaded
                            ? 'Siap Offline (${p.soalDownloadedCount}/${p.totalSoal})'
                            : 'Sebagian (${p.soalDownloadedCount}/${p.totalSoal})',
                        style: TextStyle(
                          color: p.isDownloaded ? AppColors.sukses : AppColors.peringatan,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${p.totalLevel} Level',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          children: [
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 12),
            if (p.levels.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Belum ada data level soal.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: p.levels.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final lvl = p.levels[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: lvl.isDownloaded ? AppColors.border : AppColors.peringatan.withAlpha(80),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: lvl.isDownloaded ? AppColors.birNavy : Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${lvl.levelNumber}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Level ${lvl.levelNumber}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.birNavy),
                              ),
                              Text(
                                lvl.isDownloaded
                                    ? 'Tersimpan offline (${lvl.soalDownloadedCount} Soal)'
                                    : 'Belum terdownload (${lvl.soalDownloadedCount}/${lvl.totalSoal} Soal)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: lvl.isDownloaded ? Colors.grey.shade600 : AppColors.peringatan,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: lvl.isDownloaded
                                ? AppColors.kuningMuda.withAlpha(50)
                                : AppColors.peringatanContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${lvl.totalSoal} Soal',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: lvl.isDownloaded ? AppColors.jingga : AppColors.peringatan,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  /// Fallback card untuk kompatibilitas data lama jika packages kosong
  Widget _buildLegacyPaketCard(SesiTableData sesi, SesiStats stats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sesi.paketNama, style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.levels.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final lvl = stats.levels[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.birNavy,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${lvl.levelNumber}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Level ${lvl.levelNumber}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.birNavy),
                      ),
                    ),
                    Text(
                      '${lvl.totalSoal} Soal',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.jingga),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required Color color,
    required String value,
    required String unit,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.lora(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.birNavy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            unit,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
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
