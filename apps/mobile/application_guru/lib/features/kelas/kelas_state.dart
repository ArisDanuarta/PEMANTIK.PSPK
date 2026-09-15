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

  const KelasState({
    this.kelas = const [],
    this.isLoading = false,
    this.error,
    this.isSyncing = false,
    this.syncMessage,
  });

  KelasState copyWith({
    List<KelasModel>? kelas,
    bool? isLoading,
    String? error,
    bool? isSyncing,
    String? syncMessage,
  }) {
    return KelasState(
      kelas: kelas ?? this.kelas,
      isLoading: isLoading ?? this.isLoading,
      error: error, // Error can be cleared
      isSyncing: isSyncing ?? this.isSyncing,
      syncMessage: syncMessage, // Sync message can be cleared
    );
  }
}
