import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';

class AktifSesiNotifier extends Notifier<AsyncValue<SesiTableData?>> {
  @override
  AsyncValue<SesiTableData?> build() {
    _loadInitial();
    return const AsyncValue.loading();
  }

  Future<void> _loadInitial() async {
    // Delay 500ms untuk membiarkan animasi transisi UI tab selesai.
    // Ini mencegah deadlock MethodChannel native sqflite pada beberapa device Android.
    await Future.delayed(const Duration(milliseconds: 500));
    
    final db = ref.read(databaseProvider);
    try {
      final sesi =
          await (db.select(db.sesiTable)
                ..where((t) => t.status.equals('aktif'))
                ..limit(1))
              .getSingleOrNull();
      state = AsyncValue.data(sesi);
    } catch (e) {
      log('[AktifSesiNotifier] Error: $e');
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  void setSesi(SesiTableData? sesi) {
    state = AsyncValue.data(sesi);
  }

  void clearSesi() {
    state = const AsyncValue.data(null);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    await _loadInitial();
  }
}

final aktifSesiProvider =
    NotifierProvider<AktifSesiNotifier, AsyncValue<SesiTableData?>>(
      () => AktifSesiNotifier(),
    );
