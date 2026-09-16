import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/supabase/supabase_client.dart';
import 'siswa_state.dart';

class SiswaRiwayatPage extends StatefulWidget {
  final SiswaModel siswa;

  const SiswaRiwayatPage({super.key, required this.siswa});

  @override
  State<SiswaRiwayatPage> createState() => _SiswaRiwayatPageState();
}

class _SiswaRiwayatPageState extends State<SiswaRiwayatPage> {
  late Future<List<Map<String, dynamic>>> _riwayatFuture;

  @override
  void initState() {
    super.initState();
    _riwayatFuture = _fetchRiwayat();
  }

  Future<List<Map<String, dynamic>>> _fetchRiwayat() async {
    try {
      final res = await SupabaseConfig.client
          .from('assessment_sessions')
          .select('score, completed_at, phase')
          .eq('student_id', widget.siswa.id)
          .eq('status', 'completed')
          .order('completed_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Ujian Siswa'),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: widget.siswa.jenisKelamin == 'L' 
                          ? AppColors.birTeal.withValues(alpha: 0.1)
                          : AppColors.kuningEmas.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        _getInitials(widget.siswa.namaLengkap),
                        style: AppTextStyles.heading1.copyWith(
                          color: widget.siswa.jenisKelamin == 'L' ? AppColors.birTeal : AppColors.kuningEmas,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.siswa.namaLengkap,
                    style: AppTextStyles.heading2,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'NISN: ${widget.siswa.nisn} • ${widget.siswa.kelasNama}',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Riwayat Nilai',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _riwayatFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final data = snapshot.data ?? [];
                
                if (data.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('Belum ada riwayat ujian.', style: TextStyle(color: AppColors.textMuted)),
                    ),
                  );
                }

                return Column(
                  children: data.map((item) {
                    final phase = item['phase']?.toString() ?? 'Asesmen';
                    final scoreNum = item['score'];
                    final score = scoreNum is num ? scoreNum.toDouble() : 0.0;
                    final completedAt = item['completed_at'] != null 
                        ? DateTime.parse(item['completed_at'].toString()) 
                        : DateTime.now();

                    return _buildRiwayatCard(phase, score, completedAt);
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length > 1 ? 2 : 1).toUpperCase();
  }

  Widget _buildRiwayatCard(String paket, double skor, DateTime tanggal) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(paket, style: AppTextStyles.labelLarge),
                const SizedBox(height: 4),
                Text(
                  '${tanggal.day}/${tanggal.month}/${tanggal.year}',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _getScoreColor(skor).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                skor.toString(),
                style: AppTextStyles.heading3.copyWith(
                  color: _getScoreColor(skor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(double skor) {
    if (skor >= 80) return AppColors.sukses;
    if (skor >= 60) return AppColors.jingga;
    return AppColors.merahMarun;
  }
}
