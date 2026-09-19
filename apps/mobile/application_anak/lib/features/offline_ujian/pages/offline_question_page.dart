import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'offline_result_page.dart';
import '../widgets/offline_question_header.dart';
import '../widgets/offline_image_choice_widget.dart';

/// Halaman ujian offline — mengerjakan butir soal khusus untuk 1 Level tertentu.
///
/// Fitur:
/// - Ambil soal per level via HTTP dari server guru
/// - Navigasi soal (prev/next) + indikator progress
/// - Countdown sisa waktu fase (dari validUntil)
/// - Auto-submit jika waktu berakhir
/// - Poll status sesi setiap 60 detik (auto-submit jika sesi ditutup guru)
/// - Kirim jawaban ke endpoint POST /api/submit-level untuk dinilai secara otomatis
class OfflineQuestionPage extends StatefulWidget {
  final String serverUrl;
  final String siswaId;
  final String namaLengkap;
  final String sesiId;
  final String faseUjian;
  final String? schoolId;
  final DateTime? validUntil;
  final OfflinePackage package;
  final OfflineLevelInfo level;

  const OfflineQuestionPage({
    super.key,
    required this.serverUrl,
    required this.siswaId,
    required this.namaLengkap,
    required this.sesiId,
    required this.faseUjian,
    this.schoolId,
    this.validUntil,
    required this.package,
    required this.level,
  });

  @override
  State<OfflineQuestionPage> createState() => _OfflineQuestionPageState();
}

class _OfflineQuestionPageState extends State<OfflineQuestionPage> {
  late final OfflineApiClient _client;
  final PageController _pageCtrl = PageController();

  List<OfflineSoal> _soal = [];
  final Map<String, String> _jawaban = {}; // soalId → pilihan (A/B/C/D)
  int _currentIndex = 0;

  bool _isLoading   = true;
  bool _isSubmitting = false;
  bool _hasSubmitted = false;
  String? _error;
  DateTime? _startTime;

  // Countdown & Polling
  Timer? _countdownTimer;
  Timer? _pollTimer;
  int _sisaDetik    = 0;
  bool _warned5Min  = false;
  bool _warned1Min  = false;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _client = OfflineApiClient(serverUrl: widget.serverUrl);
    _fetchSoal();
    _startCountdown();
    _startStatusPoll();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pollTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  // ─── Data Soal ────────────────────────────────────────────────────────────

