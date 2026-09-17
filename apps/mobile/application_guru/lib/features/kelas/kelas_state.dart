class KelasModel {
  final String id;
  final String nama;
  final int jumlahSiswa;
  final int jumlahSelesai;
  final String statusSesi; // e.g. "Selesai", "Belum Dimulai", "Berjalan"
  final DateTime? terakhirSinkron;

  const KelasModel({
    required this.id,
    required this.nama,
    required this.jumlahSiswa,
    required this.jumlahSelesai,
    required this.statusSesi,
    this.terakhirSinkron,
  });
}

class KelasState {
  final List<KelasModel> kelas;
  final bool isLoading;
  final String? error;
  final bool isSyncing;
  final String? syncMessage;

  final Set<String> downloadedClassIds;
  final Set<String> selectedClassIds;
  final bool isDownloading;

  const KelasState({
    this.kelas = const [],
    this.isLoading = false,
    this.error,
    this.isSyncing = false,
    this.syncMessage,
    this.downloadedClassIds = const {},
    this.selectedClassIds = const {},
    this.isDownloading = false,
  });

  KelasState copyWith({
    List<KelasModel>? kelas,
    bool? isLoading,
    String? error,
    bool? isSyncing,
    String? syncMessage,
    Set<String>? downloadedClassIds,
    Set<String>? selectedClassIds,
    bool? isDownloading,
  }) {
    return KelasState(
      kelas: kelas ?? this.kelas,
      isLoading: isLoading ?? this.isLoading,
      error: error, // Error can be cleared
      isSyncing: isSyncing ?? this.isSyncing,
      syncMessage: syncMessage, // Sync message can be cleared
      downloadedClassIds: downloadedClassIds ?? this.downloadedClassIds,
      selectedClassIds: selectedClassIds ?? this.selectedClassIds,
      isDownloading: isDownloading ?? this.isDownloading,
    );
  }
}
