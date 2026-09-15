class IntervensiModel {
  final String id;
  final String siswaNama;
  final String nisn;
  final String kategori; // e.g. "Membaca Suku Kata", "Penjumlahan Dasar"
  final String tingkatRisiko; // "Tinggi", "Sedang", "Rendah"
  final String rekomendasi;
  final bool isSelesai;

  const IntervensiModel({
    required this.id,
    required this.siswaNama,
    required this.nisn,
    required this.kategori,
    required this.tingkatRisiko,
    required this.rekomendasi,
    this.isSelesai = false,
  });

  IntervensiModel copyWith({
    String? id,
    String? siswaNama,
    String? nisn,
    String? kategori,
    String? tingkatRisiko,
    String? rekomendasi,
    bool? isSelesai,
  }) {
    return IntervensiModel(
      id: id ?? this.id,
      siswaNama: siswaNama ?? this.siswaNama,
      nisn: nisn ?? this.nisn,
      kategori: kategori ?? this.kategori,
      tingkatRisiko: tingkatRisiko ?? this.tingkatRisiko,
      rekomendasi: rekomendasi ?? this.rekomendasi,
      isSelesai: isSelesai ?? this.isSelesai,
    );
  }
}

class IntervensiState {
  final List<IntervensiModel> listIntervensi;
  final String filterKategori;
  final bool isLoading;
  final String? error;

  const IntervensiState({
    this.listIntervensi = const [],
    this.filterKategori = 'Semua',
    this.isLoading = false,
    this.error,
  });

  List<IntervensiModel> get filteredList {
    if (filterKategori == 'Semua') return listIntervensi;
    return listIntervensi.where((i) => i.kategori == filterKategori).toList();
  }

  IntervensiState copyWith({
    List<IntervensiModel>? listIntervensi,
    String? filterKategori,
    bool? isLoading,
    String? error,
  }) {
    return IntervensiState(
      listIntervensi: listIntervensi ?? this.listIntervensi,
      filterKategori: filterKategori ?? this.filterKategori,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
