import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/loading_spinner.dart';
import 'asesmen_provider.dart';
import 'asesmen_state.dart';

class AsesmenPage extends ConsumerStatefulWidget {
  const AsesmenPage({super.key});

  @override
  ConsumerState<AsesmenPage> createState() => _AsesmenPageState();
}

class _AsesmenPageState extends ConsumerState<AsesmenPage> {
  bool _isDialogShown = false;

  void _showDownloadProgressDialog() {
    if (_isDialogShown) return;
    _isDialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return Consumer(
          builder: (ctx, ref, _) {
            final state = ref.watch(asesmenProvider);
            final percent = (state.downloadProgress * 100).toInt();

            return PopScope(
              canPop: false,
              child: AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                contentPadding: const EdgeInsets.all(24),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: AppColors.birNavyMuda,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.cloud_download_outlined,
                        color: AppColors.birNavy,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Mengunduh Paket Asesmen',
                      style: AppTextStyles.heading3.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.downloadProgressMessage.isNotEmpty
                          ? state.downloadProgressMessage
                          : 'Sedang memproses...',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: state.downloadProgress > 0 ? state.downloadProgress : null,
                        minHeight: 10,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.birNavy),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progres:',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                        ),
                        Text(
                          '$percent%',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.birNavy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.peringatanContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.peringatan.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, size: 16, color: AppColors.peringatan),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Jangan tutup aplikasi atau matikan koneksi internet.',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      _isDialogShown = false;
    });
  }

