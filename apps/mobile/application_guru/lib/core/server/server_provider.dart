import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'local_server.dart';

final localServerProvider = Provider<LocalServer>((ref) {
  final db = ref.watch(databaseProvider);
  final server = LocalServer(db);
  
  ref.onDispose(() {
    server.stop();
  });
  
  return server;
});

class ServerStateNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle(bool isRunning) {
    state = isRunning;
  }
}

final serverStateProvider = NotifierProvider<ServerStateNotifier, bool>(() {
  return ServerStateNotifier();
});
final serverIpProvider = FutureProvider<String?>((ref) async {
  final server = ref.watch(localServerProvider);
  return await server.getLocalIpAddress();
});
