import 'dart:developer';
import 'package:flutter/material.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/offline/offline_server_config.dart';
import '../../../core/theme/app_colors.dart';
import 'offline_dashboard_page.dart';

/// Halaman login offline — siswa masukkan username (NISN) dan PIN
/// yang sudah disiapkan guru saat download data.
class OfflineLoginPage extends StatefulWidget {
  final String serverUrl;
  final String faseUjian;
  final String sesiId;
  final DateTime? validUntil;

  const OfflineLoginPage({
    super.key,
    required this.serverUrl,
    required this.faseUjian,
    required this.sesiId,
    this.validUntil,
  });

  @override
  State<OfflineLoginPage> createState() => _OfflineLoginPageState();
}

class _OfflineLoginPageState extends State<OfflineLoginPage> {
  final _formKey     = GlobalKey<FormState>();
  final _userCtrl    = TextEditingController();
  final _pinCtrl     = TextEditingController();
  bool _isPinVisible = false;
  bool _isLoading    = false;
  String? _error;

  @override
  void dispose() {
    _userCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _error = null; });

    try {
      final client = OfflineApiClient(serverUrl: widget.serverUrl);
      final result = await client.login(
        username: _userCtrl.text.trim(),
        pin: _pinCtrl.text.trim(),
      );

      final schoolId = result['schoolId']?.toString();

      // Simpan data login ke secure storage
      await OfflineServerConfig.saveLoginData(
        siswaId:     result['siswaId']?.toString() ?? '',
        namaLengkap: result['namaLengkap']?.toString() ?? '',
        sesiId:      result['sesiId']?.toString() ?? widget.sesiId,
        faseUjian:   result['faseUjian']?.toString() ?? widget.faseUjian,
        schoolId:    schoolId,
      );

      log('[OfflineLogin] Login berhasil: ${result['namaLengkap']}');

      if (!mounted) return;

      // Navigasi ke Dashboard Offline Siswa
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OfflineDashboardPage(
            serverUrl:   widget.serverUrl,
            siswaId:     result['siswaId']?.toString() ?? '',
            namaLengkap: result['namaLengkap']?.toString() ?? '',
            sesiId:      result['sesiId']?.toString() ?? widget.sesiId,
            faseUjian:   result['faseUjian']?.toString() ?? widget.faseUjian,
            schoolId:    schoolId,
            validUntil:  widget.validUntil,
          ),
        ),
      );
    } on OfflineApiException catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = e.message; });
    } catch (e) {
      log('[OfflineLogin] Error: $e');
      if (mounted) setState(() { _isLoading = false; _error = 'Terjadi kesalahan: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Login Ujian Offline'),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Info Fase
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.birNavy, Color(0xFF1A4A7A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.school, color: Colors.white, size: 40),
                    const SizedBox(height: 8),
                    Text(
                      widget.faseUjian,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sesi Ujian Offline',
                      style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 13),
                    ),
                    if (widget.validUntil != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(30),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Berakhir: ${_formatTime(widget.validUntil!)}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Form Login
              const Text(
                'Gunakan username dan PIN dari kartu yang diberikan guru.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),

              // Username
              TextFormField(
                controller: _userCtrl,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Username / NISN',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Username wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // PIN
              TextFormField(
                controller: _pinCtrl,
                obscureText: !_isPinVisible,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _login(),
                decoration: InputDecoration(
                  labelText: 'PIN',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_isPinVisible ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _isPinVisible = !_isPinVisible),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'PIN wajib diisi' : null,
              ),

              // Error
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.merahMarun.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.merahMarun),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.merahMarun, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_error!, style: const TextStyle(color: AppColors.merahMarun, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // Tombol Login
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.birNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('Masuk ke Ujian', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),

              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Terhubung ke: ${widget.serverUrl}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m ${local.day}/${local.month}/${local.year}';
  }
}
