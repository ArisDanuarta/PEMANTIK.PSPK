import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final offlineMediaDownloaderProvider = Provider<OfflineMediaDownloader>((ref) {
  return OfflineMediaDownloader();
});

/// Layanan untuk mengunduh seluruh aset fisik media (gambar, audio, video)
/// dari soal-soal asesmen ke penyimpanan lokal HP Guru.
class OfflineMediaDownloader {
  final Dio _dio;

  OfflineMediaDownloader({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 45),
              ),
            );

  /// Direktori penyimpanan file media offline di perangkat guru.
  Future<Directory> getMediaDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory(p.join(docsDir.path, 'offline_media'));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    return mediaDir;
  }

  /// Menghasilkan nama file lokal unik berbasis hash MD5 dari remote URL.
  String getFileNameForUrl(String url) {
    final uri = Uri.tryParse(url);
    String ext = '';
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final last = uri.pathSegments.last;
      if (last.contains('.')) {
        ext = p.extension(last);
      }
    }

    if (ext.isEmpty || ext.length > 5) {
      final lower = url.toLowerCase();
      if (lower.contains('.png')) {
        ext = '.png';
      } else if (lower.contains('.jpg') || lower.contains('.jpeg')) {
        ext = '.jpg';
      } else if (lower.contains('.gif')) {
        ext = '.gif';
      } else if (lower.contains('.webp')) {
        ext = '.webp';
      } else if (lower.contains('.mp4')) {
        ext = '.mp4';
      } else if (lower.contains('.mov')) {
        ext = '.mov';
      } else if (lower.contains('.mp3')) {
        ext = '.mp3';
      } else if (lower.contains('.wav')) {
        ext = '.wav';
      } else if (lower.contains('.m4a')) {
        ext = '.m4a';
      } else if (lower.contains('.ogg')) {
        ext = '.ogg';
      } else {
        ext = '.bin';
      }
    }

    final hash = md5.convert(utf8.encode(url)).toString();
    return '$hash$ext';
  }

  /// Ekstraksi seluruh URL media (gambar stimulus, video, audio, dan pilihan gambar) dari 1 butir soal.
  Set<String> extractMediaUrls(Map<String, dynamic> question) {
    final urls = <String>{};

    void addIfValid(dynamic val) {
      if (val is String && (val.startsWith('http://') || val.startsWith('https://'))) {
        final lower = val.toLowerCase();
        // Stream URL pihak ketiga (YouTube/Vimeo) tidak bisa di-download sebagai file statis
        if (!lower.contains('youtube.com') && !lower.contains('youtu.be') && !lower.contains('vimeo.com')) {
          urls.add(val.trim());
        }
      }
    }

    // 1. Media stimulus soal
    addIfValid(question['question_image_url']);
    addIfValid(question['image_url']);
    addIfValid(question['question_audio_url']);
    addIfValid(question['audio_url']);
    addIfValid(question['question_video_url']);
    addIfValid(question['video_url']);

    // 2. Media di dalam options (image_choice, drag_drop, dll.)
    final options = question['options'];
    _extractUrlsRecursively(options, addIfValid);

    return urls;
  }

  void _extractUrlsRecursively(dynamic obj, void Function(dynamic) addIfValid) {
    if (obj == null) return;
    if (obj is String) {
      if (obj.startsWith('[') || obj.startsWith('{')) {
        try {
          final decoded = jsonDecode(obj);
          _extractUrlsRecursively(decoded, addIfValid);
        } catch (_) {
          addIfValid(obj);
        }
      } else {
        addIfValid(obj);
      }
    } else if (obj is List) {
      for (final item in obj) {
        _extractUrlsRecursively(item, addIfValid);
      }
    } else if (obj is Map) {
      for (final entry in obj.entries) {
        final keyLower = entry.key.toString().toLowerCase();
        if (keyLower.contains('url') ||
            keyLower.contains('image') ||
            keyLower.contains('audio') ||
            keyLower.contains('video')) {
          addIfValid(entry.value);
        } else {
          _extractUrlsRecursively(entry.value, addIfValid);
        }
      }
    }
  }

  /// Unduh seluruh file media unik dan kembalikan Map {remoteUrl: localFilename}.
  Future<Map<String, String>> downloadMediaFiles({
    required Set<String> urls,
    void Function(int current, int total, String currentUrl)? onProgress,
  }) async {
    final mediaDir = await getMediaDirectory();
    final urlToFilename = <String, String>{};

    int current = 0;
    final total = urls.length;

    for (final url in urls) {
      current++;
      final filename = getFileNameForUrl(url);
      urlToFilename[url] = filename;
      final file = File(p.join(mediaDir.path, filename));

      onProgress?.call(current, total, url);

      // Jika file sudah ada dan ukurannya > 0, lewatkan (hemat kuota & waktu)
      if (await file.exists() && (await file.length()) > 0) {
        continue;
      }

      try {
        await _dio.download(
          url,
          file.path,
          options: Options(
            responseType: ResponseType.bytes,
            followRedirects: true,
          ),
        );
      } catch (e) {
        log('[OfflineMediaDownloader] Gagal mengunduh aset $url: $e');
        // Hapus file corrupt/parsial jika ada
        if (await file.exists()) {
          try {
            await file.delete();
          } catch (_) {}
        }
      }
    }

    return urlToFilename;
  }
}
