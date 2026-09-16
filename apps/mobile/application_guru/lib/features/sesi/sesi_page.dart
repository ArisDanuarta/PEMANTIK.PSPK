import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/server/server_provider.dart';
import '../shell/server_status_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/section_header.dart';
import '../../core/database/app_database.dart';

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
        // Update serverIp provider
        ref.invalidate(serverIpProvider);
      } else {
        // Hidupkan server
        await server.start();
        ref.read(serverStatusProvider.notifier).setActive();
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
    return StreamBuilder<List<SubmissionTableData>>(
      stream: db.select(db.submissionTable).watch(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final submissions = snapshot.data ?? [];
        if (submissions.isEmpty) {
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
          itemCount: submissions.length,
          itemBuilder: (context, index) {
            final sub = submissions[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.check, color: Colors.white),
                ),
                title: Text('Siswa ID: ${sub.siswaId}'),
                subtitle: Text('Terkumpul: ${sub.submittedAt.toLocal().toString().split('.').first}'),
                trailing: const Icon(Icons.cloud_done, color: Colors.green),
              ),
            );
          },
        );
      },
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
}
