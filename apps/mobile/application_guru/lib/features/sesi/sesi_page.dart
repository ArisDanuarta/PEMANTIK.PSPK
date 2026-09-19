import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.merahMarun),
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
            'Apakah Anda yakin ingin menutup sesi ini? Siswa tidak akan bisa lagi mengumpulkan jawaban dan server akan dimatikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.merahMarun, foregroundColor: Colors.white),
            child: const Text('Tutup Sesi'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && mounted) {
      // Matikan server & tutup sesi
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
        title: Text('Sesi Ujian Offline', style: AppTextStyles.heading2),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        actions: [
          _isLoading
              ? const Padding(
                  padding: EdgeInsets.only(right: 20),
                  child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                )
              : IconButton(
                  icon: Icon(isServerAktif ? Icons.stop : Icons.play_arrow),
                  tooltip: isServerAktif ? 'Matikan Server' : 'Hidupkan Server',
                  onPressed: () => _toggleServer(isServerAktif),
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
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildFaseInfoCard(sesi),
                const SizedBox(height: 16),
                _buildKesiapanDataCard(sesi),
                const SizedBox(height: 24),
                _buildServerStatusCard(isServerAktif, serverIpAsync),
                const SizedBox(height: 32),
                
                SectionHeader(
                  title: 'Live Monitor',
                  trailing: isServerAktif
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                Text('Memantau siswa yang mengumpulkan jawaban', style: AppTextStyles.bodySmall),
                const SizedBox(height: 16),
                
                if (isServerAktif) _buildLiveMonitor(sesi) else _buildServerOffMessage(),
                
                const SizedBox(height: 48),
                
                // Tombol tutup sesi manual
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => _tutupSesi(sesi),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Tutup Sesi Manual'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.merahMarun,
                      side: const BorderSide(color: AppColors.merahMarun),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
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

  Widget _buildFaseInfoCard(SesiTableData sesi) {
    final status = sesi.status.toFaseStatus();
    final isAktif = status == FaseStatus.aktif;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.birNavy, // Fallback ke solid color
        borderRadius: BorderRadius.circular(16),
        // boxShadow dihapus sementara untuk menghindari GPU hang di ColorOS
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
                  color: isAktif ? AppColors.sukses : AppColors.merahMarun,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isAktif ? 'AKTIF' : 'SELESAI',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const Icon(Icons.school, color: Colors.white70),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            sesi.faseUjian,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Kelas: ${sesi.kelasNama}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          
          if (sesi.validUntil != null)
            Row(
              children: [
                const Icon(Icons.timer, color: AppColors.kuningEmas, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: _CountdownTimer(validUntil: sesi.validUntil!),
                ),
              ],
            )
          else
            const Text('Tidak ada batas waktu sesi', style: TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildKesiapanDataCard(SesiTableData sesi) {
    final statsAsync = ref.watch(sesiStatsProvider(sesi.id));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud_done, color: AppColors.birNavy, size: 20),
              const SizedBox(width: 8),
              Text('Kesiapan Data Offline', style: AppTextStyles.heading3),
            ],
          ),
          const SizedBox(height: 16),
          statsAsync.when(
            data: (stats) {
              return Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.article_outlined,
                      title: 'Soal (Asesmen)',
                      value: '${stats.totalSoal} Soal',
                    ),
                  ),
                  Container(width: 1, height: 40, color: AppColors.border),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.people_outline,
                      title: 'Akun Anak',
                      value: '${stats.totalSiswa} Siswa',
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            )),
            error: (e, _) => Text('Error: $e', style: const TextStyle(color: AppColors.merahMarun)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({required IconData icon, required String title, required String value}) {
    return Column(
      children: [
        Icon(icon, color: AppColors.textMuted, size: 24),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.birNavy)),
      ],
    );
  }

  Widget _buildServerStatusCard(bool isActive, AsyncValue<String?> serverIpAsync) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isActive ? AppColors.sukses : AppColors.border),
        // boxShadow dihapus sementara untuk menghindari GPU hang di ColorOS
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 12, height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? AppColors.sukses : AppColors.merahMarun,
                  // boxShadow dihapus sementara untuk menghindari GPU hang di ColorOS
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isActive ? 'Server Berjalan' : 'Server Mati',
                style: AppTextStyles.heading3.copyWith(
                  color: isActive ? AppColors.sukses : AppColors.merahMarun,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          if (isActive) ...[
            const SizedBox(height: 24),
            serverIpAsync.when(
              data: (ip) {
                if (ip == null) return const Text('Gagal mendapatkan IP Lokal. Pastikan WiFi terhubung.');
                final serverUrl = 'http://$ip:8080';
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: QrImageView(
                        data: serverUrl,
                        version: QrVersions.auto,
                        size: 180.0,
                        backgroundColor: AppColors.background,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      serverUrl,
                      style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppColors.birNavy),
                    ),
                    const SizedBox(height: 8),
                    const Text('Minta siswa scan QR Code ini dari aplikasi mereka.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                  ],
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(),
              ),
              error: (e, _) => Text('Error: $e', style: const TextStyle(color: AppColors.merahMarun)),
            )
          ] else ...[
            const SizedBox(height: 16),
            const Text(
              'Tekan tombol play (▶) di pojok kanan atas untuk menghidupkan server.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLiveMonitor(SesiTableData sesi) {
    final db = ref.watch(databaseProvider);
    
    // Gabungkan query submission dengan siswaOfflineTable untuk dapat nama asli
    final liveQuery = db.select(db.submissionTable).join([
      drift.leftOuterJoin(
        db.siswaOfflineTable,
        db.siswaOfflineTable.id.equalsExp(db.submissionTable.siswaId),
      ),
    ])..where(db.submissionTable.sesiId.equals(sesi.id));
    
    // Query jumlah total siswa untuk sesi ini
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
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Summary Counter
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.birNavyMuda,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Terkumpul', style: TextStyle(color: AppColors.birNavy, fontWeight: FontWeight.w600)),
                      Text(
                        '$terkumpul dari $totalSiswa Siswa',
                        style: const TextStyle(color: AppColors.birNavy, fontWeight: FontWeight.bold, fontSize: 16),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
      child: const Padding(
        padding: EdgeInsets.all(32.0),
        child: Center(
          child: Text('Nyalakan server untuk memantau siswa secara live.', style: TextStyle(color: AppColors.textMuted)),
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
