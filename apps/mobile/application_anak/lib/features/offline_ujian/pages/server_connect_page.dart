import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/offline/offline_server_config.dart';
import '../../../core/theme/app_colors.dart';
import 'offline_login_page.dart';

/// Halaman untuk terhubung ke server guru.
/// Siswa bisa scan QR code dari layar guru atau masukkan URL manual.
class ServerConnectPage extends StatefulWidget {
  const ServerConnectPage({super.key});

  @override
  State<ServerConnectPage> createState() => _ServerConnectPageState();
}

class _ServerConnectPageState extends State<ServerConnectPage> {
  final MobileScannerController _scanCtrl = MobileScannerController();
  final TextEditingController _urlCtrl    = TextEditingController();

  bool _isScanning   = true;
  bool _isConnecting = false;
  String? _error;
  bool _scanPaused   = false;

  @override
  void dispose() {
    _scanCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _connectToServer(String url) async {
    if (_isConnecting) return;
    setState(() {
      _isConnecting = true;
      _error = null;
    });

    try {
      // Normalisasi URL — pastikan tidak ada trailing slash
      final cleanUrl = url.trim().replaceAll(RegExp(r'/$'), '');

      final client = OfflineApiClient(serverUrl: cleanUrl, timeout: const Duration(seconds: 8));

      // 1. Ping dulu untuk cek konektivitas
      final isReachable = await client.ping();
      if (!isReachable) {
        throw const OfflineApiException(
          'Server guru tidak bisa dijangkau. Pastikan HP terhubung ke WiFi yang sama.',
        );
      }

      // 2. Cek status sesi
      final status = await client.getStatus();
      if (!status.isActive) {
        throw OfflineApiException(
          status.message ?? 'Tidak ada sesi ujian aktif di server guru.',
        );
      }

      // 3. Simpan URL server
      await OfflineServerConfig.saveServerUrl(cleanUrl);

      if (!mounted) return;

      // 4. Navigasi ke halaman login
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OfflineLoginPage(
            serverUrl: cleanUrl,
            faseUjian: status.faseUjian ?? 'Sesi Ujian',
            sesiId:    status.sesiId ?? '',
            validUntil: status.validUntil,
          ),
        ),
      );
    } on OfflineApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
        _scanPaused = false; // izinkan scan ulang
      }
    } catch (e) {
      log('[ServerConnect] Error: $e');
      if (mounted) {
        setState(() => _error = 'Terjadi kesalahan: $e');
        _scanPaused = false;
      }
    } finally {
      if (mounted) setState(() => _isConnecting = false);
    }
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (_scanPaused || _isConnecting) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    final value = barcode!.rawValue!;
    // Hanya proses URL http://
    if (!value.startsWith('http://') && !value.startsWith('https://')) return;

    setState(() => _scanPaused = true);
    _urlCtrl.text = value;
    _connectToServer(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Sambungkan ke Server Guru', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: Icon(_isScanning ? Icons.keyboard : Icons.qr_code_scanner, color: Colors.white),
            onPressed: () => setState(() {
              _isScanning = !_isScanning;
              _error = null;
            }),
          ),
        ],
      ),
      body: _isScanning ? _buildScanner() : _buildManualInput(),
    );
  }

  Widget _buildScanner() {
    return Stack(
      children: [
        // QR Camera View
        MobileScanner(
          controller: _scanCtrl,
          onDetect: _onBarcodeDetected,
        ),

        // Overlay frame
        Center(
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.kuningEmas, width: 3),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        // Status overlay di bawah
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black87, Colors.transparent],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isConnecting) ...[
                  const CircularProgressIndicator(color: AppColors.kuningEmas),
                  const SizedBox(height: 12),
                  const Text('Menghubungkan ke server...', style: TextStyle(color: Colors.white)),
                ] else if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.merahMarun.withAlpha(220),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!, style: const TextStyle(color: Colors.white, fontSize: 13))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => setState(() { _error = null; _scanPaused = false; }),
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    label: const Text('Scan Ulang', style: TextStyle(color: Colors.white)),
                  ),
                ] else
                  const Text(
                    'Arahkan kamera ke QR Code di layar guru',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => setState(() => _isScanning = false),
                  child: const Text(
                    'Masukkan URL Manual',
                    style: TextStyle(color: AppColors.kuningEmas, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualInput() {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          // Ilustrasi
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.birNavyMuda,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi, size: 48, color: AppColors.birNavy),
                SizedBox(height: 8),
                Text('Masukkan Alamat Server Guru', style: TextStyle(color: AppColors.birNavy, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Masukkan URL yang terlihat di halaman sesi ujian guru.\nContoh: http://192.168.1.5:8080',
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _urlCtrl,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: 'URL Server Guru',
              hintText: 'http://192.168.x.x:8080',
              prefixIcon: const Icon(Icons.link),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.merahMarun.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.merahMarun),
              ),
              child: Text(_error!, style: const TextStyle(color: AppColors.merahMarun, fontSize: 13)),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _isConnecting
                ? null
                : () {
                    final url = _urlCtrl.text.trim();
                    if (url.isEmpty) {
                      setState(() => _error = 'URL tidak boleh kosong.');
                      return;
                    }
                    _connectToServer(url);
                  },
            icon: _isConnecting
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.login),
            label: Text(_isConnecting ? 'Menghubungkan...' : 'Hubungkan'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.birNavy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => setState(() { _isScanning = true; _error = null; }),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan QR Code'),
          ),
        ],
      ),
    );
  }
}
