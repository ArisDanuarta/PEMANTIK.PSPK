import 'package:flutter/material.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'offline_dashboard_page.dart';
import 'offline_question_page.dart';

/// Halaman hasil penilaian level pada ujian offline.
/// Menampilkan skor, kelulusan, dan opsi navigasi: lanjut level atau kembali ke dashboard.
class OfflineResultPage extends StatelessWidget {
  final OfflineLevelSubmitResult result;
  final OfflinePackage package;
  final OfflineLevelInfo currentLevel;
  final String serverUrl;
  final String siswaId;
  final String namaLengkap;
  final String sesiId;
  final String faseUjian;
  final String? schoolId;
  final DateTime? validUntil;
  final bool isForced;
  final String? forceMessage;

  const OfflineResultPage({
    super.key,
    required this.result,
    required this.package,
    required this.currentLevel,
    required this.serverUrl,
    required this.siswaId,
    required this.namaLengkap,
    required this.sesiId,
    required this.faseUjian,
    this.schoolId,
    this.validUntil,
    this.isForced = false,
    this.forceMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isPassed = result.isPassed;

    // Cari level berikutnya jika ada
    final nextLevel = package.levels.cast<OfflineLevelInfo?>().firstWhere(
      (l) => l?.levelNumber == (result.nextLevelNumber ?? currentLevel.levelNumber + 1),
      orElse: () => null,
    );

    return PopScope(
      canPop: false, // Siswa tidak boleh back dengan tombol fisik HP ke soal yang sudah disubmit
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                // 1. Ilustrasi Ikon Kelulusan
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: isPassed
                          ? AppColors.sukses.withAlpha(25)
                          : isForced
                              ? AppColors.merahMarun.withAlpha(25)
                              : AppColors.kuningEmas.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPassed
                          ? Icons.emoji_events_rounded
                          : isForced
                              ? Icons.timer_off_rounded
                              : Icons.sentiment_neutral_rounded,
                      size: 56,
                      color: isPassed
                          ? AppColors.sukses
                          : isForced
                              ? AppColors.merahMarun
                              : AppColors.jingga,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Judul & Pesan Kelulusan
                Text(
                  isPassed
                      ? 'Selamat! Kamu Lulus!'
                      : isForced
                          ? 'Waktu Level Berakhir'
                          : 'Tetap Semangat!',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heading1.copyWith(
                    color: isPassed
                        ? AppColors.birNavy
                        : isForced
                            ? AppColors.merahMarun
                            : AppColors.birNavyGelap,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isPassed
                      ? (currentLevel.successMessage ??
                          'Hebat! Kamu berhasil menyelesaikan Level ${currentLevel.levelNumber}.')
                      : isForced
                          ? (forceMessage ?? 'Jawaban kamu telah dikumpulkan secara otomatis.')
                          : (currentLevel.failureMessage ??
                              'Kamu belum mencapai batas minimal kelulusan. Coba lagi untuk membuka level berikutnya!'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),

                // 3. Rincian Kartu Skor & Nilai
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isPassed
                          ? AppColors.sukses.withAlpha(80)
                          : AppColors.border,
                      width: isPassed ? 1.5 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(8),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        icon: Icons.bookmark_outline,
                        label: 'Paket Asesmen',
                        value: package.nama,
                      ),
                      const Divider(height: 20),
                      _buildDetailRow(
                        icon: Icons.military_tech_outlined,
                        label: 'Tingkat Level',
                        value: 'Level ${currentLevel.levelNumber}',
                      ),
                      const Divider(height: 20),
                      _buildDetailRow(
                        icon: Icons.check_circle_outline,
                        label: 'Jawaban Benar',
                        value: '${result.correctCount} dari ${result.totalQuestions} Soal',
                      ),
                      const Divider(height: 20),
                      _buildDetailRow(
                        icon: Icons.rule_rounded,
                        label: 'Batas Minimal Kelulusan',
                        value: 'Minimal ${result.passingThreshold} Benar',
                      ),
                      const Divider(height: 20),
                      _buildDetailRow(
                        icon: Icons.stars_rounded,
                        label: 'Status Level',
                        value: isPassed ? 'LULUS' : 'BELUM LULUS',
                        valueColor: isPassed ? AppColors.sukses : AppColors.merahMarun,
                        isBold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Info Simpan Server Lokal
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.birNavyMuda,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.cloud_done_outlined, color: AppColors.birNavy, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Hasil ujian telah tersimpan di server guru dan siap disinkronkan ke pusat.',
                          style: TextStyle(color: AppColors.birNavy, fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // 4. Tombol Aksi Utama
                if (isPassed && nextLevel != null) ...[
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => OfflineQuestionPage(
                              serverUrl: serverUrl,
                              siswaId: siswaId,
                              namaLengkap: namaLengkap,
                              sesiId: sesiId,
                              faseUjian: faseUjian,
                              schoolId: schoolId,
                              validUntil: validUntil,
                              package: package,
                              level: nextLevel,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        'Lanjut ke Level ${nextLevel.levelNumber}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.sukses,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else if (!isPassed) ...[
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => OfflineQuestionPage(
                              serverUrl: serverUrl,
                              siswaId: siswaId,
                              namaLengkap: namaLengkap,
                              sesiId: sesiId,
                              faseUjian: faseUjian,
                              schoolId: schoolId,
                              validUntil: validUntil,
                              package: package,
                              level: currentLevel,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(
                        'Coba Lagi Level ${currentLevel.levelNumber}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.kuningEmas,
                        foregroundColor: AppColors.birNavyGelap,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Tombol Kembali ke Dashboard
                SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => OfflineDashboardPage(
                            serverUrl: serverUrl,
                            siswaId: siswaId,
                            namaLengkap: namaLengkap,
                            sesiId: sesiId,
                            faseUjian: faseUjian,
                            schoolId: schoolId,
                            validUntil: validUntil,
                          ),
                        ),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.dashboard_outlined),
                    label: const Text(
                      'Kembali ke Dashboard',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.birNavy,
                      side: const BorderSide(color: AppColors.birNavy),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool isBold = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.birNavy, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: valueColor ?? AppColors.birNavyGelap,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
