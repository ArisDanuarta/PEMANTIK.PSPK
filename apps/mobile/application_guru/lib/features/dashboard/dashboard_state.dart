/// State model untuk data di halaman Dashboard Guru.
class DashboardState {
  final DashboardStats? stats;
  final DemographicsData? demographics;
  final List<RecentSession> recentSessions;
  final List<TimelineStage> timelineStages;
  final bool isLoading;
  final String? error;

  const DashboardState({
    this.stats,
    this.demographics,
    this.recentSessions = const [],
    this.timelineStages = const [],
    this.isLoading = true,
    this.error,
  });

  DashboardState copyWith({
    DashboardStats? stats,
    DemographicsData? demographics,
    List<RecentSession>? recentSessions,
    List<TimelineStage>? timelineStages,
    bool? isLoading,
    String? error,
  }) {
    return DashboardState(
      stats: stats ?? this.stats,
      demographics: demographics ?? this.demographics,
      recentSessions: recentSessions ?? this.recentSessions,
      timelineStages: timelineStages ?? this.timelineStages,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class DashboardStats {
  final int totalSiswa;
  final int totalKelas;
  final int siswaSelesaiUjian;
  final double rataRataSkor;

  const DashboardStats({
    required this.totalSiswa,
    required this.totalKelas,
    required this.siswaSelesaiUjian,
    required this.rataRataSkor,
  });
}

class DemographicsData {
  final int lakiLaki;
  final int perempuan;
  final Map<String, int> umur; // e.g., {'5 Tahun': 10, '6 Tahun': 15}
  final Map<String, int> ses; // e.g., {'Tinggi': 5, 'Menengah': 15, 'Rendah': 5}

  const DemographicsData({
    required this.lakiLaki,
    required this.perempuan,
    required this.umur,
    required this.ses,
  });
}

class RecentSession {
  final String id;
  final String kelasNama;
  final String paketNama;
  final DateTime diakhiriPada;
  final int jumlahHadir;
  final int totalSiswa;

  const RecentSession({
    required this.id,
    required this.kelasNama,
    required this.paketNama,
    required this.diakhiriPada,
    required this.jumlahHadir,
    required this.totalSiswa,
  });
}

class TimelineStage {
  final String id;
  final String namaFase;     // e.g. "Fase 1"
  final String currentStage; // e.g. "proses_asesmen"
  final DateTime mulai;
  final DateTime selesai;
  final bool isAktif;

  const TimelineStage({
    required this.id,
    required this.namaFase,
    required this.currentStage,
    required this.mulai,
    required this.selesai,
    required this.isAktif,
  });
}
