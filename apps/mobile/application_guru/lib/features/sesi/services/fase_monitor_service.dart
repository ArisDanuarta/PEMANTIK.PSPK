import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/server/server_provider.dart';
import '../../shell/server_status_provider.dart';
import '../aktif_sesi_provider.dart';

/// Service untuk memantau waktu sesi ujian (validUntil) secara background.
/// Jika waktu habis, sesi akan ditutup secara otomatis, dan Local Server dimatikan.
class FaseMonitorService {
  final AppDatabase db;
  final Ref ref;

  Timer? _timer;
  bool _isWarned5Min = false;

  FaseMonitorService(this.db, this.ref);

  void startMonitoring() {
    _stopTimer();
    _isWarned5Min = false;

    // Cek setiap 10 detik
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      await _checkSesiStatus();
    });
    
    log('[FaseMonitor] Monitoring dimulai...');
    
    // Langsung cek saat pertama kali start
    _checkSesiStatus();
  }

  void stopMonitoring() {
    _stopTimer();
    log('[FaseMonitor] Monitoring dihentikan.');
  }

  void _stopTimer() {
    if (_timer != null && _timer!.isActive) {
      _timer!.cancel();
    }
  }

  Future<void> _checkSesiStatus() async {
    try {
      final sesiAktif = await db.getAktifSesi();

      // Jika tidak ada sesi aktif (mungkin di-clear/tutup), stop monitoring
      if (sesiAktif == null) {
        stopMonitoring();
        return;
      }

      final validUntil = sesiAktif.validUntil;
      if (validUntil == null) {
        // Tidak ada limit waktu, aman
        return;
      }

      final now = DateTime.now();
      final diff = validUntil.difference(now);

      // Warning 5 Menit
      if (diff.inSeconds <= 300 && diff.inSeconds > 0 && !_isWarned5Min) {
        _isWarned5Min = true;
        _showSnackbar('⚠️ Waktu ujian sisa 5 menit lagi.', Colors.orange.shade700);
      }

      // Sesi Berakhir
      if (now.isAfter(validUntil)) {
        log('[FaseMonitor] Waktu habis. Auto-close sesi ${sesiAktif.id}');
        stopMonitoring();
        
        // 1. Matikan Server
        final server = ref.read(localServerProvider);
        await server.stop();
        ref.read(serverStatusProvider.notifier).setStopped();
        
        // 2. Tutup Sesi di DB
        await db.tutupSesi(sesiAktif.id);
        
        // 3. Update UI
        ref.read(aktifSesiProvider.notifier).refresh();

        _showSnackbar('🚨 Sesi ujian telah ditutup otomatis karena batas waktu berakhir.', Colors.red.shade700);
      }

    } catch (e) {
      log('[FaseMonitor] Error: $e');
    }
  }

  void _showSnackbar(String message, Color bgColor) {
    // ScaffoldMessenger menggunakan root context yang bisa dipanggil global jika memakai key, 
    // namun kita tidak memiliki navigatorKey global di sini. 
    // Sebagai alternatif, kita sediakan GlobalKey untuk ScaffoldMessenger jika dibutuhkan,
    // atau gunakan metode print logs (untuk sekarang logs dulu sampai kita pasang di UI).
    log('NOTIFIKASI GURU: $message');
    // Implementasi Snackbar akan di-handle dengan notifikasi stream atau global key.
    ref.read(monitorNotificationProvider.notifier).notify(message, bgColor);
  }
}

// Provider untuk fase monitor service
final faseMonitorServiceProvider = Provider<FaseMonitorService>((ref) {
  final db = ref.watch(databaseProvider);
  final service = FaseMonitorService(db, ref);
  
  ref.onDispose(() {
    service.stopMonitoring();
  });
  
  return service;
});

// State Notifier untuk notifikasi UI
class MonitorNotification {
  final String message;
  final Color backgroundColor;
  final DateTime timestamp;

  MonitorNotification(this.message, this.backgroundColor) : timestamp = DateTime.now();
}

class MonitorNotificationNotifier extends Notifier<MonitorNotification?> {
  @override
  MonitorNotification? build() => null;

  void notify(String message, Color bgColor) {
    state = MonitorNotification(message, bgColor);
  }
  
  void clear() {
    state = null;
  }
}

final monitorNotificationProvider = NotifierProvider<MonitorNotificationNotifier, MonitorNotification?>(() {
  return MonitorNotificationNotifier();
});