  void _dismissDialog() {
    if (_isDialogShown && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      _isDialogShown = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to download status to show/dismiss progress dialog and show SnackBars
    ref.listen<AsesmenState>(asesmenProvider, (prev, next) {
      if (next.isDownloading && !(prev?.isDownloading ?? false)) {
        _showDownloadProgressDialog();
      } else if (!next.isDownloading && (prev?.isDownloading ?? false)) {
        _dismissDialog();

        if (next.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text(next.error!)),
                ],
              ),
              backgroundColor: AppColors.gagal,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        } else if (next.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text(next.message!)),
                ],
              ),
              backgroundColor: AppColors.sukses,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }
    });

    final state = ref.watch(asesmenProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Paket Asesmen PSPK'),
        backgroundColor: AppColors.birNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Muat Ulang',
            onPressed: () => ref.read(asesmenProvider.notifier).fetchPackages(),
          ),
        ],
      ),
      body: state.isLoading && state.packages.isEmpty
          ? const Center(child: LoadingSpinner())
          : RefreshIndicator(
              onRefresh: () => ref.read(asesmenProvider.notifier).fetchPackages(),
              color: AppColors.birNavy,
              child: state.packages.isEmpty
                  ? EmptyState(
                      emoji: '📚',
                      title: 'Tidak Ada Paket Asesmen',
                      description: state.error ?? 'Belum ada paket asesmen aktif yang ditugaskan ke sekolah/komunitas Anda.',
                      actionLabel: 'Muat Ulang',
                      onAction: () => ref.read(asesmenProvider.notifier).fetchPackages(),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Header & Selector Card
                        _buildOverviewCard(state),
                        const SizedBox(height: 16),

                        // Section Title
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Daftar Paket (${state.packages.length})',
                              style: AppTextStyles.heading3.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${state.selectedPackageIds.length} Terpilih',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: state.selectedPackageIds.isEmpty
                                    ? AppColors.textMuted
                                    : AppColors.birNavy,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Package Cards
                        ...state.packages.map((pkg) => _buildPackageCard(pkg, state)),

                        const SizedBox(height: 80), // spacing for bottom FAB
                      ],
                    ),
            ),
      floatingActionButton: state.packages.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: state.isDownloading || state.selectedPackageIds.isEmpty
                  ? null
                  : () => ref.read(asesmenProvider.notifier).downloadSelectedPackages(),
              backgroundColor: state.selectedPackageIds.isEmpty
                  ? Colors.grey.shade400
                  : AppColors.birNavy,
              foregroundColor: Colors.white,
              elevation: state.selectedPackageIds.isEmpty ? 0 : 4,
              icon: const Icon(Icons.cloud_download),
              label: Text(
                state.selectedPackageIds.isEmpty
                    ? 'Pilih Paket untuk Diunduh'
                    : 'Download ${state.selectedPackageIds.length} Paket Terpilih',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
    );
  }

  Widget _buildOverviewCard(AsesmenState state) {
    final totalPaket = state.packages.length;
    final totalLevel = state.packages.fold<int>(0, (sum, p) => sum + p.totalLevel);
    final totalSoal = state.packages.fold<int>(0, (sum, p) => sum + p.totalSoal);
    final totalDownloadedSoal = state.packages.fold<int>(0, (sum, p) => sum + p.soalDownloadedCount);
    final isAllSelected = totalPaket > 0 && state.selectedPackageIds.length == totalPaket;
    final isAllDownloaded = totalPaket > 0 && state.packages.every((p) => p.isDownloaded);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.birNavyMuda,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.menu_book_rounded, color: AppColors.birNavy, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kesiapan Soal Offline',
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isAllDownloaded
                                ? 'Semua paket soal sudah terunduh di HP'
                                : 'Unduh paket soal sebelum memulai sesi ujian offline',
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (isAllDownloaded)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.suksesContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.sukses.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: AppColors.sukses),
                            const SizedBox(width: 4),
                            Text(
                              'Lengkap',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.sukses,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildStatMini('Paket', '$totalPaket'),
                    const SizedBox(width: 8),
                    _buildStatMini('Total Level', '$totalLevel'),
                    const SizedBox(width: 8),
                    _buildStatMini('Total Soal', '$totalDownloadedSoal / $totalSoal'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          // Checkbox Pilih Semua
          InkWell(
            onTap: () => ref.read(asesmenProvider.notifier).toggleSelectAll(),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Checkbox(
                    value: isAllSelected,
                    activeColor: AppColors.birNavy,
                    onChanged: (_) => ref.read(asesmenProvider.notifier).toggleSelectAll(),
                  ),
                  Text(
                    'Pilih Semua Paket',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${state.selectedPackageIds.length} dipilih',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.birNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatMini(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.birNavy,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageCard(PaketAsesmenModel pkg, AsesmenState state) {
    final isSelected = state.selectedPackageIds.contains(pkg.id);
    final isLiterasi = pkg.subjectArea.toLowerCase().contains('literasi');

    Color subjectColor;
    if (isLiterasi) {
      subjectColor = AppColors.birNavy;
    } else {
      subjectColor = AppColors.birTeal;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? AppColors.birNavy : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          leading: Checkbox(
            value: isSelected,
            activeColor: AppColors.birNavy,
            onChanged: (_) => ref.read(asesmenProvider.notifier).toggleSelectPackage(pkg.id),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: subjectColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  pkg.subjectArea.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: subjectColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pkg.nama,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                // Level & Soal count
                Text(
                  '${pkg.totalLevel} Level • ${pkg.totalSoal} Soal',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                ),
                const Spacer(),
                // Status Badge
                _buildStatusBadge(pkg),
              ],
            ),
          ),
          children: [
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rincian Soal per Level:',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: pkg.levels.map((lvl) {
                      final isLvlComplete = lvl.isDownloaded ||
                          (lvl.totalSoal > 0 && lvl.soalDownloadedCount >= lvl.totalSoal);
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isLvlComplete
                              ? AppColors.suksesContainer.withValues(alpha: 0.5)
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isLvlComplete
                                ? AppColors.sukses.withValues(alpha: 0.4)
                                : AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isLvlComplete ? Icons.check_circle : Icons.radio_button_unchecked,
                              size: 14,
                              color: isLvlComplete ? AppColors.sukses : AppColors.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Level ${lvl.levelNumber}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isLvlComplete ? AppColors.sukses : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${lvl.soalDownloadedCount}/${lvl.totalSoal})',
                              style: TextStyle(
                                fontSize: 11,
                                color: isLvlComplete ? AppColors.sukses : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildStatusBadge(PaketAsesmenModel pkg) {
    if (pkg.isDownloaded) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.suksesContainer,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.sukses.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 12, color: AppColors.sukses),
            const SizedBox(width: 4),
            Text(
              'Siap Offline (${pkg.soalDownloadedCount})',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.sukses,
              ),
            ),
          ],
        ),
      );
    } else if (pkg.soalDownloadedCount > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.peringatanContainer,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.peringatan.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.downloading, size: 12, color: AppColors.peringatan),
            const SizedBox(width: 4),
            Text(
              'Sebagian (${pkg.soalDownloadedCount}/${pkg.totalSoal})',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.peringatan,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: const Text(
          'Belum Diunduh',
          style: TextStyle(
            fontSize: 10,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }
  }
}
