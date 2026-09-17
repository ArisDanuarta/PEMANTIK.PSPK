import 'package:flutter/material.dart';
import '../kelas_state.dart';
import 'kelas_card.dart';

class KelasListView extends StatelessWidget {
  final List<KelasModel> kelasList;
  final Set<String> selectedClassIds;
  final Set<String> downloadedClassIds;
  final Function(String) onToggleClass;
  final Function(KelasModel) onKelasTap;

  const KelasListView({
    super.key,
    required this.kelasList,
    required this.selectedClassIds,
    required this.downloadedClassIds,
    required this.onToggleClass,
    required this.onKelasTap,
  });

  @override
  Widget build(BuildContext context) {
    if (kelasList.isEmpty) {
      return const Center(
        child: Text('Tidak ada kelas ditemukan.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 100),
      itemCount: kelasList.length,
      itemBuilder: (context, index) {
        final kelas = kelasList[index];
        return KelasCard(
          kelas: kelas,
          isSelected: selectedClassIds.contains(kelas.id),
          isDownloaded: downloadedClassIds.contains(kelas.id),
          onChanged: (val) => onToggleClass(kelas.id),
          onTap: () => onKelasTap(kelas),
        );
      },
    );
  }
}
