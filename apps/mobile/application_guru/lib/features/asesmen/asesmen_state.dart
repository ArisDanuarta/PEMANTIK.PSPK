class LevelAsesmenModel {
  final String levelId;
  final int levelNumber;
  final int totalSoal;
  final int soalDownloadedCount;
  final bool isDownloaded;

  const LevelAsesmenModel({
    required this.levelId,
    required this.levelNumber,
    required this.totalSoal,
    this.soalDownloadedCount = 0,
    this.isDownloaded = false,
  });

  LevelAsesmenModel copyWith({
    int? soalDownloadedCount,
    bool? isDownloaded,
  }) {
    return LevelAsesmenModel(
      levelId: levelId,
      levelNumber: levelNumber,
      totalSoal: totalSoal,
      soalDownloadedCount: soalDownloadedCount ?? this.soalDownloadedCount,
      isDownloaded: isDownloaded ?? this.isDownloaded,
    );
  }
}

class PaketAsesmenModel {
  final String id; // category_id
  final String nama;
  final String subjectArea; // 'literasi' | 'numerasi'
  final int totalLevel;
  final int totalSoal;
  final int soalDownloadedCount;
  final bool isDownloaded;
  final List<LevelAsesmenModel> levels;

  const PaketAsesmenModel({
    required this.id,
    required this.nama,
    required this.subjectArea,
    required this.totalLevel,
    required this.totalSoal,
    this.soalDownloadedCount = 0,
    this.isDownloaded = false,
    this.levels = const [],
  });

  PaketAsesmenModel copyWith({
    int? soalDownloadedCount,
    bool? isDownloaded,
    List<LevelAsesmenModel>? levels,
  }) {
    return PaketAsesmenModel(
      id: id,
      nama: nama,
      subjectArea: subjectArea,
      totalLevel: totalLevel,
      totalSoal: totalSoal,
      soalDownloadedCount: soalDownloadedCount ?? this.soalDownloadedCount,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      levels: levels ?? this.levels,
    );
  }
}

class AsesmenState {
  final List<PaketAsesmenModel> packages;
  final Set<String> selectedPackageIds;
  final bool isLoading;
  final bool isDownloading;
  final double downloadProgress; // 0.0 to 1.0
  final String downloadProgressMessage;
  final String? error;
  final String? message;

  const AsesmenState({
    this.packages = const [],
    this.selectedPackageIds = const {},
    this.isLoading = false,
    this.isDownloading = false,
    this.downloadProgress = 0.0,
    this.downloadProgressMessage = '',
    this.error,
    this.message,
  });

  AsesmenState copyWith({
    List<PaketAsesmenModel>? packages,
    Set<String>? selectedPackageIds,
    bool? isLoading,
    bool? isDownloading,
    double? downloadProgress,
    String? downloadProgressMessage,
    String? error,
    String? message,
  }) {
    return AsesmenState(
      packages: packages ?? this.packages,
      selectedPackageIds: selectedPackageIds ?? this.selectedPackageIds,
      isLoading: isLoading ?? this.isLoading,
      isDownloading: isDownloading ?? this.isDownloading,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      downloadProgressMessage: downloadProgressMessage ?? this.downloadProgressMessage,
      error: error,
      message: message,
    );
  }
}
