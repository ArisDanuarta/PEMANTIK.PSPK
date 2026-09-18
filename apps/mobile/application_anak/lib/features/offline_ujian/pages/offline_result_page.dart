import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'server_connect_page.dart';

/// Halaman hasil setelah siswa submit jawaban offline.
class OfflineResultPage extends StatelessWidget {
  final String namaLengkap;
  final String faseUjian;
  final int totalSoal;
  final int jumlahDijawab;
  final bool isForced;
  final String? forceMessage;

  const OfflineResultPage({
    super.key,
    required this.namaLengkap,
    required this.faseUjian,
    required this.totalSoal,
    required this.jumlahDijawab,
    this.isForced = false,
    this.forceMessage,
  });

  @override
  Widget build(BuildContext context) {
    final pct = totalSoal > 0 ? (jumlahDijawab / totalSoal * 100).round() : 0;

    return PopScope(
      canPop: false, // Tidak bisa back ke soal setelah submit
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),

                // Ilustrasi
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: isForced
                        ? AppColors.merahMarun.withAlpha(20)
                        : AppColors.sukses.withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isForced ? Icons.timer_off : Icons.check_circle_outline,
                    size: 80,
                    color: isForced ? AppColors.merahMarun : AppColors.sukses,
                  ),
                ),

                const SizedBox(height: 24),

                // Judul
                Text(
                  isForced ? 'Waktu Habis!' : 'Jawaban Terkumpul!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: isForced ? AppColors.merahMarun : AppColors.birNavy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isForced
                      ? (forceMessage ?? 'Jawaban dikumpulkan secara otomatis.')
                      : 'Jawaban kamu sudah diterima oleh server guru.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted, height: 1.5),
                ),

                const SizedBox(height: 32),

                // Info Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      _infoRow(Icons.person, 'Nama', namaLengkap),
                      const Divider(height: 20),
                      _infoRow(Icons.assignment, 'Fase', faseUjian),
                      const Divider(height: 20),
                      _infoRow(Icons.quiz, 'Soal Dijawab', '$jumlahDijawab dari $totalSoal soal ($pct%)'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Info
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.birNavyMuda,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.birNavy, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Data jawabanmu sudah tersimpan di perangkat guru dan akan disinkronkan ke server pusat.',
                          style: TextStyle(color: AppColors.birNavy, fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Tombol
                ElevatedButton.icon(
                  onPressed: () {
                    // Kembali ke halaman scan (hapus semua history)
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const ServerConnectPage()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home),
                  label: const Text('Selesai'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.birNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.birNavy, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              Text(value, style: const TextStyle(color: AppColors.birNavy, fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}
