import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:flutter/foundation.dart';
import '../database/app_database.dart';
import 'routes/api_routes.dart';

class LocalServer {
  final AppDatabase db;
  HttpServer? _server;

  LocalServer(this.db);

  /// Menjalankan server pada port yang ditentukan (default 8080)
  Future<void> start({int port = 8080}) async {
    if (_server != null) {
      debugPrint('Server sudah berjalan di port ${_server!.port}');
      return;
    }

    try {
      final apiRoutes = ApiRoutes(db);

      // Pipeline middleware: tambah log request dan CORS
      final pipeline = Pipeline()
          .addMiddleware(logRequests())
          .addMiddleware(_corsMiddleware())
          .addHandler(apiRoutes.router.call);

      // Bind server ke IP Lokal WiFi (0.0.0.0 agar bisa diakses dari HP lain)
      _server = await io.serve(pipeline, InternetAddress.anyIPv4, port);
      debugPrint('Local server berjalan di http://${_server!.address.host}:${_server!.port}');
    } catch (e) {
      debugPrint('Gagal menjalankan local server: $e');
      rethrow;
    }
  }

  /// Mematikan server
  Future<void> stop() async {
    if (_server != null) {
      await _server!.close(force: true);
      _server = null;
      debugPrint('Local server dimatikan.');
    }
  }

  bool get isRunning => _server != null;
  int? get port => _server?.port;

  /// Mendapatkan alamat IP lokal perangkat (WiFi)
  Future<String?> getLocalIpAddress() async {
    try {
      final interfaces = await NetworkInterface.list(
          type: InternetAddressType.IPv4, includeLinkLocal: false);
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          // Abaikan localhost (127.0.0.1)
          if (addr.address != '127.0.0.1') {
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('Gagal mendapatkan IP Lokal: $e');
    }
    return null;
  }

  /// Middleware sederhana untuk menangani CORS jika ada preflight request
  Middleware _corsMiddleware() {
    return (Handler innerHandler) {
      return (Request request) async {
        if (request.method == 'OPTIONS') {
          return Response.ok('', headers: {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
            'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept',
          });
        }

        final response = await innerHandler(request);
        return response.change(headers: {
          'Access-Control-Allow-Origin': '*',
        });
      };
    };
  }
}
