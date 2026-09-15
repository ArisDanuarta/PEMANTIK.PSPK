class SiswaModel {
  final String id;
  final String nisn;
  final String namaLengkap;
  final String kelasId;
  final String kelasNama;
  final String statusUjian; // "Selesai", "Belum Ujian", "Sedang Ujian"
  final DateTime? terakhirUjian;
  final double? skorTerakhir;
  final String jenisKelamin; // "L" atau "P"

  const SiswaModel({
    required this.id,
    required this.nisn,
    required this.namaLengkap,
    required this.kelasId,
    required this.kelasNama,
    required this.statusUjian,
    required this.jenisKelamin,
    this.terakhirUjian,
    this.skorTerakhir,
  });
}

class SiswaState {
  final List<SiswaModel> semuaSiswa;
  final String searchQuery;
  final String? filterKelasId;
  final bool isLoading;
  final String? error;

  const SiswaState({
    this.semuaSiswa = const [],
    this.searchQuery = '',
    this.filterKelasId,
    this.isLoading = false,
    this.error,
  });

  List<SiswaModel> get filteredSiswa {
    return semuaSiswa.where((s) {
      final matchesSearch = s.namaLengkap.toLowerCase().contains(searchQuery.toLowerCase()) || 
                            s.nisn.contains(searchQuery);
      final matchesKelas = filterKelasId == null || filterKelasId!.isEmpty || s.kelasId == filterKelasId;
      return matchesSearch && matchesKelas;
    }).toList();
  }

  SiswaState copyWith({
    List<SiswaModel>? semuaSiswa,
    String? searchQuery,
    String? filterKelasId,
    bool? isLoading,
    String? error,
  }) {
    return SiswaState(
      semuaSiswa: semuaSiswa ?? this.semuaSiswa,
      searchQuery: searchQuery ?? this.searchQuery,
      filterKelasId: filterKelasId ?? this.filterKelasId,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
