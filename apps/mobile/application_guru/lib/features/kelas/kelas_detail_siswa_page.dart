import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/loading_spinner.dart';
import '../../shared/widgets/empty_state.dart';
import '../siswa/siswa_provider.dart';
import '../siswa/siswa_state.dart';
import '../siswa/siswa_riwayat_page.dart';
import 'kelas_state.dart';

/// Provider untuk mengambil data PIN offline siswa per kelas dari SQLite lokal
final offlineSiswaPinsProvider = FutureProvider.family<Map<String, String>, String>((ref, kelasId) async {
  final db = ref.watch(databaseProvider);
  // Pastikan semua data siswa offline menggunakan PIN standar '123456'
  await db.customUpdate("UPDATE siswa_offline SET pin = '123456' WHERE pin != '123456'");
  
  // Sinkronkan username asli dari siswaState jika sudah tersedia
  final siswaState = ref.watch(siswaProvider);
  for (var s in siswaState.semuaSiswa) {
    if (s.kelasId == kelasId && s.username != null && s.username!.isNotEmpty && s.username != 'null') {
      await db.customUpdate("UPDATE siswa_offline SET username = '${s.username}' WHERE id = '${s.id}' AND username != '${s.username}'");
    }
  }

  final rows = await (db.select(db.siswaOfflineTable)..where((s) => s.kelasId.equals(kelasId))).get();
  return {for (var r in rows) r.id: r.pin};
});

class KelasDetailSiswaPage extends ConsumerStatefulWidget {
  final KelasModel kelas;

  const KelasDetailSiswaPage({super.key, required this.kelas});

  @override
  ConsumerState<KelasDetailSiswaPage> createState() => _KelasDetailSiswaPageState();
}

