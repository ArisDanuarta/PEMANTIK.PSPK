import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';

final aktifSesiProvider = FutureProvider.autoDispose<SesiTableData?>((ref) async {
  final db = ref.watch(databaseProvider);
  try {
    return await (db.select(db.sesiTable)
          ..where((t) => t.status.equals('aktif'))
          ..limit(1))
        .getSingleOrNull();
  } catch (e) {
    log('[AktifSesiProvider] Error: $e');
    return null;
  }
});