  Future<void> _fetchSoal() async {
    try {
      final soalList = await _client.getSoal(
        packageId: widget.package.id,
        levelId: widget.level.id,
        levelNumber: widget.level.levelNumber,
      );
      if (!mounted) return;
      setState(() {
        _soal      = soalList;
        _isLoading = false;
      });
    } on OfflineApiException catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = e.message; });
    } catch (e) {
      log('[OfflineQuestion] fetchSoal error: $e');
      if (mounted) setState(() { _isLoading = false; _error = 'Gagal mengambil soal: $e'; });
    }
  }

  // ─── Timer & Polling ─────────────────────────────────────────────────────

  void _startCountdown() {
    if (widget.validUntil == null) return;
    _sisaDetik = widget.validUntil!.difference(DateTime.now()).inSeconds;
    if (_sisaDetik <= 0) {
      _forceClose('Waktu ujian telah berakhir.');
      return;
    }
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _hasSubmitted) { t.cancel(); return; }
      setState(() {
        _sisaDetik--;
        if (_sisaDetik <= 300 && !_warned5Min) {
          _warned5Min = true;
          _showWarning('Waktu ujian tersisa 5 menit!');
        }
        if (_sisaDetik <= 60 && !_warned1Min) {
          _warned1Min = true;
          _showWarning('Waktu ujian tersisa 1 menit! Segera kumpulkan.');
        }
        if (_sisaDetik <= 0) {
          t.cancel();
          _forceClose('Waktu ujian telah berakhir.');
        }
      });
    });
  }

  void _startStatusPoll() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 60), (t) async {
      if (!mounted || _hasSubmitted) { t.cancel(); return; }
      try {
        final status = await _client.getStatus();
        if (!status.isActive && mounted) {
          t.cancel();
          _forceClose('Sesi ujian telah ditutup oleh guru.');
        }
      } catch (_) {}
    });
  }

  void _showWarning(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.jingga,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _forceClose(String msg) {
    if (!mounted || _hasSubmitted) return;
    _submitLevel(forced: true, forceMsg: msg);
  }

  // ─── Submit Level ─────────────────────────────────────────────────────────

  Future<void> _submitLevel({bool forced = false, String? forceMsg}) async {
    if (_isSubmitting || _hasSubmitted) return;
    setState(() => _isSubmitting = true);

    try {
      _countdownTimer?.cancel();
      _pollTimer?.cancel();

      final timeSpentSec = _startTime != null
          ? DateTime.now().difference(_startTime!).inSeconds
          : 0;

      // Siapkan butir jawaban untuk endpoint submit-level
      final answersList = _jawaban.entries.map((e) => {
        'questionId': e.key,
        'selectedOption': e.value,
        'timeSpentSec': 0,
      }).toList();

      final submitResult = await _client.submitLevel(
        studentId: widget.siswaId,
        sessionId: widget.sesiId,
        categoryId: widget.package.id,
        levelId: widget.level.id,
        levelNumber: widget.level.levelNumber,
        answers: answersList,
        timeSpentSec: timeSpentSec,
        schoolId: widget.schoolId,
        phase: widget.faseUjian,
      );

      _hasSubmitted = true;

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OfflineResultPage(
            result: submitResult,
            package: widget.package,
            currentLevel: widget.level,
            serverUrl: widget.serverUrl,
            siswaId: widget.siswaId,
            namaLengkap: widget.namaLengkap,
            sesiId: widget.sesiId,
            faseUjian: widget.faseUjian,
            schoolId: widget.schoolId,
            validUntil: widget.validUntil,
            isForced: forced,
            forceMessage: forceMsg,
          ),
        ),
      );
    } on OfflineApiException catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showWarning('Gagal kirim jawaban: ${e.message}');
        if (!forced) _startCountdown();
      }
    } catch (e) {
      log('[OfflineQuestion] submit error: $e');
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showWarning('Terjadi kesalahan: $e');
        if (!forced) _startCountdown();
      }
    }
  }

  String _formatCountdown(int detik) {
    if (detik <= 0) return '00:00';
    final m = (detik ~/ 60).toString().padLeft(2, '0');
    final s = (detik % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<bool> _onWillPop() async {
    if (_hasSubmitted) return true;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar dari Level?'),
        content: Text(
          'Jawaban kamu pada Level ${widget.level.levelNumber} belum dikumpulkan. Kamu bisa melanjutkan pengerjaan nanti.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjutkan Ujian'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.merahMarun,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    return confirm == true;
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: _buildScaffold(),
    );
  }

  Widget _buildScaffold() {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.birNavy),
              SizedBox(height: 16),
              Text('Mengambil butir soal level...'),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('${widget.package.nama} - Level ${widget.level.levelNumber}'),
          backgroundColor: AppColors.birNavy,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off, size: 64, color: AppColors.merahMarun),
                const SizedBox(height: 16),
                Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.merahMarun)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () { setState(() { _isLoading = true; _error = null; }); _fetchSoal(); },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_soal.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('${widget.package.nama} - Level ${widget.level.levelNumber}'),
          backgroundColor: AppColors.birNavy,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.quiz_outlined, size: 64, color: AppColors.textMuted),
                const SizedBox(height: 16),
                Text(
                  'Belum ada soal pada Level ${widget.level.levelNumber}.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.birNavy),
                  child: const Text('Kembali', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final soal = _soal[_currentIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.package.nama} • Level ${widget.level.levelNumber}',
              style: const TextStyle(fontSize: 13, color: Colors.white70),
            ),
            Text(
              'Soal ${_currentIndex + 1} dari ${_soal.length}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          if (widget.validUntil != null)
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _sisaDetik < 60
                    ? AppColors.merahMarun
                    : _sisaDetik < 300
                        ? AppColors.jingga
                        : Colors.white.withAlpha(30),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer, size: 14, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    _formatCountdown(_sisaDetik),
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _soal.length,
            backgroundColor: AppColors.birNavyMuda,
            valueColor: const AlwaysStoppedAnimation(AppColors.kuningEmas),
            minHeight: 4,
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageCtrl,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _soal.length,
              itemBuilder: (_, i) => _buildSoalView(_soal[i]),
            ),
          ),
          _buildBottomNav(soal),
        ],
      ),
    );
  }

  Widget _buildSoalView(OfflineSoal soal) {
    // ── Tipe image_choice: pilih gambar (jawaban = URL gambar) ────────────────
    if (soal.isImageChoice) {
      return OfflineImageChoiceWidget(
        soal: soal,
        selectedUrl: _jawaban[soal.id],
        onSelected: (url) => setState(() => _jawaban[soal.id] = url),
      );
    }

    // ── Tipe multiple_choice, audio_question, video_question, dll. ────────────
    // Menampilkan header media (instruksi + stimulus) + pilihan teks A/B/C/D
    final pilihan = _jawaban[soal.id];
    final opsi = [
      if (soal.opsiA.isNotEmpty) ('A', soal.opsiA),
      if (soal.opsiB.isNotEmpty) ('B', soal.opsiB),
      if (soal.opsiC.isNotEmpty) ('C', soal.opsiC),
      if (soal.opsiD.isNotEmpty) ('D', soal.opsiD),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: instruksi + stimulus media + teks pertanyaan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: OfflineQuestionHeader(soal: soal),
          ),
          const SizedBox(height: 20),
          // Pilihan teks A/B/C/D
          ...opsi.map((o) {
            final (key, text) = o;
            final isSelected = pilihan == key;
            return GestureDetector(
              onTap: () => setState(() => _jawaban[soal.id] = key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.birNavy : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.birNavy : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: AppColors.birNavy.withAlpha(60), blurRadius: 8, offset: const Offset(0, 3))]
                      : [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 4)],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Colors.white.withAlpha(30) : AppColors.birNavyMuda,
                      ),
                      child: Center(
                        child: Text(
                          key,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.birNavy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle, color: Colors.white, size: 20),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBottomNav(OfflineSoal soal) {
    final answered = _jawaban.length;
    final isLast = _currentIndex == _soal.length - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                '$answered/${_soal.length} dijawab',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const Spacer(),
              if (_jawaban.containsKey(soal.id))
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.sukses, size: 16),
                    SizedBox(width: 4),
                    Text('Terjawab', style: TextStyle(color: AppColors.sukses, fontSize: 12)),
                  ],
                )
              else
                const Row(
                  children: [
                    Icon(Icons.radio_button_unchecked, color: AppColors.textMuted, size: 16),
                    SizedBox(width: 4),
                    Text('Belum dijawab', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (_currentIndex > 0)
                OutlinedButton.icon(
                  onPressed: () {
                    _pageCtrl.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
                    setState(() => _currentIndex--);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Sebelumnya'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.birNavy,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              const Spacer(),
              if (!isLast)
                ElevatedButton.icon(
                  onPressed: () {
                    _pageCtrl.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
                    setState(() => _currentIndex++);
                  },
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Selanjutnya'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.birNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _confirmSubmit,
                  icon: _isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send_rounded),
                  label: Text(_isSubmitting ? 'Mengirim...' : 'Kumpulkan Level'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sukses,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmSubmit() {
    final unanswered = _soal.length - _jawaban.length;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Kumpulkan Level ${widget.level.levelNumber}?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kamu telah menjawab ${_jawaban.length} dari ${_soal.length} soal.'),
            if (unanswered > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Perhatian: Masih ada $unanswered soal yang belum kamu jawab!',
                style: const TextStyle(color: AppColors.merahMarun, fontWeight: FontWeight.bold),
              ),
            ],
            const SizedBox(height: 12),
            const Text('Jawaban akan dikirim ke server guru untuk dinilai.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Periksa Kembali'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _submitLevel();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.sukses, foregroundColor: Colors.white),
            child: const Text('Ya, Kumpulkan'),
          ),
        ],
      ),
    );
  }
}
