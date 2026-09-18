import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/offline/offline_server_config.dart';
import '../../../core/theme/app_colors.dart';
import 'offline_result_page.dart';

/// Halaman ujian offline — menampilkan soal-soal dari server guru.
///
/// Fitur:
/// - Ambil soal via HTTP dari server guru
/// - Navigasi soal (prev/next) + indikator progress
/// - Countdown sisa waktu fase (dari validUntil)
/// - Auto-submit + warning 5 menit sebelum berakhir
/// - Poll status sesi setiap 60 detik (auto-keluar jika sesi ditutup guru)
class OfflineQuestionPage extends StatefulWidget {
  final String serverUrl;
  final String siswaId;
  final String namaLengkap;
  final String sesiId;
  final String faseUjian;
  final DateTime? validUntil;

  const OfflineQuestionPage({
    super.key,
    required this.serverUrl,
    required this.siswaId,
    required this.namaLengkap,
    required this.sesiId,
    required this.faseUjian,
    this.validUntil,
  });

  @override
  State<OfflineQuestionPage> createState() => _OfflineQuestionPageState();
}

class _OfflineQuestionPageState extends State<OfflineQuestionPage> {
  late final OfflineApiClient _client;
  final PageController _pageCtrl = PageController();

  List<OfflineSoal> _soal = [];
  final Map<String, String> _jawaban = {}; // soalId → pilihan
  int _currentIndex = 0;

  bool _isLoading   = true;
  bool _isSubmitting = false;
  bool _hasSubmitted = false;
  String? _error;

  // Countdown
  Timer? _countdownTimer;
  Timer? _pollTimer;
  int _sisaDetik    = 0;
  bool _warned5Min  = false;
  bool _warned1Min  = false;

  @override
  void initState() {
    super.initState();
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

  // ─── Data ───────────────────────────────────────────────────────────────

  Future<void> _fetchSoal() async {
    try {
      final soalList = await _client.getSoal();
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

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _sisaDetik--);

      // Warning 5 menit
      if (_sisaDetik == 300 && !_warned5Min) {
        _warned5Min = true;
        _showWarning('⚠️ Sisa 5 menit! Segera selesaikan jawaban.');
      }

      // Warning 1 menit
      if (_sisaDetik == 60 && !_warned1Min) {
        _warned1Min = true;
        _showWarning('🚨 Sisa 1 menit! Jawaban akan otomatis dikumpulkan.');
      }

      // Auto submit
      if (_sisaDetik <= 0) {
        t.cancel();
        _submitJawaban(forced: true);
      }
    });
  }

  void _startStatusPoll() {
    _pollTimer = Timer.periodic(const Duration(seconds: 60), (t) async {
      if (!mounted || _hasSubmitted) { t.cancel(); return; }
      try {
        final status = await _client.getStatus();
        if (!status.isActive && mounted) {
          t.cancel();
          _forceClose('Sesi ujian telah ditutup oleh guru.');
        }
      } catch (_) {
        // Ignore poll error — jaringan bisa tidak stabil sesaat
      }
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
    _submitJawaban(forced: true, forceMsg: msg);
  }

  // ─── Submit ──────────────────────────────────────────────────────────────

  Future<void> _submitJawaban({bool forced = false, String? forceMsg}) async {
    if (_isSubmitting || _hasSubmitted) return;
    setState(() => _isSubmitting = true);

    try {
      _countdownTimer?.cancel();
      _pollTimer?.cancel();

      await _client.submitJawaban(
        siswaId: widget.siswaId,
        sesiId:  widget.sesiId,
        jawaban: _jawaban,
      );

      _hasSubmitted = true;

      // Hapus data login offline — sesi selesai
      await OfflineServerConfig.clearLoginData();

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OfflineResultPage(
            namaLengkap:   widget.namaLengkap,
            faseUjian:     widget.faseUjian,
            totalSoal:     _soal.length,
            jumlahDijawab: _jawaban.length,
            isForced:      forced,
            forceMessage:  forceMsg,
          ),
        ),
      );
    } on OfflineApiException catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showWarning('Gagal kirim jawaban: ${e.message}');
        // Restart timer jika tidak forced
        if (!forced) _startCountdown();
      }
    } catch (e) {
      log('[OfflineQuestion] submit error: $e');
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.birNavy),
              SizedBox(height: 16),
              Text('Mengambil soal dari server guru...'),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ujian Offline'), backgroundColor: AppColors.birNavy, foregroundColor: Colors.white),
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
        appBar: AppBar(title: const Text('Ujian Offline'), backgroundColor: AppColors.birNavy, foregroundColor: Colors.white),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.quiz_outlined, size: 64, color: AppColors.textMuted),
              SizedBox(height: 16),
              Text('Belum ada soal tersedia.', style: TextStyle(color: AppColors.textMuted)),
            ],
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
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.faseUjian, style: const TextStyle(fontSize: 13, color: Colors.white70)),
            Text(
              'Soal ${_currentIndex + 1} dari ${_soal.length}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          // Countdown timer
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
                  Text(_formatCountdown(_sisaDetik), style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _soal.length,
            backgroundColor: AppColors.birNavyMuda,
            valueColor: const AlwaysStoppedAnimation(AppColors.kuningEmas),
            minHeight: 4,
          ),

          // Soal Content
          Expanded(
            child: PageView.builder(
              controller: _pageCtrl,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _soal.length,
              itemBuilder: (_, i) => _buildSoalView(_soal[i]),
            ),
          ),

          // Bottom Nav
          _buildBottomNav(soal),
        ],
      ),
    );
  }

  Widget _buildSoalView(OfflineSoal soal) {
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
          // Pertanyaan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Text(
              soal.pertanyaan,
              style: const TextStyle(fontSize: 17, height: 1.6, color: AppColors.birNavy, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 20),

          // Pilihan jawaban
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
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 12, offset: const Offset(0, -3))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress indicator
          Row(
            children: [
              Text('$answered/${_soal.length} dijawab', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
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
                const Text('Belum dijawab', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              // Tombol Prev
              if (_currentIndex > 0)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _currentIndex--);
                      _pageCtrl.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
                    },
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Sebelumnya'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              if (_currentIndex > 0) const SizedBox(width: 12),

              // Tombol Next atau Submit
              Expanded(
                flex: 2,
                child: _currentIndex < _soal.length - 1
                    ? ElevatedButton.icon(
                        onPressed: () {
                          setState(() => _currentIndex++);
                          _pageCtrl.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
                        },
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: const Text('Selanjutnya'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.birNavy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _showSubmitConfirmation,
                        icon: _isSubmitting
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.send, size: 18),
                        label: Text(_isSubmitting ? 'Mengirim...' : 'Kumpulkan Jawaban'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.kuningEmas,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSubmitConfirmation() {
    final belumDijawab = _soal.length - _jawaban.length;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Kumpulkan Jawaban?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${_jawaban.length} dari ${_soal.length} soal sudah dijawab.'),
            if (belumDijawab > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.kuningEmas.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: AppColors.kuningEmas, size: 18),
                    const SizedBox(width: 8),
                    Text('$belumDijawab soal belum dijawab.', style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            const Text('Setelah dikumpulkan, jawaban tidak bisa diubah lagi.', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _submitJawaban();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.birNavy, foregroundColor: Colors.white),
            child: const Text('Ya, Kumpulkan'),
          ),
        ],
      ),
    );
  }

  String _formatCountdown(int detik) {
    if (detik <= 0) return '00:00';
    final m = detik ~/ 60;
    final s = detik % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
