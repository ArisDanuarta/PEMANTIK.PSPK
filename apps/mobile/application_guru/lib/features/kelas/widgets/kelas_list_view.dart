import 'package:flutter/material.dart';
import '../kelas_state.dart';
import 'kelas_card.dart';

class KelasListView extends StatelessWidget {
  final List<KelasModel> kelasList;
  final Function(KelasModel) onKelasTap;

  const KelasListView({
    super.key,
    required this.kelasList,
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
      padding: const EdgeInsets.all(16),
      itemCount: kelasList.length,
      itemBuilder: (context, index) {
        final kelas = kelasList[index];
        return KelasCard(
          kelas: kelas,
          onTap: () => onKelasTap(kelas),
        );
      },
    );
  }
}