class _KelasDetailSiswaPageState extends ConsumerState<KelasDetailSiswaPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final siswaState = ref.watch(siswaProvider);
    final offlinePinsAsync = ref.watch(offlineSiswaPinsProvider(widget.kelas.id));

    // Filter siswa yang termasuk ke dalam kelas ini
    final classStudents = siswaState.semuaSiswa
        .where((s) => s.kelasId == widget.kelas.id)
        .where((s) {
          if (_searchQuery.isEmpty) return true;
          final q = _searchQuery.toLowerCase();
          return s.namaLengkap.toLowerCase().contains(q) || s.nisn.contains(q);
        })
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.kelas.nama),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Muat Ulang',
            onPressed: () {
              ref.read(siswaProvider.notifier).refresh();
              ref.invalidate(offlineSiswaPinsProvider(widget.kelas.id));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Info Kelas & Status Akun Offline
          _buildClassHeader(offlinePinsAsync),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Cari nama siswa atau NISN...',
                prefixIcon: const Icon(Icons.search, color: AppColors.birNavy),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),

          // Daftar Siswa
          Expanded(
            child: _buildStudentList(siswaState, classStudents, offlinePinsAsync),
          ),
        ],
      ),
    );
  }

  Widget _buildClassHeader(AsyncValue<Map<String, String>> offlinePinsAsync) {
    final offlineCount = offlinePinsAsync.value?.length ?? 0;
    final isDownloaded = offlineCount > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDownloaded ? AppColors.sukses.withAlpha(100) : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.birNavyMuda,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.groups_rounded, color: AppColors.birNavy, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.kelas.nama,
                      style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.kelas.jumlahSiswa} Siswa Terdaftar',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDownloaded ? AppColors.suksesContainer : AppColors.peringatanContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDownloaded ? Icons.check_circle_rounded : Icons.cloud_download_outlined,
                      size: 14,
                      color: isDownloaded ? AppColors.sukses : AppColors.peringatan,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isDownloaded ? 'Siap Offline' : 'Belum Terunduh',
                      style: TextStyle(
                        color: isDownloaded ? AppColors.sukses : AppColors.peringatan,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 10),
          if (isDownloaded) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.suksesContainer,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.sukses.withAlpha(80)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.key_rounded, size: 16, color: AppColors.sukses),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(fontSize: 12, color: AppColors.sukses),
                        children: [
                          TextSpan(text: 'PIN Ujian Standar: '),
                          TextSpan(
                            text: '123456',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          TextSpan(text: ' (Seragam untuk seluruh siswa)'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '✓ Akun login offline untuk $offlineCount siswa telah tersedia di perangkat. Siswa login menggunakan Username & PIN 123456.',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.sukses,
              ),
            ),
          ] else ...[
            const Text(
              'ℹ️ Data akun login siswa belum diunduh ke HP ini. Pilih kelas ini di tab Kelas dan klik tombol unduh akun siswa agar siswa dapat login secara offline.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStudentList(
    SiswaState siswaState,
    List<SiswaModel> students,
    AsyncValue<Map<String, String>> offlinePinsAsync,
  ) {
    if (siswaState.isLoading && students.isEmpty) {
      return const Center(child: LoadingSpinner());
    }

    if (siswaState.error != null && students.isEmpty) {
      return Center(
        child: EmptyState(
          emoji: '⚠️',
          title: 'Gagal Memuat Data Siswa',
          description: siswaState.error!,
          actionLabel: 'Coba Lagi',
          onAction: () => ref.read(siswaProvider.notifier).refresh(),
        ),
      );
    }

    if (students.isEmpty) {
      return Center(
        child: EmptyState(
          emoji: '🔍',
          title: 'Tidak Ada Siswa',
          description: _searchQuery.isNotEmpty
              ? 'Tidak ditemukan siswa dengan kata kunci "$_searchQuery".'
              : 'Belum ada siswa yang terdaftar pada kelas ini.',
        ),
      );
    }

    final pinMap = offlinePinsAsync.value ?? {};

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: students.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final s = students[index];
        final pin = pinMap[s.id];
        final isFemale = s.jenisKelamin.toUpperCase() == 'P';

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(4),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SiswaRiwayatPage(siswa: s),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    // Avatar Siswa
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: isFemale
                          ? AppColors.kuningMuda.withAlpha(50)
                          : AppColors.birNavyMuda,
                      child: Text(
                        s.namaLengkap.isNotEmpty ? s.namaLengkap[0].toUpperCase() : 'S',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isFemale ? AppColors.jingga : AppColors.birNavy,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Info Siswa & NISN
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.namaLengkap,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.birNavy,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                'Username: ${s.displayUsername}',
                                style: const TextStyle(fontSize: 12, color: AppColors.birNavy, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: s.displayUsername));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Username ${s.namaLengkap} disalin: ${s.displayUsername}'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                                child: const Icon(Icons.copy_rounded, size: 13, color: AppColors.birNavy),
                              ),
                            ],
                          ),
                          if (s.nisn.isNotEmpty && s.nisn != '-' && s.nisn != 'null') ...[
                            const SizedBox(height: 2),
                            Text(
                              'NISN: ${s.nisn}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                          const SizedBox(height: 6),
                          // Badge PIN Offline
                          if (pin != null)
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: pin));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('PIN ${s.namaLengkap} disalin: $pin'),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.kuningEmas.withAlpha(40),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.kuningEmas.withAlpha(120)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.key_rounded, size: 12, color: AppColors.jingga),
                                    const SizedBox(width: 4),
                                    Text(
                                      'PIN: $pin',
                                      style: const TextStyle(
                                        color: AppColors.jingga,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.copy_rounded, size: 11, color: AppColors.jingga),
                                  ],
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Belum Ada PIN Offline',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Status Badge & Arrow
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildStatusBadge(s.statusUjian),
                        const SizedBox(height: 8),
                        const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    String label = status;

    switch (status.toLowerCase()) {
      case 'selesai':
        bg = AppColors.suksesContainer;
        text = AppColors.sukses;
        break;
      case 'sedang ujian':
        bg = AppColors.birNavyMuda;
        text = AppColors.birNavy;
        break;
      default:
        bg = Colors.grey.shade100;
        text = AppColors.textMuted;
        label = 'Belum Ujian';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
