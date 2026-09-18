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
import 'services/sync_service.dart';
import 'services/fase_monitor_service.dart';
import 'package:uuid/uuid.dart';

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
        // Matikan server
        await server.stop();
        ref.read(serverStatusProvider.notifier).setStopped();
        ref.read(faseMonitorServiceProvider).stopMonitoring();
        // Update serverIp provider
        ref.invalidate(serverIpProvider);
      } else {
        // Hidupkan server
        await server.start();
        ref.read(serverStatusProvider.notifier).setActive();
        ref.read(faseMonitorServiceProvider).startMonitoring();
        // Memaksa update IP
        ref.invalidate(serverIpProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final serverStatus = ref.watch(serverStatusProvider);
    final isServerAktif = serverStatus.isActive;
    // Hanya ambil IP saat server aktif agar tidak memicu NetworkInterface.list()
    // di awal startup yang bisa menyebabkan crash saat permission belum siap.
    final serverIpAsync = isServerAktif
        ? ref.watch(serverIpProvider)
        : const AsyncValue<String?>.data(null);

    // Listen untuk Notifikasi Monitor (Timer/Auto-close)
    ref.listen<MonitorNotification?>(monitorNotificationProvider, (prev, next) {
      if (next != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message, style: const TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: next.backgroundColor,
            duration: const Duration(seconds: 5),
            behavior: SnackBarBehavior.floating,
          ),
        );
        // Clear notif agar tidak muncul lagi jika rebuild
        ref.read(monitorNotificationProvider.notifier).clear();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Sesi Ujian Offline', style: AppTextStyles.heading2),
        actions: [
          _isLoading
              ? const Padding(
                  padding: EdgeInsets.only(right: 20),
                  child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : IconButton(
                  icon: Icon(isServerAktif ? Icons.power_settings_new : Icons.power_settings_new),
                  color: isServerAktif ? Colors.red : AppColors.primary,
                  onPressed: () => _toggleServer(isServerAktif),
                ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildServerStatusCard(isServerAktif, serverIpAsync),
            const SizedBox(height: 32),
            if (!isServerAktif) ...[
              const SectionHeader(title: 'Persiapan Sinkronisasi'),
              const SizedBox(height: 4),
              Text('Unduh data siswa dan soal sebelum memulai server', style: AppTextStyles.bodySmall),
              const SizedBox(height: 16),
              _buildSyncCard(),
              const SizedBox(height: 32),
            ],
            const SectionHeader(title: 'Live Monitor Siswa'),
            const SizedBox(height: 4),
            Text('Memantau siswa yang mengumpulkan jawaban', style: AppTextStyles.bodySmall),
            const SizedBox(height: 16),
            if (isServerAktif) _buildLiveMonitor() else _buildServerOffMessage(),
          ],
        ),
      ),
    );
  }

  Widget _buildServerStatusCard(bool isActive, AsyncValue<String?> serverIpAsync) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isActive ? AppColors.surface : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isActive ? AppColors.birNavyMuda : AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? Colors.green : Colors.red,
                  boxShadow: isActive
                      ? [BoxShadow(color: Colors.green.withAlpha(102), blurRadius: 8, spreadRadius: 2)]
                      : [],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isActive ? 'Server Berjalan' : 'Server Mati',
                style: AppTextStyles.heading3.copyWith(
                  color: isActive ? Colors.green.shade700 : Colors.red.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (isActive)
            serverIpAsync.when(
              data: (ip) {
                if (ip == null) return const Text('Gagal mendapatkan IP Lokal. Pastikan WiFi terhubung.');
                final serverUrl = 'http://$ip:8080';
                return Column(
                  children: [
                    QrImageView(
                      data: serverUrl,
                      version: QrVersions.auto,
                      size: 200.0,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      serverUrl,
                      style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('Minta siswa scan QR Code ini atau masukkan alamat di atas pada aplikasi mereka.', textAlign: TextAlign.center),
                  ],
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            )
          else
            Text(
              'Tekan tombol power di pojok kanan atas untuk menghidupkan server ujian.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
        ],
      ),
    );
  }

  Widget _buildLiveMonitor() {
    final db = ref.watch(databaseProvider);
    
    return StreamBuilder<SesiTableData?>(
      stream: (db.select(db.sesiTable)..where((t) => t.status.equals('aktif'))..limit(1)).watchSingleOrNull(),
      builder: (context, sesiSnapshot) {
        if (sesiSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final aktifSesi = sesiSnapshot.data;
        if (aktifSesi == null) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Text('Tidak ada sesi aktif yang berjalan.', style: AppTextStyles.bodyMedium),
              ),
            ),
          );
        }

        // Gabungkan query submission dengan siswaOfflineTable untuk dapat nama asli
        final liveQuery = db.select(db.submissionTable).join([
          drift.leftOuterJoin(
            db.siswaOfflineTable,
            db.siswaOfflineTable.id.equalsExp(db.submissionTable.siswaId),
          ),
        ])..where(db.submissionTable.sesiId.equals(aktifSesi.id));

        return StreamBuilder<List<drift.TypedResult>>(
          stream: liveQuery.watch(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final results = snapshot.data ?? [];
            if (results.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Center(
                    child: Text('Belum ada siswa yang mengumpulkan jawaban.', style: AppTextStyles.bodyMedium),
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: results.length,
              itemBuilder: (context, index) {
                final row = results[index];
                final sub = row.readTable(db.submissionTable);
                final siswa = row.readTableOrNull(db.siswaOfflineTable);
                
                final nama = siswa?.namaLengkap ?? 'Siswa Tidak Dikenal';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.check, color: Colors.white),
                    ),
                    title: Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Terkumpul: ${sub.submittedAt.toLocal().toString().split('.').first}'),
                    trailing: const Icon(Icons.cloud_done, color: Colors.green),
                  ),
                );
              },
            );
          },
        );
      }
    );
  }

  Widget _buildServerOffMessage() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Text('Nyalakan server untuk memantau siswa.', style: AppTextStyles.bodyMedium),
        ),
      ),
    );
  }

  Widget _buildSyncCard() {
    final syncState = ref.watch(syncServiceProvider);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (syncState.error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                color: Colors.red.shade50,
                child: Text(syncState.error!, style: const TextStyle(color: Colors.red)),
              ),
            if (syncState.isSyncing) ...[
              LinearProgressIndicator(value: syncState.progress),
              const SizedBox(height: 8),
              Text(syncState.message, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
            ] else ...[
              const Text('Pastikan HP terhubung ke internet saat melakukan sinkronisasi.'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.sync),
                label: const Text('Mulai Sinkronisasi Data'),
                onPressed: () {
                  _showSyncDialog(context);
                },
              ),
              if (syncState.progress == 1.0)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text('Sinkronisasi terakhir berhasil.', style: TextStyle(color: Colors.green), textAlign: TextAlign.center),
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _showSyncDialog(BuildContext context) {
    // Sebagai MVP, kita gunakan form sederhana (tanpa dropdown dinamis Supabase dulu)
    // agar sinkronisasi bisa langsung dites.
    final kelasIdCtrl = TextEditingController(text: 'c0b89b43-xxxx');
    final paketIdCtrl = TextEditingController(text: 'pkg-xxxx');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Data Sinkronisasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Masukkan ID Kelas dan Paket Soal (MVP Hardcode test)'),
            TextField(controller: kelasIdCtrl, decoration: const InputDecoration(labelText: 'Kelas ID')),
            TextField(controller: paketIdCtrl, decoration: const InputDecoration(labelText: 'Paket ID')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              final sesiId = const Uuid().v4();
              ref.read(syncServiceProvider.notifier).syncSesiOffline(
                sesiId: sesiId,
                kelasId: kelasIdCtrl.text,
                kelasNama: 'Kelas Testing',
                paketId: paketIdCtrl.text,
                paketNama: 'Paket Soal Testing',
                faseUjian: 'Ujian Akhir Semester',
              );
            },
            child: const Text('Sinkron'),
          ),
        ],
      ),
    );
  }
}
