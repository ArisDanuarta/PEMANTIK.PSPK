import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Widget header soal untuk mode ujian OFFLINE.
///
/// Menampilkan (sesuai konten soal):
///   1. Instruksi soal (box biru navy muda)
///   2. Stimulus media: gambar (BoxFit.contain), video (AspectRatio asli),
///      atau audio (player bar play/pause + slider)
///   3. Teks pertanyaan soal
///
/// URL media berasal dari [OfflineSoal.questionImageUrl], [questionAudioUrl],
/// dan [questionVideoUrl] yang sudah di-rewrite ke server lokal guru
/// (`http://<ip-guru>:8080/api/media/<filename>`) oleh Tahap 2.
/// HP siswa mengunduh file langsung via WiFi lokal — tanpa internet sama sekali.
class OfflineQuestionHeader extends StatefulWidget {
  final OfflineSoal soal;

  const OfflineQuestionHeader({super.key, required this.soal});

  @override
  State<OfflineQuestionHeader> createState() => _OfflineQuestionHeaderState();
}

class _OfflineQuestionHeaderState extends State<OfflineQuestionHeader> {
  // Audio
  AudioPlayer? _audioPlayer;
  bool _isAudioPlaying = false;
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;

  // Video
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _hasVideoError = false;

  @override
  void initState() {
    super.initState();
    _initMedia();
  }

  void _initMedia() {
    if (widget.soal.hasVideo) {
      _initVideo(widget.soal.questionVideoUrl!);
    } else if (widget.soal.hasAudio) {
      _initAudio(widget.soal.questionAudioUrl!);
    }
  }

  Future<void> _initVideo(String url) async {
    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(url));
      await _videoController!.initialize();
      if (mounted) setState(() => _isVideoInitialized = true);
    } catch (_) {
      if (mounted) setState(() => _hasVideoError = true);
    }
  }

  Future<void> _initAudio(String url) async {
    _audioPlayer = AudioPlayer();
    _audioPlayer!.setReleaseMode(ReleaseMode.stop);

    try {
      await _audioPlayer!.setSource(UrlSource(url));
    } catch (_) {
      // Tetap lanjut — tombol play akan mencoba ulang
    }

    _audioPlayer!.onDurationChanged.listen((d) {
      if (mounted) setState(() => _audioDuration = d);
    });
    _audioPlayer!.onPositionChanged.listen((p) {
      if (mounted) setState(() => _audioPosition = p);
    });
    _audioPlayer!.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isAudioPlaying = false;
          _audioPosition = Duration.zero;
        });
      }
    });
  }

  Future<void> _toggleAudio() async {
    if (_audioPlayer == null) return;
    if (_isAudioPlaying) {
      await _audioPlayer!.pause();
    } else {
      await _audioPlayer!.resume();
    }
    if (mounted) setState(() => _isAudioPlaying = !_isAudioPlaying);
  }

  void _toggleVideo() {
    if (_videoController == null || !_isVideoInitialized) return;
    setState(() {
      _videoController!.value.isPlaying
          ? _videoController!.pause()
          : _videoController!.play();
    });
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final soal = widget.soal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Instruksi ──────────────────────────────────────────────────────
        if (soal.hasInstruction) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.birNavy.withAlpha(13),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.birNavy.withAlpha(26)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: AppColors.birNavy),
                    const SizedBox(width: 6),
                    Text(
                      'Instruksi',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.birNavy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  soal.instruction!,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // ── Media Stimulus ─────────────────────────────────────────────────
        if (soal.hasVideo) ...[
          _buildVideoPlayer(),
          const SizedBox(height: 16),
        ] else if (soal.hasAudio) ...[
          _buildAudioPlayer(),
          const SizedBox(height: 16),
        ] else if (soal.hasImage) ...[
          _buildImage(),
          const SizedBox(height: 16),
        ],

        // ── Teks Pertanyaan ────────────────────────────────────────────────
        if (soal.pertanyaan.isNotEmpty) ...[
          Text(soal.pertanyaan, style: AppTextStyles.questionText),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  // ── Video Player ──────────────────────────────────────────────────────────

  Widget _buildVideoPlayer() {
    if (_hasVideoError) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.videocam_off, color: AppColors.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Video tidak dapat diputar. Cek koneksi ke HP guru.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onErrorContainer),
              ),
            ),
          ],
        ),
      );
    }

    if (!_isVideoInitialized) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: AppColors.birNavyMuda,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.birNavy),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        // Gunakan aspek rasio asli video (portrait 9:16 atau landscape 16:9)
        aspectRatio: _videoController!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_videoController!),
            GestureDetector(
              onTap: _toggleVideo,
              child: AnimatedOpacity(
                opacity: _videoController!.value.isPlaying ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  color: Colors.black38,
                  child: const Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      color: Colors.white,
                      size: 56,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Audio Player ──────────────────────────────────────────────────────────

  Widget _buildAudioPlayer() {
    return GestureDetector(
      onTap: _toggleAudio,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: _isAudioPlaying ? AppColors.birNavy : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.birNavy, width: 2),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isAudioPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                  color: _isAudioPlaying ? Colors.white : AppColors.birNavy,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  _isAudioPlaying ? 'Jeda Suara' : 'Putar Suara',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: _isAudioPlaying ? Colors.white : AppColors.birNavy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (_audioDuration.inMilliseconds > 0) ...[
              const SizedBox(height: 12),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4.0,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 14.0),
                  activeTrackColor: _isAudioPlaying ? Colors.white : AppColors.birNavy,
                  inactiveTrackColor: _isAudioPlaying
                      ? Colors.white38
                      : AppColors.birNavy.withAlpha(77),
                  thumbColor: _isAudioPlaying ? Colors.white : AppColors.birNavy,
                ),
                child: Slider(
                  min: 0.0,
                  max: _audioDuration.inMilliseconds.toDouble(),
                  value: _audioPosition.inMilliseconds
                      .toDouble()
                      .clamp(0.0, _audioDuration.inMilliseconds.toDouble()),
                  onChanged: (value) {
                    _audioPlayer?.seek(Duration(milliseconds: value.toInt()));
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Image Stimulus ────────────────────────────────────────────────────────

  Widget _buildImage() {
    return ConstrainedBox(
      constraints: BoxConstraints(
        // Batasi tinggi maksimal 45% tinggi layar agar tidak menyita seluruh layar
        maxHeight: MediaQuery.of(context).size.height * 0.45,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CachedNetworkImage(
          imageUrl: widget.soal.questionImageUrl!,
          width: double.infinity,
          // BoxFit.contain menjaga rasio & resolusi asli — tidak crop, tidak stretch
          fit: BoxFit.contain,
          placeholder: (context, url) => Container(
            height: 160,
            color: AppColors.birNavyMuda,
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.birNavy),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.broken_image_outlined, size: 40, color: AppColors.onSurfaceVariant),
                  SizedBox(height: 8),
                  Text('Gambar tidak dapat dimuat', style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
