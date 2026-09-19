import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/offline/offline_api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'offline_question_header.dart';

/// Widget soal tipe `image_choice` untuk mode ujian OFFLINE.
///
/// Menampilkan pilihan jawaban berupa gambar (dengan label opsional) dalam
/// format kartu vertikal. Gambar menggunakan [BoxFit.contain] agar rasio
/// dan resolusi aslinya dipertahankan tanpa crop atau distorsi.
///
/// Tapping pilihan akan memanggil [onSelected] dengan nilai URL gambar
/// yang dipilih (bukan 'A'/'B'/'C'/'D').
class OfflineImageChoiceWidget extends StatelessWidget {
  final OfflineSoal soal;
  final String? selectedUrl;
  final void Function(String url) onSelected;

  const OfflineImageChoiceWidget({
    super.key,
    required this.soal,
    required this.selectedUrl,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final choices = soal.imageChoices;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header soal: instruksi + stimulus media + teks pertanyaan
          OfflineQuestionHeader(soal: soal),

          // Label tipe soal
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.jingga.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.jingga.withAlpha(77)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.image_search, size: 16, color: AppColors.jingga),
                const SizedBox(width: 6),
                Text(
                  'Pilih gambar yang sesuai',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.jingga,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (choices.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Pilihan gambar tidak tersedia.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: choices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final choice = choices[i];
                final url = choice['url'] ?? '';
                final label = choice['label'] ?? '';
                final isSelected = selectedUrl == url;

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    if (url.isNotEmpty) onSelected(url);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? AppColors.kuningEmas : AppColors.border,
                        width: isSelected ? 3 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.kuningEmas.withAlpha(77),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withAlpha(10),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Gambar pilihan — BoxFit.contain: rasio asli, tidak crop
                              url.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: url,
                                      fit: BoxFit.contain,
                                      width: double.infinity,
                                      placeholder: (context, url) => Container(
                                        height: 140,
                                        color: AppColors.birNavyMuda,
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                            color: AppColors.birNavy,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) => Container(
                                        height: 120,
                                        color: AppColors.surfaceVariant,
                                        child: const Center(
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            color: AppColors.onSurfaceVariant,
                                            size: 36,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Container(
                                      height: 120,
                                      color: AppColors.surfaceVariant,
                                      child: const Center(
                                        child: Icon(Icons.image_not_supported_outlined,
                                            color: AppColors.onSurfaceVariant, size: 36),
                                      ),
                                    ),
                              // Label pilihan (jika ada)
                              if (label.isNotEmpty)
                                Container(
                                  width: double.infinity,
                                  color: isSelected
                                      ? AppColors.kuningEmas.withAlpha(26)
                                      : AppColors.surface,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Text(
                                    label,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: isSelected
                                          ? AppColors.birNavy
                                          : AppColors.textMuted,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                          // Badge centang saat dipilih
                          if (isSelected)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: AppColors.kuningEmas,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
