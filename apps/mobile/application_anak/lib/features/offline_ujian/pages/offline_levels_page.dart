import 'package:flutter/material.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'offline_question_page.dart';

/// Halaman Roadmap / Pilihan Level untuk satu paket asesmen offline.
/// Siswa memilih level (Level 0 - N) yang terbuka secara berurutan.
class OfflineLevelsPage extends StatefulWidget {
  final String serverUrl;
  final String siswaId;
  final String namaLengkap;
  final String sesiId;
  final String faseUjian;
  final String? schoolId;
  final DateTime? validUntil;
  final OfflinePackage package;
  final OfflineStudentProgress? progress;

  const OfflineLevelsPage({
    super.key,
    required this.serverUrl,
    required this.siswaId,
    required this.namaLengkap,
    required this.sesiId,
    required this.faseUjian,
    this.schoolId,
    this.validUntil,
    required this.package,
    this.progress,
  });

  @override
  State<OfflineLevelsPage> createState() => _OfflineLevelsPageState();
}

class _OfflineLevelsPageState extends State<OfflineLevelsPage> {
  late final OfflineApiClient _client;
  OfflineStudentProgress? _progress;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _client = OfflineApiClient(serverUrl: widget.serverUrl);
    _progress = widget.progress;
    if (_progress == null) {
      _fetchProgress();
    }
  }

  Future<void> _fetchProgress() async {
    setState(() => _isLoading = true);
    try {
      final p = await _client.getStudentProgress(widget.siswaId);
      if (mounted) setState(() => _progress = p);
    } catch (_) {} finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _startLevel(OfflineLevelInfo level) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OfflineQuestionPage(
          serverUrl: widget.serverUrl,
          siswaId: widget.siswaId,
          namaLengkap: widget.namaLengkap,
          sesiId: widget.sesiId,
          faseUjian: widget.faseUjian,
          schoolId: widget.schoolId,
          validUntil: widget.validUntil,
          package: widget.package,
          level: level,
        ),
      ),
    );
    _fetchProgress();
  }

  @override
  Widget build(BuildContext context) {
    final levels = [...widget.package.levels]
      ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.package.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.birNavy))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner info paket
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.birNavy, Color(0xFF1B4977)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.package.nama,
                          style: AppTextStyles.heading2.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Selesaikan level soal secara berurutan mulai dari Level 0.',
                          style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withAlpha(200)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Pilih Level Soal',
                    style: AppTextStyles.heading2.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  if (levels.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'Belum ada level pada paket ini.',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: levels.length,
                      itemBuilder: (context, index) {
                        final level = levels[index];
                        final isCompleted = _progress?.isLevelCompleted(level.id) ?? false;
                        final isPassed = _progress?.isLevelPassed(level.id) ?? false;
                        final score = _progress?.getScore(level.id);

                        // Sequential locking:
                        // Level 0 (pertama) selalu terbuka.
                        // Level N terbuka jika level N-1 sudah lulus/selesai.
                        bool isUnlocked = index == 0;
                        if (index > 0) {
                          final prevLevel = levels[index - 1];
                          isUnlocked = (_progress?.isLevelPassed(prevLevel.id) ?? false) ||
                                       (_progress?.isLevelCompleted(prevLevel.id) ?? false);
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 14),
                          elevation: isUnlocked ? 2 : 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isPassed
                                  ? AppColors.sukses.withAlpha(120)
                                  : isUnlocked
                                      ? AppColors.birNavy.withAlpha(50)
                                      : AppColors.border,
                            ),
                          ),
                          color: isUnlocked ? Colors.white : const Color(0xFFF3F4F6),
                          child: ListTile(
                            onTap: isUnlocked
                                ? () => _startLevel(level)
                                : () {
                                    final prevLevel = levels[index - 1];
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Level ${level.levelNumber} masih terkunci. Selesaikan dan lulus Level ${prevLevel.levelNumber} terlebih dahulu!',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        backgroundColor: AppColors.jingga,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                  },
                            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor: isPassed
                                  ? AppColors.sukses.withAlpha(30)
                                  : isUnlocked
                                      ? AppColors.kuningEmas.withAlpha(40)
                                      : Colors.grey.withAlpha(40),
                              child: isPassed
                                  ? const Icon(Icons.check_circle, color: AppColors.sukses)
                                  : isUnlocked
                                      ? Text(
                                          '${level.levelNumber}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.birNavy,
                                          ),
                                        )
                                      : const Icon(Icons.lock, color: Colors.grey, size: 20),
                            ),
                            title: Text(
                              'Level ${level.levelNumber}',
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isUnlocked ? AppColors.birNavy : Colors.grey,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  level.learningObjective ?? '${level.totalSoal} Soal',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: isUnlocked ? AppColors.textMuted : Colors.grey,
                                  ),
                                ),
                                if (score != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Skor: ${score.toInt()} ${isPassed ? "(Lulus)" : "(Belum Lulus)"}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isPassed ? AppColors.sukses : AppColors.merahMarun,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            trailing: isUnlocked
                                ? ElevatedButton(
                                    onPressed: () => _startLevel(level),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isPassed ? AppColors.birNavy : AppColors.kuningEmas,
                                      foregroundColor: isPassed ? Colors.white : AppColors.birNavyGelap,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    child: Text(
                                      isCompleted ? 'Ulangi' : 'Mulai',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  )
                                : const Text(
                                    'Terkunci',
                                    style: TextStyle(color: Colors.grey, fontSize: 13),
                                  ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }
}
