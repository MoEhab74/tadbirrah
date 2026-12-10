part of 'family_cubit.dart';

enum FamilyStatus { initial, loading, loaded, failure }

class VotingWinnerResult {
  const VotingWinnerResult({
    required this.winner,
    required this.totalVotes,
    required this.isTieBreak,
  });

  final FamilyVotingCandidateUi winner;
  final int totalVotes;
  final bool isTieBreak;
}

class FamilyState {
  const FamilyState({
    this.status = FamilyStatus.initial,
    this.isVotingTab = false,
    this.candidates = const [],
    this.allIngredients = const [],
    this.isArabic = true,
    this.isLightTheme = true,
    this.isUpdatingHousehold = false,
    this.isLoggedOut = false,
    this.canShuffleCandidates = false,
    this.winnerResult,
    this.errorMessage,
    this.feedbackMessage,
  });

  final FamilyStatus status;
  final bool isVotingTab;
  final List<FamilyVotingCandidateUi> candidates;
  final List<IngredientModel> allIngredients;
  final bool isArabic;
  final bool isLightTheme;
  final bool isUpdatingHousehold;
  final bool isLoggedOut;
  final bool canShuffleCandidates;
  final VotingWinnerResult? winnerResult;
  final String? errorMessage;
  final String? feedbackMessage;

  int get totalVotes => candidates.fold<int>(0, (sum, c) => sum + c.votes);

  String dislikedSummaryFor(List<String> dislikedIds) {
    if (dislikedIds.isEmpty) {
      return LocaleKeys.familyDislikedEmpty.tr();
    }
    if (allIngredients.isEmpty) {
      return LocaleKeys.familyDislikedCount.tr(
        namedArgs: {'count': '${dislikedIds.length}'},
      );
    }
    final map = {for (final ing in allIngredients) ing.id: ing.nameAr};
    final names = dislikedIds
        .map((id) => map[id])
        .whereType<String>()
        .where((name) => name.isNotEmpty)
        .toList();
    if (names.isEmpty) {
      return LocaleKeys.familyDislikedCount.tr(
        namedArgs: {'count': '${dislikedIds.length}'},
      );
    }
    return names.join(' • ');
  }

  FamilyState copyWith({
    FamilyStatus? status,
    bool? isVotingTab,
    List<FamilyVotingCandidateUi>? candidates,
    List<IngredientModel>? allIngredients,
    bool? isArabic,
    bool? isLightTheme,
    bool? isUpdatingHousehold,
    bool? isLoggedOut,
    bool? canShuffleCandidates,
    VotingWinnerResult? winnerResult,
    bool clearWinnerResult = false,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return FamilyState(
      status: status ?? this.status,
      isVotingTab: isVotingTab ?? this.isVotingTab,
      candidates: candidates ?? this.candidates,
      allIngredients: allIngredients ?? this.allIngredients,
      isArabic: isArabic ?? this.isArabic,
      isLightTheme: isLightTheme ?? this.isLightTheme,
      isUpdatingHousehold: isUpdatingHousehold ?? this.isUpdatingHousehold,
      isLoggedOut: isLoggedOut ?? this.isLoggedOut,
      canShuffleCandidates: canShuffleCandidates ?? this.canShuffleCandidates,
      winnerResult:
          clearWinnerResult ? null : (winnerResult ?? this.winnerResult),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }
}
