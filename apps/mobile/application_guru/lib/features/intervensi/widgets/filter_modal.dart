import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../intervensi_provider.dart';

class FilterIntervensiModal extends ConsumerWidget {
  const FilterIntervensiModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(intervensiProvider);
    final selectedFilter = state.filterKategori;
    
    // Kategori dinamis dari data yang ada
    final listKategori = ['Semua'];
    for (var i in state.listIntervensi) {
      if (!listKategori.contains(i.kategori)) {
        listKategori.add(i.kategori);
      }
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Filter Kategori', style: AppTextStyles.heading3),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: listKategori.map((kategori) {
                final isSelected = selectedFilter == kategori;
                return ChoiceChip(
                  label: Text(kategori),
                  selected: isSelected,
                  selectedColor: AppColors.birNavy,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      ref.read(intervensiProvider.notifier).setFilterKategori(kategori);
                      Navigator.pop(context);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
