class IntervensiModel {
  final String id;
  final String phase;
  final String kondisiAwal;
  final String upayaDilakukan;
  final String perubahanSignifikan;
  final String alasanBermakna;
  final DateTime createdAt;
  final List<String> tags;

  const IntervensiModel({
    required this.id,
    required this.phase,
    required this.kondisiAwal,
    required this.upayaDilakukan,
    required this.perubahanSignifikan,
    required this.alasanBermakna,
    required this.createdAt,
    this.tags = const [],
  });
}

class ActiveStageModel {
  final String id;
  final String phase;
  final bool isSubmittedByMe;

  const ActiveStageModel({
    required this.id,
    required this.phase,
    required this.isSubmittedByMe,
  });
}

class IntervensiState {
  final List<IntervensiModel> history;
  final List<ActiveStageModel> activeStages;
  final bool isLoading;
  final bool isSubmitting;
  final String? error;

  const IntervensiState({
    this.history = const [],
    this.activeStages = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.error,
  });

  IntervensiState copyWith({
    List<IntervensiModel>? history,
    List<ActiveStageModel>? activeStages,
    bool? isLoading,
    bool? isSubmitting,
    String? error,
  }) {
    return IntervensiState(
      history: history ?? this.history,
      activeStages: activeStages ?? this.activeStages,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }
}
