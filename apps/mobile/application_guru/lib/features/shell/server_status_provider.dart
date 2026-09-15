import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'server_status_provider.g.dart';

/// Status server lokal sesi ujian offline.
enum ServerStatus { idle, active, stopped }

/// Notifier untuk status server lokal.
/// Digunakan oleh [MainShell] untuk menampilkan dot berdenyut di tab Sesi Ujian.
/// Akan di-update oleh [LocalServerService] di Tahap 6.
@riverpod
class ServerStatusNotifier extends _$ServerStatusNotifier {
  @override
  ServerStatus build() => ServerStatus.idle;

  void setActive() => state = ServerStatus.active;
  void setStopped() => state = ServerStatus.stopped;
  void setIdle() => state = ServerStatus.idle;
}

/// Helper getter
extension ServerStatusX on ServerStatus {
  bool get isActive => this == ServerStatus.active;
}
